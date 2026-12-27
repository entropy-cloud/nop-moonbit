#!/usr/bin/env node
// embed-suite.mjs — generate the MoonBit embed-table source from a nop-compat
// suite corpus root (incubation tooling).
//
// Usage:
//   node nop-compat/tools/embed-suite.mjs <suiteDir> <outputFile> [--matrix <supportMatrixPath>]
//
//   <suiteDir>     suite corpus root (the directory holding suite.json)
//   <outputFile>   MoonBit source path to write the generated table to
//   --matrix <p>   emit the port-side registry+support-matrix table instead of
//                  the full corpus table: `@runner.embed_registry_table()`
//                  (suiteVersion + suiteDigest + declared case IDs + the raw
//                  support-matrix JSON text from <p>, consumed by
//                  @runner.parse_support_matrix / report_from_registry). The
//                  matrix is a port capability declaration and lives outside
//                  the suite corpus, so the corpus suiteDigest is unaffected.
//
// The generated table (`@runner.EmbedTable`) carries the suiteDigest, the
// declared case IDs and every file under suite/ (except suite.json itself,
// whose digest is recorded instead). Output is deterministic: files are
// emitted in lexicographic order of their suite-relative paths.
//
// Digest algorithm: FROZEN by nop-compat/suite/schema/suite-1.json —
// hex(SHA-256) over the concatenation, in lexicographic order of relative
// paths, of len(path) || 0x00 || path || 0x00 || len(bytes) || 0x00 || bytes,
// where len is the decimal ASCII byte count and relative paths use '/'
// separators. This module DUPLICATES the implementation of
// nop-compat/tools/validate-suite.mjs (computeDigest + collectFiles) in
// verified sync: embed-suite.test.mjs asserts the digest printed by
// `validate-suite.mjs --digest` matches the digest recorded in generated
// output on every run. validate-suite.mjs must not be touched.
//
// Diagnostics: `[embed-suite] ...`; exit 2 on usage errors and on an
// unreadable/missing-suite.json corpus root (matching validate-suite), exit 1
// on corpus content errors. No third-party dependencies.

import { readdir, readFile, writeFile, mkdir } from 'fs/promises';
import path from 'path';
import { createHash } from 'crypto';

async function collectFiles(rootDir) {
  const files = [];
  async function walk(rel) {
    const entries = await readdir(path.join(rootDir, rel), { withFileTypes: true });
    for (const entry of entries) {
      const childRel = rel === '' ? entry.name : `${rel}/${entry.name}`;
      if (entry.isDirectory()) {
        await walk(childRel);
      } else if (entry.isFile()) {
        files.push(childRel);
      }
    }
  }
  await walk('');
  return files.sort();
}

async function computeDigest(suiteDir) {
  const files = (await collectFiles(suiteDir)).filter((rel) => rel !== 'suite.json');
  const hash = createHash('sha256');
  for (const rel of files) {
    const bytes = await readFile(path.join(suiteDir, rel));
    hash.update(`${Buffer.byteLength(rel)}\0${rel}\0${Buffer.byteLength(bytes)}\0${bytes}`);
  }
  return hash.digest('hex');
}

function escapeMoonBitString(text) {
  let out = '';
  for (const ch of text) {
    const code = ch.codePointAt(0);
    if (ch === '\\') out += '\\\\';
    else if (ch === '"') out += '\\"';
    else if (ch === '\n') out += '\\n';
    else if (ch === '\r') out += '\\r';
    else if (ch === '\t') out += '\\t';
    else if (code < 0x20 || code === 0x7f) out += `\\u{${code.toString(16)}}`;
    else out += ch;
  }
  return out;
}

function parseArgs(argv) {
  const positional = [];
  let matrix = null;
  for (const arg of argv) {
    if (arg === '--matrix') {
      const value = argv[argv.indexOf(arg) + 1];
      if (!value || value.startsWith('--')) {
        throw new Error('--matrix requires a file path argument');
      }
      matrix = value;
      break;
    }
    if (arg.startsWith('--')) throw new Error(`unknown option '${arg}'`);
    positional.push(arg);
  }
  if (positional.length !== 2) {
    throw new Error('exactly two positional arguments are required: <suiteDir> <outputFile>');
  }
  return { suiteDir: positional[0], outputFile: positional[1], matrix };
}

async function main() {
  let options;
  try {
    options = parseArgs(process.argv.slice(2));
  } catch (error) {
    console.error('[embed-suite] Usage: node embed-suite.mjs <suiteDir> <outputFile>');
    console.error(`[embed-suite] Error: ${error.message}`);
    process.exit(2);
  }
  const suiteDir = path.resolve(options.suiteDir);

  let allFiles;
  try {
    allFiles = await collectFiles(suiteDir);
  } catch (error) {
    console.error(`[embed-suite] Error: cannot read suite dir ${suiteDir} (${error.message})`);
    process.exit(2);
  }
  if (!allFiles.includes('suite.json')) {
    console.error(`[embed-suite] Error: ${suiteDir} does not contain suite.json`);
    process.exit(2);
  }

  const digest = await computeDigest(suiteDir);
  const embedFiles = allFiles.filter((rel) => rel !== 'suite.json');

  // Declared case IDs come from suite.json (registry entries only; the
  // runner-side embed validation additionally requires each id's case.json
  // to be present in the table).
  const suiteText = await readFile(path.join(suiteDir, 'suite.json'), 'utf8');
  const suiteJson = JSON.parse(suiteText);
  if (suiteJson.schema !== 'nop-compat-suite/1') {
    console.error(`[embed-suite] Error: suite.json schema must be "nop-compat-suite/1", found '${suiteJson.schema}'`);
    process.exit(1);
  }
  const caseIds = suiteJson.cases.map((entry) => entry.id);

  const chunks = [];
  if (options.matrix) {
    let matrixText;
    try {
      matrixText = await readFile(path.resolve(options.matrix), 'utf8');
    } catch (error) {
      console.error(`[embed-suite] Error: cannot read support matrix ${options.matrix} (${error.message})`);
      process.exit(2);
    }
    try {
      const matrixJson = JSON.parse(matrixText);
      if (matrixJson.schema !== 'nop-compat-support-matrix/1') {
        console.error(`[embed-suite] Error: support matrix schema must be "nop-compat-support-matrix/1", found '${matrixJson.schema}'`);
        process.exit(1);
      }
      if (matrixJson.suiteVersion !== suiteJson.suiteVersion) {
        console.error(`[embed-suite] Error: support matrix suiteVersion '${matrixJson.suiteVersion}' does not match suite.json suiteVersion '${suiteJson.suiteVersion}'`);
        process.exit(1);
      }
    } catch (error) {
      if (error instanceof SyntaxError) {
        console.error(`[embed-suite] Error: support matrix is not valid JSON (${error.message})`);
        process.exit(1);
      }
      throw error;
    }
    chunks.push('// Generated by nop-compat/tools/embed-suite.mjs — DO NOT EDIT.');
    chunks.push(`// Source corpus digest (suiteDigest): ${digest}; matrix: ${path.basename(options.matrix)}`);
    chunks.push('// Embed doctrine: this table is generated output; regenerate, never hand-edit.');
    chunks.push('');
    chunks.push('///|');
    // The registry table is embedded into the runner package itself, so the
    // struct types are referenced without a package qualifier.
    chunks.push('pub fn embed_registry_table() -> RegistryTable {');
    chunks.push('  RegistryTable::{');
    chunks.push(`    suite_version: "${escapeMoonBitString(suiteJson.suiteVersion)}",`);
    chunks.push(`    suite_digest: "${escapeMoonBitString(digest)}",`);
    chunks.push('    case_ids: [');
    for (const id of caseIds) {
      chunks.push(`      "${escapeMoonBitString(id)}",`);
    }
    chunks.push('    ],');
    chunks.push(`    matrix_json: "${escapeMoonBitString(matrixText)}",`);
    chunks.push('  }');
    chunks.push('}');
  } else {
    chunks.push('// Generated by nop-compat/tools/embed-suite.mjs — DO NOT EDIT.');
    chunks.push(`// Source corpus digest (suiteDigest): ${digest}`);
    chunks.push('// Embed doctrine: this table is generated output; regenerate, never hand-edit.');
    chunks.push('');
    chunks.push('///|');
    chunks.push('pub fn embed_suite_table() -> @runner.EmbedTable {');
    chunks.push('  @runner.EmbedTable::{');
    chunks.push(`    suite_digest: "${escapeMoonBitString(digest)}",`);
    chunks.push('    case_ids: [');
    for (const id of caseIds) {
      chunks.push(`      "${escapeMoonBitString(id)}",`);
    }
    chunks.push('    ],');
    chunks.push('    files: [');
    for (const rel of embedFiles) {
      const bytes = await readFile(path.join(suiteDir, rel));
      let text;
      try {
        text = bytes.toString('utf8');
      } catch (error) {
        console.error(`[embed-suite] Error: cannot decode '${rel}' as UTF-8 (${error.message})`);
        process.exit(1);
      }
      // Guard against silent mojibake: re-encoding must reproduce the bytes.
      const roundTrip = Buffer.from(text, 'utf8');
      if (!roundTrip.equals(bytes)) {
        console.error(`[embed-suite] Error: '${rel}' is not valid UTF-8; binary embedding lands with WI4`);
        process.exit(1);
      }
      chunks.push('      @runner.EmbedFile::{');
      chunks.push(`        path: "${escapeMoonBitString(rel)}",`);
      chunks.push(`        content: "${escapeMoonBitString(text)}",`);
      chunks.push('      },');
    }
    chunks.push('    ],');
    chunks.push('  }');
    chunks.push('}');
  }
  const output = chunks.join('\n') + '\n';

  await mkdir(path.dirname(path.resolve(options.outputFile)), { recursive: true });
  await writeFile(options.outputFile, output, 'utf8');
  if (options.matrix) {
    console.log(
      `[embed-suite] wrote ${options.outputFile}: registry table, digest ${digest}, ` +
        `${caseIds.length} case id(s), matrix ${path.basename(options.matrix)}.`,
    );
  } else {
    console.log(
      `[embed-suite] wrote ${options.outputFile}: digest ${digest}, ` +
        `${caseIds.length} case id(s), ${embedFiles.length} file(s).`,
    );
  }
}

main().catch((error) => {
  console.error('[embed-suite] Error:', error);
  process.exit(1);
});

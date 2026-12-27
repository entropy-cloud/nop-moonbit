#!/usr/bin/env node
// gen-orm-cases.mjs — mechanical FULL per-ORM-model case generation (WI14;
// owner doc docs/architecture/nop-compat-suite.md §3.1, scope §4.5: no
// subset/merge escape — every `_vfs` orm.xml of the pinned inventory gets its
// own cli:db-migration case).
//
// Modes:
//   generate  --inventory <json> --nop-dir <dir> --suite <suiteDir>
//     For each orm inventory item emits cases/cli/db-migration/<slug>/ with:
//     - input/baseline.orm.xml   (shared empty-orm baseline, byte-identical)
//     - input/model.orm.xml      (byte copy of the upstream model — byte
//                                stability beats repo size; each case stays
//                                independently runnable)
//     - input/<extends closure>  (same-directory x:extends targets, recursive)
//     - case.json                (cli.genmigration, old=baseline new=model,
//                                version=wi14-0.6.0)
//   finalize  --inventory <json> --nop-dir <dir> --suite <suiteDir> --staging <dir>
//     After batch recording: copies staged expected/ into each case and sets
//     result-shaped assertions (success → exitCode 0 + migration.xml output;
//     deterministic load failure → recorded exitCode + errorCodes present).
//     Prints honest generation stats incl. the failure census.
//
// The Nop worktree is READ-ONLY. No third-party dependencies.
import process from 'process';
import { readFile, writeFile, mkdir, readdir, stat } from 'fs/promises';
import path from 'path';

const EMPTY_ORM_XML =
  '<?xml version="1.0" encoding="UTF-8" ?>\n' +
  '<orm x:schema="/nop/schema/orm/orm.xdef" xmlns:x="/nop/schema/xdsl.xdef" />\n';
const CASE_VERSION = 'wi14-0.6.0';
const ACTION = 'cli.genmigration';

function fail(message) {
  process.stderr.write(`gen-orm-cases: ${message}\n`);
  process.exit(2);
}

function slugify(relPath) {
  return (
    'orm-' +
    relPath
      .replace(/\.orm\.xml$/i, '')
      .replace(/[^a-zA-Z0-9]+/g, '-')
      .replace(/^-+|-+$/g, '')
      .toLowerCase()
  );
}

// Same-directory x:extends closure of a model (recursive, files only).
async function extendsClosure(modelPath) {
  const out = [];
  const visited = new Set([modelPath]);
  const queue = [modelPath];
  let depth = 0;
  while (queue.length > 0 && depth < 10) {
    depth += 1;
    const cur = queue.shift();
    let text;
    try {
      text = await readFile(cur, 'utf8');
    } catch {
      continue;
    }
    const re = /x:extends="([^"]*)"/g;
    let m;
    while ((m = re.exec(text)) !== null) {
      for (const raw of m[1].trim().split(/\s+/)) {
        const target = raw.trim();
        if (!target || target.includes('/') || !/\.(xml|json|yaml|yml)$/i.test(target)) continue;
        const dir = path.dirname(cur);
        const cand = path.join(dir, target);
        if (visited.has(cand)) continue;
        try {
          await stat(cand);
        } catch {
          continue; // non-file base (e.g. x:extends="super") — not copyable
        }
        visited.add(cand);
        out.push(cand);
        queue.push(cand);
      }
    }
  }
  return out;
}

function parseArgs(argv, modes) {
  const args = { inventory: null, 'nop-dir': null, suite: null, staging: null };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (modes.includes(a)) continue;
    if (!a.startsWith('--')) fail(`unexpected argument '${a}'`);
    const key = a.slice(2);
    if (!(key in args)) fail(`unknown option '--${key}'`);
    if (argv[i + 1] === undefined) fail(`option '--${key}' needs a value`);
    args[key] = argv[i + 1];
    i += 1;
  }
  const mode = modes.includes(argv[0]) ? argv[0] : null;
  if (!mode) fail(`first argument must be ${modes.join('|')}`);
  if (!args.inventory || !args['nop-dir'] || !args.suite) {
    fail('needs --inventory, --nop-dir, --suite');
  }
  if (mode === 'finalize' && !args.staging) fail('finalize needs --staging');
  return { mode, ...args };
}

async function generate(args) {
  const inventory = JSON.parse(await readFile(args.inventory, 'utf8'));
  if (inventory.schema !== 'nop-compat-inventory/1') fail('inventory schema mismatch');
  const nopDir = path.resolve(args['nop-dir']);
  const casesRoot = path.join(path.resolve(args.suite), 'cases', 'cli', 'db-migration');
  const ormItems = inventory.items.filter((it) => it.family === 'orm');
  const usedSlugs = new Set();
  const manifests = [];
  for (const item of ormItems) {
    const src = path.join(nopDir, item.path);
    let slug = slugify(item.relPath);
    let n = 2;
    while (usedSlugs.has(slug)) slug = `${slugify(item.relPath)}-copy${n++}`;
    usedSlugs.add(slug);
    const caseDir = path.join(casesRoot, slug);
    const inputDir = path.join(caseDir, 'input');
    await mkdir(inputDir, { recursive: true });
    const modelBytes = await readFile(src);
    await writeFile(path.join(inputDir, 'baseline.orm.xml'), EMPTY_ORM_XML, 'utf8');
    await writeFile(path.join(inputDir, 'model.orm.xml'), modelBytes);
    const closure = await extendsClosure(src);
    const closureNames = [];
    for (const abs of closure) {
      const name = path.basename(abs);
      if (name === 'model.orm.xml' || name === 'baseline.orm.xml') continue;
      await writeFile(path.join(inputDir, name), await readFile(abs));
      closureNames.push(name);
    }
    const files = ['baseline.orm.xml', 'model.orm.xml', ...closureNames];
    const manifest = {
      schema: 'nop-compat-case/1',
      id: `cli:db-migration#${slug}`,
      title: `gen-migration empty baseline to builtin orm model ${item.relPath} loads the model through the production diff channel`,
      surface: 'cli',
      feature: 'db-migration',
      scenario: slug,
      steps: [
        {
          id: 'gen-migration',
          action: ACTION,
          input: {
            root: 'input',
            entry: 'model.orm.xml',
            params: {
              old: 'baseline.orm.xml',
              new: 'model.orm.xml',
              files,
              version: CASE_VERSION,
            },
          },
          expected: {
            file: 'expected/gen-migration-result.json',
            comparator: 'json-normalized',
          },
          assertions: [],
          codeChecks: [],
        },
      ],
    };
    await writeFile(path.join(caseDir, 'case.json'), `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
    manifests.push({ id: manifest.id, slug, item });
  }
  process.stdout.write(
    `gen-orm-cases: generated ${manifests.length} cases under ${casesRoot}\n`,
  );
  return 0;
}

// finalize: copy staged expected + set result-shaped assertions.
async function finalize(args) {
  const inventory = JSON.parse(await readFile(args.inventory, 'utf8'));
  const nopDir = path.resolve(args['nop-dir']);
  const suiteDir = path.resolve(args.suite);
  const casesRoot = path.join(suiteDir, 'cases', 'cli', 'db-migration');
  const ormItems = inventory.items.filter((it) => it.family === 'orm');
  const usedSlugs = new Set();
  const stats = { ok: 0, loadFailure: 0, missing: [], failureModels: [], reRecordIds: [] };
  for (const item of ormItems) {
    const src = path.join(nopDir, item.path);
    let slug = slugify(item.relPath);
    let n = 2;
    while (usedSlugs.has(slug)) slug = `${slugify(item.relPath)}-copy${n++}`;
    usedSlugs.add(slug);
    const caseDir = path.join(casesRoot, slug);
    const manifestPath = path.join(caseDir, 'case.json');
    let manifest;
    try {
      manifest = JSON.parse(await readFile(manifestPath, 'utf8'));
    } catch {
      stats.missing.push(item.path);
      continue;
    }
    const stagedDir = path.join(path.resolve(args.staging), `cli%3Adb-migration%23${slug}`);
    const expectedFile = path.join(stagedDir, 'expected', 'gen-migration-result.json');
    let result;
    try {
      result = JSON.parse(await readFile(expectedFile, 'utf8'));
    } catch {
      stats.missing.push(item.path);
      continue;
    }
    await mkdir(path.join(caseDir, 'expected'), { recursive: true });
    await writeFile(path.join(caseDir, 'expected', 'gen-migration-result.json'), JSON.stringify(result, null, 2) + '\n', 'utf8');
    const ok = result.exitCode === 0 && result.errorMessage === null;
    if (ok) {
      stats.ok += 1;
      manifest.steps[0].assertions = [
        { type: 'json-pointer-equals', pointer: '/exitCode', value: 0 },
        { type: 'json-pointer-equals', pointer: '/errorMessage', value: null },
        { type: 'array-length', pointer: '/outputs', value: 1 },
        { type: 'json-pointer-equals', pointer: '/outputs/0/file', value: 'migration.xml' },
      ];
    } else {
      // Deterministic load/diff failure shape (WI14 measured census: quarkus
      // nop-cli exits 0 even on NopException — drivers/cli/convert.md §a — so
      // the oracle is exitCode + errorCodes, and the raw errorMessage is
      // EXCLUDED at capture time (profile.excludePointers) because it embeds
      // the record host's absolute work path — environment-specific, never a
      // portable contract field (owner §5: internal paths are not contract).
      stats.loadFailure += 1;
      stats.failureModels.push(`${item.path} exit=${result.exitCode} codes=${result.errorCodes}`);
      manifest.profile = { excludePointers: ['/errorMessage'] };
      // note: the exclusion itself (applied to BOTH sides before the
      // comparator, core.mjs) pins the errorMessage absence — an explicit
      // 'absent' assertion would run on the raw output and re-introduce the
      // record-host path into the verdict, so it is deliberately not used.
      manifest.steps[0].assertions = [
        { type: 'json-pointer-equals', pointer: '/exitCode', value: result.exitCode },
        { type: 'exists', pointer: '/errorCodes/0' },
      ];
      stats.reRecordIds.push(manifest.id);
    }
    await writeFile(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, 'utf8');
  }
  process.stdout.write(
    `gen-orm-cases finalize: ok=${stats.ok} loadFailure=${stats.loadFailure} missing=${stats.missing.length}\n`,
  );
  for (const f of stats.failureModels.slice(0, 40)) process.stdout.write(`  FAIL ${f}\n`);
  if (stats.reRecordIds.length > 0) {
    const listPath = path.join(path.resolve(args.suite), '..', '..', '_tmp', 'wi14-rerecord-ids.txt');
    await writeFile(listPath, stats.reRecordIds.join('\n') + '\n', 'utf8');
    process.stdout.write(`gen-orm-cases finalize: re-record list written to ${listPath}\n`);
  }
  return 0;
}

// register: scan the db-migration case tree and add every not-yet-registered
// case to the suite.json registry (registry stays authoritative).
async function register(args) {
  const suitePath = path.join(path.resolve(args.suite), 'suite.json');
  const suite = JSON.parse(await readFile(suitePath, 'utf8'));
  const casesRoot = path.join(path.resolve(args.suite), 'cases', 'cli', 'db-migration');
  const entries = await readdir(casesRoot, { withFileTypes: true });
  const known = new Set(suite.cases.map((c) => c.id));
  const added = [];
  for (const e of entries) {
    if (!e.isDirectory()) continue;
    const manifestPath = path.join(casesRoot, e.name, 'case.json');
    let manifest;
    try {
      manifest = JSON.parse(await readFile(manifestPath, 'utf8'));
    } catch {
      continue;
    }
    if (known.has(manifest.id)) continue;
    suite.cases.push({
      id: manifest.id,
      path: `cases/cli/db-migration/${e.name}`,
    });
    added.push(manifest.id);
  }
  await writeFile(suitePath, `${JSON.stringify(suite, null, 2)}\n`, 'utf8');
  process.stdout.write(`gen-orm-cases register: added ${added.length} registry entries\n`);
  return 0;
}

async function main(argv) {
  const modes = ['generate', 'finalize', 'register'];
  const args = parseArgs(argv, modes);
  if (argv[0] === 'generate') return generate(args);
  if (argv[0] === 'register') return register(args);
  return finalize(args);
}

if (process.argv[1] && path.resolve(process.argv[1]) === path.resolve(import.meta.url.substring(7))) {
  main(process.argv.slice(2))
    .then((code) => process.exit(code))
    .catch((e) => {
      process.stderr.write(`gen-orm-cases: ${e.message}\n`);
      process.exit(1);
    });
}

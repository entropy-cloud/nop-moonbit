#!/usr/bin/env node
// gen-model-asset-corpus.mjs — generate the MoonBit verbatim/binary-vector
// corpus for the 13 asset-* families (WI17; plan
// docs/plans/nop-model-compat/2026-12-31-13900-wi17-model-asset-families-batch-classification-full-load-plan.md).
//
// Same verbatim-embed shape as the WI6/WI14/WI15 generator
// (gen-model-xml-corpus.mjs): every nopDir-checkable src item of the family
// is read LIVE from disk (zero sampling), text items verbatim embedded
// line-by-line with the inventory sha256 as the byte-fidelity carrier. Two
// WI17 extensions (plan OQ3/OQ4 adjudication surface):
// - binary items (NUL byte present: asset-xlsx all src items; asset-other
//   ttf/png/docx items) CANNOT round-trip through MoonBit string literals —
//   they get a registration vector instead: sha256 + byte length + first-4
//   bytes hex (magic anchor). Byte fidelity is carried by the sha256 vector
//   plus the tools/check-model-hashes.mjs live-disk guard (two-gate).
// - build copies (`target`/`_tmp` path segments) stay registered carriers:
//   NOT embedded, count asserted via the EXPECTED_* constants.
//
// Usage:
//   node nop-compat/tools/gen-model-asset-corpus.mjs [--inventory <json>] \
//     [--nop-dir <dir>] [--outdir <dir>]
//
// Generated output; regenerate, never hand-edit. The suite mirror is
// read-only; nopDir is read-only. Exit codes: 0 ok; 2 usage/environment
// error (inventory/sha/UTF-8 round-trip mismatch aborts generation).
import process from 'process';
import { readFile, writeFile } from 'fs/promises';
import path from 'path';
import { execFile as execFileCb } from 'child_process';
import { promisify } from 'util';
import { fileURLToPath } from 'url';

const execFile = promisify(execFileCb);

const HERE = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(HERE, '..', '..');
const DEFAULT_INVENTORY = path.join(
  REPO_ROOT,
  'nop-compat/suite/inventories/nop-builtin-models.json',
);
const DEFAULT_NOP_DIR = path.join(
  REPO_ROOT,
  '../nop-entropy-wt/nop-compat-migration',
);
const DEFAULT_OUTDIR = path.join(REPO_ROOT, 'nop-compat/runner');

// WI17 thirteen asset families (plan probe (1) pin-8d1d72abfe counts:
// 1427 items = src 726 + build 701). Prefixes feed struct/fn/const names.
const FAMILIES = [
  { family: 'asset-css', prefix: 'css', struct: 'CssCorpusItem', fn: 'css_corpus_items' },
  { family: 'asset-csv', prefix: 'csv', struct: 'CsvCorpusItem', fn: 'csv_corpus_items' },
  { family: 'asset-graphql', prefix: 'graphql', struct: 'GraphqlCorpusItem', fn: 'graphql_corpus_items' },
  { family: 'asset-html', prefix: 'html', struct: 'HtmlCorpusItem', fn: 'html_corpus_items' },
  { family: 'asset-java', prefix: 'java', struct: 'JavaCorpusItem', fn: 'java_corpus_items' },
  { family: 'asset-js', prefix: 'js', struct: 'JsCorpusItem', fn: 'js_corpus_items' },
  { family: 'asset-md', prefix: 'md', struct: 'MdCorpusItem', fn: 'md_corpus_items' },
  { family: 'asset-other', prefix: 'other', struct: 'OtherCorpusItem', fn: 'other_corpus_items' },
  { family: 'asset-properties', prefix: 'properties', struct: 'PropertiesCorpusItem', fn: 'properties_corpus_items' },
  { family: 'asset-sql', prefix: 'sql', struct: 'SqlCorpusItem', fn: 'sql_corpus_items' },
  { family: 'asset-ts', prefix: 'ts', struct: 'TsCorpusItem', fn: 'ts_corpus_items' },
  { family: 'asset-txt', prefix: 'txt', struct: 'TxtCorpusItem', fn: 'txt_corpus_items' },
  { family: 'asset-xlsx', prefix: 'xlsx', struct: 'XlsxCorpusItem', fn: 'xlsx_corpus_items' },
];

function escLine(line) {
  // Same escaping contract as gen-model-xml-corpus.mjs: `$` -> `\u{24}`
  // (MoonBit interpolates `${...}` inside plain string literals and has no
  // `\$` escape), backslash/quote/CR escaped to keep corpus text verbatim.
  return line
    .replace(/\\/g, '\\\\')
    .replace(/\$/g, '\\u{24}')
    .replace(/"/g, '\\"')
    .replace(/\r/g, '\\r');
}

function textExpr(text, indent) {
  const lines = text.split('\n');
  if (lines.length === 1) return `"${escLine(lines[0])}"`;
  const parts = lines.map((l, i) => {
    const tail = i < lines.length - 1 ? '\\n' : '';
    return `"${escLine(l)}${tail}"`;
  });
  return parts.join(` +\n${indent}`);
}

function isBuildCopy(p) {
  const segs = p.split('/');
  return segs.includes('target') || segs.some((s) => s.startsWith('_tmp'));
}

export async function main(argv = process.argv.slice(2)) {
  let inventoryPath = DEFAULT_INVENTORY;
  let nopDir = DEFAULT_NOP_DIR;
  let outdir = DEFAULT_OUTDIR;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--inventory') inventoryPath = argv[++i];
    else if (argv[i] === '--nop-dir') nopDir = argv[++i];
    else if (argv[i] === '--outdir') outdir = argv[++i];
    else {
      console.error(`[gen-model-asset-corpus] unknown argument: ${argv[i]}`);
      return 2;
    }
  }
  const inv = JSON.parse(await readFile(inventoryPath, 'utf8'));
  const drifted = [];
  const nonUtf8 = [];
  for (const spec of FAMILIES) {
    const all = inv.items.filter((it) => it.family === spec.family);
    const src = all.filter((it) => !isBuildCopy(it.path));
    const build = all.length - src.length;
    const out = [];
    out.push(`/// inventory \`${spec.family}\` family 全量语料（${all.length} items = src ${src.length} +`);
    out.push(`/// 构建副本 ${build}（registered carrier，parity WI3 裁决口径：登记不加载）。`);
    out.push('/// GENERATED FILE — node nop-compat/tools/gen-model-asset-corpus.mjs');
    out.push(`/// pin ${inv.pinnedCommit}；src 文本项从 nopDir live 文件原样嵌入（零抽样），`);
    out.push('/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验');
    out.push('/// （见 model_asset_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。');
    out.push('/// 二进制项（NUL 字节在位：xlsx 全族 src；other 族 ttf/png/docx 项）不经');
    out.push('/// 字符串字面量承载（无法无损 round-trip）→ 登记向量面 sha256 + byte_len');
    out.push('/// + magic4（前 4 字节 hex 锚），字节保真由 sha256 向量 + live-disk 守卫');
    out.push('/// 双闸承载（WI17 OQ3/OQ4 执行期裁定）。MoonBit 测试面无文件系统：');
    out.push('/// live-load 由生成器读取（本工具链无块字符串语法，逐行转义拼接承载）。');

    const textItems = [];
    const binItems = [];
    for (const it of src) {
      let raw = await readFile(path.join(nopDir, it.path));
      const { createHash } = await import('crypto');
      let sha = createHash('sha256').update(raw).digest('hex');
      if (sha !== it.sha256) {
        // nopDir HEAD drift (parity-wi4 registered carrier): recover the
        // PIN-era bytes read-only via `git show <pin>:<path>`; never touch
        // nopDir.
        const liveSha = sha;
        const pin = inv.pinnedCommit;
        const head = (await execFile('git', ['-C', nopDir, 'rev-parse', 'HEAD'])).stdout.trim();
        if (head === pin) {
          console.error(`[gen-model-asset-corpus] ${it.path}: sha mismatch at pin HEAD (live ${liveSha} vs inventory ${it.sha256})`);
          return 2;
        }
        const pinOut = await execFile('git', ['-C', nopDir, 'show', `${pin}:${it.path}`], { maxBuffer: 256 * 1024 * 1024, encoding: 'buffer' });
        raw = pinOut.stdout;
        sha = createHash('sha256').update(raw).digest('hex');
        if (sha !== it.sha256) {
          console.error(`[gen-model-asset-corpus] ${it.path}: pin recovery mismatch (pin ${sha} vs inventory ${it.sha256})`);
          return 2;
        }
        console.error(`[gen-model-asset-corpus] ${it.path}: HEAD drift ${head.slice(0, 8)} (live ${liveSha.slice(0, 8)}); pin bytes recovered read-only (attribution: parity-wi4 registered carrier)`);
        drifted.push(it.path);
      }
      const re = Buffer.from(raw.toString('utf8'), 'utf8');
      const losslessUtf8 = re.equals(raw);
      if (!losslessUtf8) {
        // WI17 execution-time adjudication: a non-lossless-UTF-8 text item
        // cannot verbatim-embed through MoonBit string literals; it rides
        // the binary registration-vector face (sha256 + byte_len + magic4),
        // byte fidelity carried by the live-disk guard. Zero sampling held:
        // the vector is still per-item.
        nonUtf8.push(it.path);
        binItems.push({ it, byteLen: raw.length, magic4: raw.subarray(0, 4).toString('hex') });
      } else if (raw.includes(0)) {
        binItems.push({ it, byteLen: raw.length, magic4: raw.subarray(0, 4).toString('hex') });
      } else {
        textItems.push({ it, text: raw.toString('utf8') });
      }
    }

    out.push('');
    out.push('///|');
    out.push('/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim；');
    out.push('/// 文本项 text=verbatim 嵌入）。');
    out.push('#derive(Eq, Debug)');
    out.push(`pub(all) struct ${spec.struct} {`);
    out.push('  path : String');
    out.push('  rel_path : String');
    out.push('  sha256 : String');
    out.push('  text : String');
    out.push('}');
    if (binItems.length > 0) {
      out.push('');
      out.push('///|');
      out.push('/// 二进制项登记向量（sha256 + byte_len + magic4；登记不加载，live-disk');
      out.push('/// 守卫承载字节保真——WI17 OQ4 二进制面裁定）。');
      out.push('#derive(Eq, Debug)');
      out.push(`pub(all) struct ${spec.struct.replace('CorpusItem', 'BinaryCorpusItem')} {`);
      out.push('  path : String');
      out.push('  rel_path : String');
      out.push('  sha256 : String');
      out.push('  byte_len : Int32');
      out.push('  magic4 : String');
      out.push('}');
    }
    out.push('');

    let n = 0;
    for (const t of textItems) {
      out.push('///|');
      out.push(`///文本常量 ${spec.prefix}_text_${n}`);
      out.push(`let ${spec.prefix}_text_${n} : String = ${textExpr(t.text, '  ')}`);
      out.push('');
      n += 1;
    }

    out.push('///|');
    out.push(`/// \`${spec.family}\` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。`);
    out.push(`pub fn ${spec.fn}() -> Array[${spec.struct}] {`);
    out.push('  [');
    n = 0;
    for (const t of textItems) {
      out.push('    {');
      out.push(`      path: "${t.it.path}",`);
      out.push(`      rel_path: "${t.it.relPath}",`);
      out.push(`      sha256: "${t.it.sha256}",`);
      out.push(`      text: ${spec.prefix}_text_${n},`);
      out.push('    },');
      n += 1;
    }
    out.push('  ]');
    out.push('}');
    out.push('');

    if (binItems.length > 0) {
      const binStruct = spec.struct.replace('CorpusItem', 'BinaryCorpusItem');
      const binFn = spec.fn.replace('_corpus_items', '_binary_corpus_items');
      out.push('///|');
      out.push(`/// \`${spec.family}\` family 全量 src 二进制项登记向量表（pin 顺序）。`);
      out.push(`pub fn ${binFn}() -> Array[${binStruct}] {`);
      out.push('  [');
      for (const b of binItems) {
        out.push('    {');
        out.push(`      path: "${b.it.path}",`);
        out.push(`      rel_path: "${b.it.relPath}",`);
        out.push(`      sha256: "${b.it.sha256}",`);
        out.push(`      byte_len: ${b.byteLen},`);
        out.push(`      magic4: "${b.magic4}",`);
        out.push('    },');
      }
      out.push('  ]');
      out.push('}');
      out.push('');
    }

    out.push('///|');
    out.push(`/// inventory \`${spec.family}\` family 全量 item 数（total = src + build）。`);
    out.push(`pub const EXPECTED_${spec.prefix.toUpperCase()}_COUNT : Int32 = ${all.length}`);
    out.push('');
    out.push('///|');
    out.push('/// src 侧 item 数（可检出、逐文件加载/校验断言面）。');
    out.push(`pub const EXPECTED_${spec.prefix.toUpperCase()}_SRC_COUNT : Int32 = ${src.length}`);
    out.push('');
    out.push('///|');
    out.push('/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。');
    out.push(`pub const EXPECTED_${spec.prefix.toUpperCase()}_BUILD_COUNT : Int32 = ${build}`);
    out.push('');

    const outFile = path.join(outdir, `model_${spec.prefix}_corpus.mbt`);
    const text = out.join('\n').replace(/\n+$/, '\n');
    await writeFile(outFile, text);
    const binNote = binItems.length > 0 ? ` (bin ${binItems.length})` : '';
    console.log(
      `[gen-model-asset-corpus] ${spec.family}: src ${src.length} + build ${build} = ${all.length}${binNote} -> ${path.relative(REPO_ROOT, outFile)}`,
    );
  }
  if (drifted.length > 0) {
    console.error(`[gen-model-asset-corpus] pin-recovered items: ${drifted.length}`);
  }
  for (const p of nonUtf8) {
    console.error(`[gen-model-asset-corpus] non-lossless-UTF-8 item -> binary-vector face: ${p}`);
  }
  return 0;
}

/* v8 ignore next */
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().then((code) => process.exit(code));
}

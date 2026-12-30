#!/usr/bin/env node
// gen-model-xml-corpus.mjs — generate the MoonBit verbatim corpus for the
// core XML model families view / xml-model (WI6 Phase 1) and xdef / xmeta
// (WI6 Phase 2; plan
// docs/plans/nop-model-compat/2026-12-30-9700-wi6-core-xml-model-families-plan.md).
//
// Same shape as the WI4 xbiz corpus generator output consumed by
// modules/nop-biz-model/src/bizmodel/corpus.mbt: every nopDir-checkable src
// item of the family is read LIVE from disk (zero sampling), verbatim
// embedded line-by-line (this toolchain has no block string syntax), and the
// inventory sha256 travels with each item as the byte-fidelity carrier.
// Build copies (`target`/`_tmp` path segments) are registered carriers under
// the parity WI3 adjudication — they are NOT embedded and get no load
// assertion; their count is asserted via the EXPECTED_* constants.
//
// Usage:
//   node nop-compat/tools/gen-model-xml-corpus.mjs [--inventory <json>] \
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
const DEFAULT_NOP_DIR = path.join(REPO_ROOT, '../nop-entropy-wt/nop-entropy-master');
const DEFAULT_OUTDIR = path.join(REPO_ROOT, 'nop-compat/runner');

const FAMILIES = [
  { family: 'view', prefix: 'view', struct: 'ModelViewCorpusItem', fn: 'view_corpus_items' },
  {
    family: 'xml-model',
    prefix: 'xmlmodel',
    struct: 'ModelXmlModelCorpusItem',
    fn: 'xmlmodel_corpus_items',
  },
  { family: 'xdef', prefix: 'xdef', struct: 'ModelXdefCorpusItem', fn: 'xdef_corpus_items' },
  {
    family: 'xmeta',
    prefix: 'xmeta',
    struct: 'ModelXmetaCorpusItem',
    fn: 'xmeta_corpus_items',
  },
  // WI14 six-family extension (plan
  // docs/plans/nop-model-compat/2026-12-31-11800-wi14-model-resource-config-families-plan.md):
  // resource/config model families, same verbatim embed + sha256 carrier
  // shape. Load faces differ per family (see model_config_corpus.mbt /
  // model_xml_corpus.mbt wrappers); this generator stays family-agnostic.
  {
    family: 'dict',
    prefix: 'dict',
    struct: 'DictCorpusItem',
    fn: 'dict_corpus_items',
  },
  {
    family: 'i18n',
    prefix: 'i18n',
    struct: 'I18nCorpusItem',
    fn: 'i18n_corpus_items',
  },
  {
    family: 'beans',
    prefix: 'beans',
    struct: 'BeansCorpusItem',
    fn: 'beans_corpus_items',
  },
  {
    family: 'json-config',
    prefix: 'jsonconfig',
    struct: 'JsonConfigCorpusItem',
    fn: 'jsonconfig_corpus_items',
  },
  {
    family: 'yaml-config',
    prefix: 'yamlconfig',
    struct: 'YamlConfigCorpusItem',
    fn: 'yamlconfig_corpus_items',
  },
  {
    family: 'yml-config',
    prefix: 'ymlconfig',
    struct: 'YmlConfigCorpusItem',
    fn: 'ymlconfig_corpus_items',
  },
  // WI15 eight-family extension (plan
  // docs/plans/nop-model-compat/2026-12-31-12500-wi15-model-template-gen-script-families-plan.md):
  // template / gen / script model families, same verbatim embed + sha256
  // carrier shape. Load faces differ per family (see
  // model_template_corpus.mbt wrappers); this generator stays
  // family-agnostic.
  {
    family: 'xpl',
    prefix: 'xpl',
    struct: 'XplCorpusItem',
    fn: 'xpl_corpus_items',
  },
  {
    family: 'xgen',
    prefix: 'xgen',
    struct: 'XgenCorpusItem',
    fn: 'xgen_corpus_items',
  },
  {
    family: 'xlib',
    prefix: 'xlib',
    struct: 'XlibCorpusItem',
    fn: 'xlib_corpus_items',
  },
  {
    family: 'xjs',
    prefix: 'xjs',
    struct: 'XjsCorpusItem',
    fn: 'xjs_corpus_items',
  },
  {
    family: 'xrun',
    prefix: 'xrun',
    struct: 'XrunCorpusItem',
    fn: 'xrun_corpus_items',
  },
  {
    family: 'xtask',
    prefix: 'xtask',
    struct: 'XtaskCorpusItem',
    fn: 'xtask_corpus_items',
  },
  {
    family: 'flux',
    prefix: 'flux',
    struct: 'FluxCorpusItem',
    fn: 'flux_corpus_items',
  },
  {
    family: 'prompt',
    prefix: 'prompt',
    struct: 'PromptCorpusItem',
    fn: 'prompt_corpus_items',
  },
];

function escLine(line) {
  // `$` -> `\u{24}`: MoonBit interpolates `${...}` inside plain string
  // literals and has no `\$` escape, so every dollar sign is escaped to keep
  // corpus text verbatim (probe-verified: `"\u{24}"` == "$").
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

export async function main(argv = process.argv.slice(2)) {
  let inventoryPath = DEFAULT_INVENTORY;
  let nopDir = DEFAULT_NOP_DIR;
  let outdir = DEFAULT_OUTDIR;
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--inventory') inventoryPath = argv[++i];
    else if (argv[i] === '--nop-dir') nopDir = argv[++i];
    else if (argv[i] === '--outdir') outdir = argv[++i];
    else {
      console.error(`[gen-model-xml-corpus] unknown argument: ${argv[i]}`);
      return 2;
    }
  }
  const inv = JSON.parse(await readFile(inventoryPath, 'utf8'));
  const drifted = [];
  for (const spec of FAMILIES) {
    const all = inv.items.filter((it) => it.family === spec.family);
    const src = all.filter(
      (it) => !it.path.split('/').includes('target') &&
        !it.path.split('/').some((s) => s.startsWith('_tmp')),
    );
    const build = all.length - src.length;
    const out = [];
    out.push(`/// inventory \`${spec.family}\` family 全量语料（${all.length} items = src ${src.length} +`);
    out.push(`/// 构建副本 ${build}（registered carrier，parity WI3 裁决口径：登记不加载）。`);
    out.push(`/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs`);
    out.push(`/// pin ${inv.pinnedCommit}；逐 item 从 nopDir live 文件原样嵌入（零抽样），`);
    out.push('/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验');
    out.push('/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。');
    out.push('/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入');
    out.push('/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。');
    out.push('');
    out.push('///|');
    out.push('/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。');
    out.push('#derive(Eq, Debug)');
    out.push(`pub(all) struct ${spec.struct} {`);
    out.push('  path : String');
    out.push('  rel_path : String');
    out.push('  sha256 : String');
    out.push('  text : String');
    out.push('}');
    out.push('');
    let n = 0;
    for (const it of src) {
      let raw = await readFile(path.join(nopDir, it.path));
      let re = Buffer.from(raw.toString('utf8'), 'utf8');
      if (!re.equals(raw)) {
        console.error(`[gen-model-xml-corpus] ${it.path}: not lossless UTF-8`);
        return 2;
      }
      const { createHash } = await import('crypto');
      let sha = createHash('sha256').update(re).digest('hex');
      if (sha !== it.sha256) {
        // nopDir HEAD drift (WI1 adjudicated attribution face): the shared
        // worktree's moving HEAD is not the lock face. Recover the PIN-era
        // bytes read-only via `git show <pin>:<path>`; never touch nopDir.
        const liveSha = sha;
        const pin = inv.pinnedCommit;
        const head = (await execFile('git', ['-C', nopDir, 'rev-parse', 'HEAD'])).stdout.trim();
        if (head === pin) {
          console.error(`[gen-model-xml-corpus] ${it.path}: sha mismatch at pin HEAD (live ${liveSha} vs inventory ${it.sha256})`);
          return 2;
        }
        const pinOut = await execFile('git', ['-C', nopDir, 'show', `${pin}:${it.path}`], { maxBuffer: 64 * 1024 * 1024, encoding: 'buffer' });
        raw = pinOut.stdout;
        re = Buffer.from(raw.toString('utf8'), 'utf8');
        if (!re.equals(raw)) {
          console.error(`[gen-model-xml-corpus] ${it.path}: pin bytes not lossless UTF-8`);
          return 2;
        }
        sha = createHash('sha256').update(re).digest('hex');
        if (sha !== it.sha256) {
          console.error(`[gen-model-xml-corpus] ${it.path}: pin recovery mismatch (pin ${sha} vs inventory ${it.sha256})`);
          return 2;
        }
        console.error(`[gen-model-xml-corpus] ${it.path}: HEAD drift ${head.slice(0, 8)} (live ${liveSha.slice(0, 8)}); pin bytes recovered read-only (attribution: parity-wi4 registered carrier)`);
        drifted.push(it.path);
      }
      out.push('///|');
      out.push(`///文本常量 ${spec.prefix}_text_${n}`);
      out.push(`let ${spec.prefix}_text_${n} : String = ${textExpr(re.toString('utf8'), '  ')}`);
      out.push('');
      n += 1;
    }
    out.push('///|');
    out.push(`/// \`${spec.family}\` family 全量 src item 表（pin 顺序 = inventory 顺序）。`);
    out.push(`pub fn ${spec.fn}() -> Array[${spec.struct}] {`);
    out.push('  [');
    n = 0;
    for (const it of src) {
      out.push('    {');
      out.push(`      path: "${it.path}",`);
      out.push(`      rel_path: "${it.relPath}",`);
      out.push(`      sha256: "${it.sha256}",`);
      out.push(`      text: ${spec.prefix}_text_${n},`);
      out.push('    },');
      n += 1;
    }
    out.push('  ]');
    out.push('}');
    out.push('');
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
    console.log(
      `[gen-model-xml-corpus] ${spec.family}: src ${src.length} + build ${build} = ${all.length} -> ${path.relative(REPO_ROOT, outFile)}`,
    );
  }
  return 0;
}

/* v8 ignore next */
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().then((code) => process.exit(code));
}

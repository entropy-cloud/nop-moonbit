#!/usr/bin/env node
// gen-inventory.mjs — generate the FULL builtin-model inventory of a fixed
// Nop worktree (WI14; owner doc docs/architecture/nop-compat-suite.md §3.1,
// scope doc §4.5).
//
// Usage:
//   node nop-compat/tools/gen-inventory.mjs --nop-dir <dir> --out <inventoryJson>
//
// Caliber (frozen, mirrored by check-inventory.mjs):
// - Builtin boundary: every regular file whose worktree-relative path contains
//   the path segment `_vfs` (the Nop virtual file system resource roots, which
//   live under `src/main/resources`, `src/test/resources`, compiled `target/*`
//   resource copies and `_tmp` scenario work copies alike — all of them are
//   `_vfs` content; resources OUTSIDE `_vfs` such as `src/test` fixture
//   non-VFS files and other `_tmp` output are NOT builtin and are excluded).
// - Family classification by extension (documented in FAMILIES / classify()).
// - Per item: worktree path, vfs-relative path, family, sha256.
// - Reference edges (orm items only): statically detectable `x:extends`
//   resource references and `dict=` dictionary references extracted from the
//   raw XML text. Edges are the statically detectable first-hop set only —
//   NOT a transitive closure (documented caliber; the transitive closure is
//   resolved by the production loader at record/verify time in the booted
//   VFS context).
//
// The Nop worktree is READ-ONLY for this tool. No third-party dependencies.
import process from 'process';
import { readdir, readFile, writeFile, stat } from 'fs/promises';
import path from 'path';
import { execFile as execFileCb } from 'child_process';
import { promisify } from 'util';
import { createHash } from 'crypto';

const execFile = promisify(execFileCb);

const SCHEMA = 'nop-compat-inventory/1';

// Curated extension → family map. `*.orm.xml` is the mandatory FULL family;
// everything else is registered per its extension (scope §4.5: builtin
// models/DSL/templates/config are inventoried as a whole, never sampled).
const EXT_FAMILIES = {
  '.orm.xml': 'orm',
  '.xdef': 'xdef',
  '.xmeta': 'xmeta',
  '.xbiz': 'xbiz',
  '.xdsl': 'xdsl',
  '.xpl': 'xpl',
  '.xlib': 'xlib',
  '.xwf': 'xwf',
  '.xgen': 'xgen',
  '.xjs': 'xjs',
  '.xrun': 'xrun',
  '.xtask': 'xtask',
  '.xdoc': 'xdoc',
  '.xpt': 'xpt',
  '.xt': 'xt',
};

// Double-extension token → family (XML/YAML/JSON model families).
const SUBEXT_FAMILIES = new Set([
  'orm',
  'dict',
  'view',
  'beans',
  'task',
  'rule',
  'dialect',
  'migration',
  'api',
  'action-auth',
  'data-auth',
  'sql-lib',
  'mapper',
  'register-model',
  'record-mappings',
  'xpt',
  'stream',
]);

// Plain extension → fallback family for non-model assets (config/templates).
const PLAIN_FAMILIES = {
  '.yaml': 'yaml-config',
  '.yml': 'yml-config',
  '.json': 'json-config',
  '.json5': 'json-config',
  '.xlsx': 'asset-xlsx',
  '.java': 'asset-java',
  '.js': 'asset-js',
  '.ts': 'asset-ts',
  '.sql': 'asset-sql',
  '.md': 'asset-md',
  '.txt': 'asset-txt',
  '.csv': 'asset-csv',
  '.html': 'asset-html',
  '.htm': 'asset-html',
  '.css': 'asset-css',
  '.properties': 'asset-properties',
  '.graphql': 'asset-graphql',
};

// F-2 (WI17 audit): semantic YAML suffix tokens split the heterogeneous
// `yaml-config` bucket BEFORE the plain `.yaml` fallback — AMIS pages,
// prompt templates, i18n bundles and flux configs are distinct resource
// kinds even though they all end in `.yaml`. Plain `.yaml` (and every
// non-listed suffix) stays in `yaml-config`.
const YAML_SUFFIX_FAMILIES = [
  ['.page.yaml', 'amis-page'],
  ['.prompt.yaml', 'prompt'],
  ['.i18n.yaml', 'i18n'],
  ['.flux.yaml', 'flux'],
];

export function classify(relPath) {
  const lower = relPath.toLowerCase();
  for (const [ext, family] of Object.entries(EXT_FAMILIES)) {
    if (lower.endsWith(ext)) return family;
  }
  const sub = /\.([a-z0-9-]+)\.(xml|yaml|yml|json|json5)$/.exec(lower);
  if (sub && SUBEXT_FAMILIES.has(sub[1])) return sub[1];
  for (const [suffix, family] of YAML_SUFFIX_FAMILIES) {
    if (lower.endsWith(suffix)) return family;
  }
  const plain = path.extname(lower);
  if (PLAIN_FAMILIES[plain]) return PLAIN_FAMILIES[plain];
  if (plain === '.xml') return 'xml-model';
  return 'asset-other';
}

async function walkFiles(dir, rootDir, acc) {
  let entries;
  try {
    entries = await readdir(dir, { withFileTypes: true });
  } catch {
    return;
  }
  for (const e of entries) {
    const full = path.join(dir, e.name);
    if (e.name === '.git' || e.name === 'node_modules') continue;
    if (e.isDirectory()) {
      await walkFiles(full, rootDir, acc);
    } else if (e.isFile()) {
      acc.push(path.relative(rootDir, full).split(path.sep).join('/'));
    }
  }
}

// Extract statically detectable reference edges of an ORM model from its raw
// text: `x:extends` resource references and `dict="..."` attribute references.
// Statically detectable first-hop edges only — documented caliber (see header).
export function ormReferenceEdges(text) {
  const edges = [];
  const seen = new Set();
  const push = (type, target) => {
    const key = `${type}\u0000${target}`;
    if (!seen.has(key)) {
      seen.add(key);
      edges.push({ type, target });
    }
  };
  const extendsRe = /x:extends="([^"]*)"/g;
  let m;
  while ((m = extendsRe.exec(text)) !== null) {
    for (const target of m[1].trim().split(/\s+/)) {
      if (target) push('extends', target);
    }
  }
  const dictRe = /dict="([^"]*)"/g;
  while ((m = dictRe.exec(text)) !== null) {
    const target = m[1].trim();
    if (target) push('dict', target);
  }
  return edges;
}

function isVfsPath(relPath) {
  return relPath.split('/').includes('_vfs');
}

export function vfsRelPath(worktreeRelPath) {
  const parts = worktreeRelPath.split('/');
  const i = parts.lastIndexOf('_vfs');
  return parts.slice(i + 1).join('/');
}

async function gitRevParse(nopDir) {
  const { stdout } = await execFile('git', ['-C', nopDir, 'rev-parse', 'HEAD']);
  return stdout.trim();
}

// Repo root of the nop-moonbit workspace, resolved from a starting directory
// (git toplevel; falls back to the start dir itself outside a git repo).
// The inventory's `nopDir` is written RELATIVE to this root (F-1: the artifact
// must stay host-path free and portable; check-inventory.mjs mirrors this
// resolution). Returns a POSIX-style path ('.' for the root itself).
export async function repoRootFrom(startDir) {
  try {
    const { stdout } = await execFile('git', ['-C', startDir, 'rev-parse', '--show-toplevel']);
    return path.resolve(stdout.trim());
  } catch {
    return path.resolve(startDir);
  }
}

export function repoRelative(repoRoot, absDir) {
  const rel = path.relative(path.resolve(repoRoot), path.resolve(absDir));
  return rel.split(path.sep).join('/') || '.';
}

// The declared dialect registry of nop-dao (`_vfs/nop/dao/dialect`, 18 files
// at the pinned commit). Real-DB dialects require a live database host; the
// remaining entries are the default base / capability mixins / special-store
// and reverse-engineering helpers. This classification is the §7 report
// vocabulary carrier for the database-dialect support face (WI14).
const REAL_DB_DIALECTS = new Set([
  'db2',
  'dm',
  'duckdb',
  'h2',
  'h2gis',
  'mariadb',
  'mssql',
  'mysql',
  'mysql5.7',
  'oracle',
  'postgresql',
  'postgis',
  'tdengine',
]);
const NON_DB_DIALECT_KINDS = {
  default: 'default-base',
  es: 'special-store',
  'geo-support': 'capability-mixin',
  'oracle-reverse': 'reverse-helper',
  'window-expr-support': 'capability-mixin',
};

function parseArgs(argv) {
  const args = { 'nop-dir': null, out: null };
  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (!a.startsWith('--')) throw new Error(`unexpected argument '${a}'`);
    const key = a.slice(2);
    if (!(key in args)) throw new Error(`unknown option '--${key}'`);
    if (argv[i + 1] === undefined) throw new Error(`option '--${key}' needs a value`);
    args[key] = argv[i + 1];
    i += 1;
  }
  if (!args['nop-dir'] || !args.out) {
    throw new Error("usage: gen-inventory.mjs --nop-dir <dir> --out <inventoryJson>");
  }
  return args;
}

export async function main(argv) {
  const args = parseArgs(argv);
  const nopDir = path.resolve(args['nop-dir']);
  const st = await stat(nopDir);
  if (!st.isDirectory()) throw new Error(`--nop-dir is not a directory: ${nopDir}`);
  const pinnedCommit = await gitRevParse(nopDir);
  // F-1: the inventory artifact carries nopDir as a REPO-ROOT-RELATIVE path
  // (never the resolved absolute host path); check-inventory.mjs resolves it
  // back against the repo root, and --nop-dir still overrides.
  const nopDirField = repoRelative(await repoRootFrom(process.cwd()), nopDir);
  const files = [];
  await walkFiles(nopDir, nopDir, files);
  const items = [];
  const families = new Map();
  for (const rel of files) {
    if (!isVfsPath(rel)) continue;
    const family = classify(rel);
    const bytes = await readFile(path.join(nopDir, rel));
    const sha256 = createHash('sha256').update(bytes).digest('hex');
    const item = {
      path: rel,
      relPath: vfsRelPath(rel),
      family,
      sha256,
    };
    if (family === 'orm') {
      const edges = ormReferenceEdges(bytes.toString('utf8'));
      if (edges.length > 0) item.referencedEdges = edges;
    }
    items.push(item);
    families.set(family, (families.get(family) || 0) + 1);
  }
  items.sort((a, b) => (a.path < b.path ? -1 : a.path > b.path ? 1 : 0));
  const familyList = [...families.entries()]
    .sort((a, b) => a[0] < b[0] ? -1 : 1)
    .map(([family, count]) => ({ family, count }));
  // Canonical dialect registry annotation (dedup by dialect name across
  // worktree copies; the authoritative copy is the nop-dao main registry).
  const dialectByName = new Map();
  for (const rel of files) {
    const m = /\/_vfs\/nop\/dao\/dialect\/([A-Za-z0-9_.-]+)\.dialect\.xml$/.exec(rel);
    if (!m) continue;
    if (!dialectByName.has(m[1])) dialectByName.set(m[1], rel);
  }
  const dialectRegistry = [...dialectByName.keys()].sort().map((name) => {
    if (REAL_DB_DIALECTS.has(name)) {
      return {
        name,
        kind: 'real-db',
        requires: 'live database host',
        notRun: 'host-unavailable',
        case: name === 'h2' ? 'cli:db-migration#h2-migrate-observable' : null,
      };
    }
    return { name, kind: NON_DB_DIALECT_KINDS[name] || 'capability-mixin' };
  });
  const inventory = {
    schema: SCHEMA,
    pinnedCommit,
    nopDir: nopDirField,
    generatedAt: new Date().toISOString(),
    caliber: {
      builtinBoundary:
        'every regular file under a `_vfs` path segment of the pinned Nop worktree (src/test `_vfs` fixtures and target/_tmp resource copies included; non-_vfs resources excluded)',
      familyRule:
        'curated extension map (orm/xdef/xmeta/xbiz/xdsl-family/dict/double-extension xml families); semantic yaml suffix tokens (amis-page/prompt/i18n/flux); fallback by plain extension',
      referenceEdges:
        'orm items only: statically detectable x:extends + dict= first-hop edges from raw model text; NOT a transitive closure (the production loader resolves the full closure in the booted VFS context at record/verify time)',
    },
    families: familyList,
    dialectRegistry,
    items,
  };
  await writeFile(args.out, `${JSON.stringify(inventory, null, 2)}\n`, 'utf8');
  process.stdout.write(
    `gen-inventory: pinned ${pinnedCommit} items=${items.length} families=${familyList.length}\n`,
  );
  for (const f of familyList) process.stdout.write(`  ${f.family}: ${f.count}\n`);
  return 0;
}

// Direct execution entry (import-safe for tests).
if (process.argv[1] && path.resolve(process.argv[1]) === path.resolve(import.meta.url.substring(7))) {
  main(process.argv.slice(2))
    .then((code) => process.exit(code))
    .catch((e) => {
      process.stderr.write(`gen-inventory: ${e.message}\n`);
      process.exit(1);
    });
}

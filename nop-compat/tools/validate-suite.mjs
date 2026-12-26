#!/usr/bin/env node
// validate-suite.mjs — nop-compat suite corpus validator (incubation tooling).
//
// Usage:
//   node nop-compat/tools/validate-suite.mjs <suiteDir> [--digest] [--report <reportFile>]
//
//   <suiteDir>        suite corpus root (the directory holding suite.json)
//   --digest          print the computed suiteDigest value
//   --report <file>   additionally validate a verification report file (nop-compat-report/1)
//
// Validates: strict JSON (no comments / trailing commas / JSON5, hand-rolled
// scanner with file:line:col diagnostics), suite.json + case.json structural
// formats (nop-compat-suite/1, nop-compat-case/1), case id <-> directory
// consistency, case-relative paths that must not escape the case directory,
// referenced input/expected/checks file existence, bidirectional consistency
// between the suite.json case registry and the cases/ tree, and the frozen
// suiteDigest algorithm (hex(SHA-256) over len(path)||0x00||path||0x00||
// len(bytes)||0x00||bytes of every file under suite/ except suite.json itself,
// paths sorted lexicographically, relative to suiteDir with '/' separators).
//
// Diagnostics: `<file>:<line>:<col> <code> <message>`; exit 1 on any violation,
// exit 2 on usage errors. No third-party dependencies.

import { readdir, readFile } from 'fs/promises';
import path from 'path';
import { createHash } from 'crypto';

const SURFACES = [
  'http',
  'graphql',
  'rpc',
  'dsl',
  'config',
  'storage',
  'format',
  'protocol',
  'cli',
];
const SURFACE_SET = new Set(SURFACES);
const COMPARATORS = ['json-normalized', 'text-exact', 'bytes-exact', 'numeric-close'];
const COMPARATOR_SET = new Set(COMPARATORS);
const ASSERTION_TYPES = [
  'http-status',
  'json-pointer-equals',
  'exists',
  'absent',
  'error-code',
  'array-length',
  'unordered-set-equals',
  'numeric-close',
];
const ASSERTION_TYPE_SET = new Set(ASSERTION_TYPES);
const STATUSES = ['pass', 'fail', 'not-run', 'error'];
const REASONS = ['host-unavailable', 'unsupported-backend', 'missing-capability'];
const SEMVER_PATTERN = /^[0-9]+\.[0-9]+\.[0-9]+$/;
const CASE_ID_PATTERN = new RegExp(
  `^(${SURFACES.join('|')}):[A-Za-z0-9_][A-Za-z0-9_.-]*#[a-z0-9]+(-[a-z0-9]+)*$`,
  'u',
);
const FEATURE_PATTERN = /^[A-Za-z0-9_][A-Za-z0-9_.-]*$/u;
const SCENARIO_PATTERN = /^[a-z0-9]+(-[a-z0-9]+)*$/u;
const STEP_ID_PATTERN = /^[a-z0-9]+(-[a-z0-9]+)*$/u;
const ACTION_PATTERN = /^[a-z][a-z0-9]*(\.[a-z][a-z0-9]*)+$/u;
const CHECK_ID_PATTERN = /^[A-Za-z0-9][A-Za-z0-9_.-]*$/u;
const HEX64_PATTERN = /^[0-9a-f]{64}$/u;
const JSON_POINTER_PATTERN = /^(\/([^/~]|~[01])*)*$/u;

class Diagnostic {
  constructor(file, line, col, code, message) {
    this.file = file;
    this.line = line;
    this.col = col;
    this.code = code;
    this.message = message;
  }

  format() {
    return `${this.file}:${this.line}:${this.col} ${this.code} ${this.message}`;
  }
}

// ---------------------------------------------------------------------------
// Strict JSON scanner: tokenizes with line:col tracking, then parses. Rejects
// comments, trailing commas, single quotes, unquoted keys, JSON5 number
// literals, duplicate keys and trailing content — every failure carries the
// exact position of the offending token.
// ---------------------------------------------------------------------------

const PUNCTUATORS = new Set(['{', '}', '[', ']', ':', ',']);

function tokenize(file, text) {
  const tokens = [];
  let line = 1;
  let col = 1;
  let index = 0;
  const length = text.length;

  const advance = (count = 1) => {
    for (let i = 0; i < count; i += 1) {
      if (text[index] === '\n') {
        line += 1;
        col = 1;
      } else {
        col += 1;
      }
      index += 1;
    }
  };

  while (index < length) {
    const ch = text[index];
    if (ch === ' ' || ch === '\t' || ch === '\n' || ch === '\r') {
      advance();
      continue;
    }
    const tokenLine = line;
    const tokenCol = col;
    if (ch === '/') {
      if (text[index + 1] === '/' || text[index + 1] === '*') {
        throw new Diagnostic(
          file,
          tokenLine,
          tokenCol,
          'E-PARSE-COMMENT',
          'comments are not allowed in strict JSON',
        );
      }
      throw new Diagnostic(
        file,
        tokenLine,
        tokenCol,
        'E-PARSE-CHAR',
        `unexpected character '${ch}'`,
      );
    }
    if (PUNCTUATORS.has(ch)) {
      tokens.push({ type: ch, line: tokenLine, col: tokenCol });
      advance();
      continue;
    }
    if (ch === '"') {
      advance();
      let value = '';
      let closed = false;
      while (index < length) {
        const c = text[index];
        if (c === '"') {
          advance();
          closed = true;
          break;
        }
        if (c === '\\') {
          advance();
          const esc = text[index];
          if (esc === undefined) break;
          if ('"\\/bfnrt'.includes(esc)) {
            value += esc === 'b' ? '\b' : esc === 'f' ? '\f' : esc === 'n' ? '\n' : esc === 'r' ? '\r' : esc === 't' ? '\t' : esc;
            advance();
            continue;
          }
          if (esc === 'u') {
            advance();
            const hex = text.slice(index, index + 4);
            if (!/^[0-9a-fA-F]{4}$/u.test(hex)) {
              throw new Diagnostic(
                file,
                line,
                col,
                'E-PARSE-STRING',
                'invalid \\u escape (need exactly 4 hex digits)',
              );
            }
            value += String.fromCharCode(parseInt(hex, 16));
            advance(4);
            continue;
          }
          throw new Diagnostic(
            file,
            line,
            col - 1,
            'E-PARSE-STRING',
            `invalid escape '\\${esc}'`,
          );
        }
        if (c.charCodeAt(0) < 0x20) {
          throw new Diagnostic(
            file,
            line,
            col,
            'E-PARSE-STRING',
            'unescaped control character in string',
          );
        }
        value += c;
        advance();
      }
      if (!closed) {
        throw new Diagnostic(file, tokenLine, tokenCol, 'E-PARSE-STRING', 'unterminated string');
      }
      tokens.push({ type: 'string', value, line: tokenLine, col: tokenCol });
      continue;
    }
    if (ch === '-' || (ch >= '0' && ch <= '9')) {
      const start = index;
      let rest = text.slice(index);
      const match = rest.match(/^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?/u);
      if (!match || match[0] === '' || match[0] === '-') {
        throw new Diagnostic(
          file,
          tokenLine,
          tokenCol,
          'E-PARSE-NUMBER',
          `invalid number literal starting at '${text.slice(index, index + 8)}'`,
        );
      }
      advance(match[0].length);
      // Reject JSON5 number forms the regex would otherwise accept partially.
      const after = text[index];
      if (after !== undefined && /[0-9a-zA-Z_.+-]/u.test(after)) {
        throw new Diagnostic(
          file,
          tokenLine,
          tokenCol,
          'E-PARSE-NUMBER',
          `invalid JSON5-style number literal '${text.slice(start, index + 1)}…'`,
        );
      }
      tokens.push({
        type: 'number',
        value: Number(match[0]),
        line: tokenLine,
        col: tokenCol,
      });
      continue;
    }
    if (/[a-zA-Z_]/u.test(ch)) {
      const word = /^[a-zA-Z_][a-zA-Z0-9_]*/u.exec(text.slice(index))[0];
      if (word === 'true' || word === 'false' || word === 'null') {
        tokens.push({
          type: word === 'null' ? 'null' : 'boolean',
          value: word === 'true',
          line: tokenLine,
          col: tokenCol,
        });
        advance(word.length);
        continue;
      }
      throw new Diagnostic(
        file,
        tokenLine,
        tokenCol,
        'E-PARSE-TOKEN',
        `unexpected token '${word}' (unquoted keys and NaN/Infinity are not allowed in strict JSON)`,
      );
    }
    if (ch === "'") {
      throw new Diagnostic(
        file,
        tokenLine,
        tokenCol,
        'E-PARSE-CHAR',
        "single-quoted strings are not allowed in strict JSON",
      );
    }
    throw new Diagnostic(
      file,
      tokenLine,
      tokenCol,
      'E-PARSE-CHAR',
      `unexpected character '${ch}'`,
    );
  }
  return tokens;
}

// Parse nodes: { kind, line, col, value?, props?: [{key, keyLine, keyCol, value}], items? }
function parseTokens(file, tokens) {
  let pos = 0;
  const peek = () => tokens[pos];
  const next = () => tokens[pos];

  function expectClosing(closer) {
    const token = peek();
    if (!token || token.type !== closer) {
      if (!token) {
        throw new Diagnostic(file, 1, 1, 'E-PARSE-EOF', `unexpected end of input, expected '${closer}'`);
      }
      throw new Diagnostic(
        file,
        token.line,
        token.col,
        'E-PARSE-TOKEN',
        `expected '${closer}' but found '${token.type === 'string' ? 'string' : token.type}'`,
      );
    }
    pos += 1;
  }

  function parseValue() {
    const token = peek();
    if (!token) {
      throw new Diagnostic(file, 1, 1, 'E-PARSE-EOF', 'unexpected end of input, expected a value');
    }
    if (token.type === '{') return parseObject();
    if (token.type === '[') return parseArray();
    if (token.type === 'string' || token.type === 'number' || token.type === 'boolean' || token.type === 'null') {
      pos += 1;
      return {
        kind: token.type,
        value: token.value,
        line: token.line,
        col: token.col,
      };
    }
    throw new Diagnostic(
      file,
      token.line,
      token.col,
      'E-PARSE-TOKEN',
      `unexpected token '${token.type}' where a value was expected`,
    );
  }

  function parseObject() {
    const open = next();
    pos += 1;
    const node = { kind: 'object', line: open.line, col: open.col, props: [] };
    const seen = new Map();
    if (peek() && peek().type === '}') {
      pos += 1;
      return node;
    }
    for (;;) {
      const keyToken = peek();
      if (!keyToken || keyToken.type !== 'string') {
        if (!keyToken) {
          throw new Diagnostic(file, 1, 1, 'E-PARSE-EOF', 'unexpected end of input inside object');
        }
        throw new Diagnostic(
          file,
          keyToken.line,
          keyToken.col,
          'E-PARSE-TOKEN',
          'object keys must be double-quoted strings in strict JSON',
        );
      }
      pos += 1;
      if (seen.has(keyToken.value)) {
        throw new Diagnostic(
          file,
          keyToken.line,
          keyToken.col,
          'E-PARSE-DUP-KEY',
          `duplicate object key '${keyToken.value}'`,
        );
      }
      seen.set(keyToken.value, true);
      const colon = peek();
      if (!colon || colon.type !== ':') {
        if (!colon) {
          throw new Diagnostic(file, 1, 1, 'E-PARSE-EOF', "unexpected end of input, expected ':'");
        }
        throw new Diagnostic(
          file,
          colon.line,
          colon.col,
          'E-PARSE-TOKEN',
          `expected ':' after object key`,
        );
      }
      pos += 1;
      const value = parseValue();
      node.props.push({
        key: keyToken.value,
        keyLine: keyToken.line,
        keyCol: keyToken.col,
        value,
      });
      const separator = peek();
      if (!separator) {
        throw new Diagnostic(file, 1, 1, 'E-PARSE-EOF', "unexpected end of input, expected ',' or '}'");
      }
      if (separator.type === ',') {
        pos += 1;
        const after = peek();
        if (after && after.type === '}') {
          throw new Diagnostic(
            file,
            separator.line,
            separator.col,
            'E-PARSE-TRAILING-COMMA',
            'trailing comma before object closing brace',
          );
        }
        continue;
      }
      if (separator.type === '}') {
        pos += 1;
        return node;
      }
      throw new Diagnostic(
        file,
        separator.line,
        separator.col,
        'E-PARSE-TOKEN',
        `expected ',' or '}' in object`,
      );
    }
  }

  function parseArray() {
    const open = next();
    pos += 1;
    const node = { kind: 'array', line: open.line, col: open.col, items: [] };
    if (peek() && peek().type === ']') {
      pos += 1;
      return node;
    }
    for (;;) {
      node.items.push(parseValue());
      const separator = peek();
      if (!separator) {
        throw new Diagnostic(file, 1, 1, 'E-PARSE-EOF', "unexpected end of input, expected ',' or ']'");
      }
      if (separator.type === ',') {
        pos += 1;
        const after = peek();
        if (after && after.type === ']') {
          throw new Diagnostic(
            file,
            separator.line,
            separator.col,
            'E-PARSE-TRAILING-COMMA',
            'trailing comma before array closing bracket',
          );
        }
        continue;
      }
      if (separator.type === ']') {
        pos += 1;
        return node;
      }
      throw new Diagnostic(
        file,
        separator.line,
        separator.col,
        'E-PARSE-TOKEN',
        `expected ',' or ']' in array`,
      );
    }
  }

  const root = parseValue();
  const tail = peek();
  if (tail) {
    throw new Diagnostic(
      file,
      tail.line,
      tail.col,
      'E-PARSE-TAIL',
      'unexpected content after the root JSON value',
    );
  }
  return root;
}

// ---------------------------------------------------------------------------
// Structural validation helpers
// ---------------------------------------------------------------------------

function typeLabel(node) {
  switch (node.kind) {
    case 'object':
      return 'object';
    case 'array':
      return 'array';
    case 'string':
      return 'string';
    case 'number':
      return 'number';
    case 'boolean':
      return 'boolean';
    default:
      return 'null';
  }
}

class Ctx {
  constructor() {
    this.diagnostics = [];
  }

  diag(file, line, col, code, message) {
    this.diagnostics.push(new Diagnostic(file, line, col, code, message));
  }

  hasErrors() {
    return this.diagnostics.length > 0;
  }
}

function prop(node, key) {
  if (!node || node.kind !== 'object') return undefined;
  return node.props.find((entry) => entry.key === key);
}

function requireObject(ctx, file, node, where) {
  if (node && node.kind === 'object') return true;
  const line = node ? node.line : 1;
  const col = node ? node.col : 1;
  ctx.diag(file, line, col, 'E-STRUCT', `${where} must be an object, found ${node ? typeLabel(node) : 'nothing'}`);
  return false;
}

function requireProps(ctx, file, node, where, names) {
  for (const name of names) {
    if (!prop(node, name)) {
      ctx.diag(file, node.line, node.col, 'E-MISSING-KEY', `${where} is missing required key '${name}'`);
    }
  }
}

function stringOf(entry) {
  return entry && entry.value.kind === 'string' ? entry.value.value : null;
}

function requireString(ctx, file, entry, where) {
  if (entry && entry.value.kind === 'string') return entry.value.value;
  const line = entry ? entry.value.line : 1;
  const col = entry ? entry.value.col : 1;
  ctx.diag(file, line, col, 'E-TYPE', `${where} must be a string`);
  return null;
}

function caseDirOf(id) {
  const match = /^([^:]+):([^#]+)#(.+)$/u.exec(id);
  if (!match) return null;
  return `cases/${match[1]}/${match[2]}/${match[3]}`;
}

// Case-relative path must exist inside the case directory: not absolute, no
// '..' escape, no empty segments, no drive/backslash tricks.
function isSafeRelativePath(value) {
  if (typeof value !== 'string' || value === '') return false;
  if (value.includes('\\') || value.includes('\0')) return false;
  if (path.posix.isAbsolute(value) || /^[A-Za-z]:/u.test(value)) return false;
  const segments = value.split('/');
  return segments.every((segment) => segment !== '' && segment !== '.');
}

function escapesCaseDir(value) {
  return typeof value === 'string' && value.split('/').includes('..');
}

async function pathExists(rootDir, relPath) {
  try {
    await readdir(path.join(rootDir, relPath), { withFileTypes: true });
    return true;
  } catch (error) {
    if (error.code === 'ENOTDIR') return true; // exists but is a file
    return false;
  }
}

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

function parseStrict(ctx, file, text) {
  try {
    const tokens = tokenize(file, text);
    return parseTokens(file, tokens);
  } catch (error) {
    if (error instanceof Diagnostic) {
      ctx.diagnostics.push(error);
      return null;
    }
    throw error;
  }
}

// ---------------------------------------------------------------------------
// suite.json validation
// ---------------------------------------------------------------------------

function validateIdShape(ctx, file, entry, id) {
  if (id === null) return null;
  if (!CASE_ID_PATTERN.test(id)) {
    ctx.diag(
      file,
      entry.value.line,
      entry.value.col,
      'E-ID-FORMAT',
      `case id '${id}' must match <surface>:<feature>#<scenario> with surface in ${SURFACES.join('|')}`,
    );
    return null;
  }
  return id;
}

async function validateSuite(ctx, suiteDir, suiteNode, digestValue) {
  const file = 'suite.json';
  if (!requireObject(ctx, file, suiteNode, 'suite.json root')) return;
  requireProps(ctx, file, suiteNode, 'suite.json root', [
    'schema',
    'suiteVersion',
    'caseSchema',
    'surfaces',
    'comparators',
    'drivers',
    'cases',
    'suiteDigest',
  ]);

  const schemaEntry = prop(suiteNode, 'schema');
  if (schemaEntry && stringOf(schemaEntry) !== 'nop-compat-suite/1') {
    ctx.diag(file, schemaEntry.value.line, schemaEntry.value.col, 'E-SCHEMA', `suite.json 'schema' must be "nop-compat-suite/1", found '${stringOf(schemaEntry)}'`);
  }
  const caseSchemaEntry = prop(suiteNode, 'caseSchema');
  if (caseSchemaEntry && stringOf(caseSchemaEntry) !== 'nop-compat-case/1') {
    ctx.diag(file, caseSchemaEntry.value.line, caseSchemaEntry.value.col, 'E-SCHEMA', `suite.json 'caseSchema' must be "nop-compat-case/1", found '${stringOf(caseSchemaEntry)}'`);
  }

  const suiteVersionEntry = prop(suiteNode, 'suiteVersion');
  const suiteVersion = requireString(ctx, file, suiteVersionEntry, "suite.json 'suiteVersion'");
  if (suiteVersion !== null && !SEMVER_PATTERN.test(suiteVersion)) {
    ctx.diag(file, suiteVersionEntry.value.line, suiteVersionEntry.value.col, 'E-SEMVER', `'suiteVersion' must be SemVer (X.Y.Z), found '${suiteVersion}'`);
  }

  // surfaces: subset of the frozen enum, unique, canonical order.
  const surfacesEntry = prop(suiteNode, 'surfaces');
  if (surfacesEntry) {
    const surfacesNode = surfacesEntry.value;
    if (surfacesNode.kind === 'array') {
      const seen = new Set();
      let lastIndex = -1;
      surfacesNode.items.forEach((item, itemIndex) => {
        const surface = item.kind === 'string' ? item.value : null;
        if (surface === null || !SURFACE_SET.has(surface)) {
          ctx.diag(file, item.line, item.col, 'E-SURFACE', `surfaces[${itemIndex}] '${String(surface)}' is outside the frozen surface enum`);
          return;
        }
        if (seen.has(surface)) {
          ctx.diag(file, item.line, item.col, 'E-SURFACE', `surfaces[${itemIndex}] duplicates '${surface}'`);
          return;
        }
        seen.add(surface);
        const index = SURFACES.indexOf(surface);
        if (index < lastIndex) {
          ctx.diag(file, item.line, item.col, 'E-SURFACE', `surfaces[${itemIndex}] breaks the canonical surface order`);
        }
        lastIndex = index;
      });
    } else {
      ctx.diag(file, surfacesNode.line, surfacesNode.col, 'E-TYPE', "'surfaces' must be an array");
    }
  }

  // comparators: subset of the frozen catalogue, unique.
  const comparatorsEntry = prop(suiteNode, 'comparators');
  if (comparatorsEntry) {
    const comparatorsNode = comparatorsEntry.value;
    if (comparatorsNode.kind === 'array') {
      const seen = new Set();
      comparatorsNode.items.forEach((item, itemIndex) => {
        const comparator = item.kind === 'string' ? item.value : null;
        if (comparator === null || !COMPARATOR_SET.has(comparator)) {
          ctx.diag(file, item.line, item.col, 'E-COMPARATOR', `comparators[${itemIndex}] '${String(comparator)}' is outside the frozen comparator set`);
        } else if (seen.has(comparator)) {
          ctx.diag(file, item.line, item.col, 'E-COMPARATOR', `comparators[${itemIndex}] duplicates '${comparator}'`);
        }
        seen.add(comparator);
      });
    } else {
      ctx.diag(file, comparatorsNode.line, comparatorsNode.col, 'E-TYPE', "'comparators' must be an array");
    }
  }

  // drivers entries.
  const driversEntry = prop(suiteNode, 'drivers');
  if (driversEntry && driversEntry.value.kind === 'array') {
    for (let itemIndex = 0; itemIndex < driversEntry.value.items.length; itemIndex += 1) {
      const item = driversEntry.value.items[itemIndex];
      const where = `drivers[${itemIndex}]`;
      if (!requireObject(ctx, file, item, where)) continue;
      requireProps(ctx, file, item, where, ['surface', 'feature', 'contract']);
      const surface = requireString(ctx, file, prop(item, 'surface'), `${where}.surface`);
      const feature = requireString(ctx, file, prop(item, 'feature'), `${where}.feature`);
      const contract = requireString(ctx, file, prop(item, 'contract'), `${where}.contract`);
      if (surface !== null && !SURFACE_SET.has(surface)) {
        ctx.diag(file, prop(item, 'surface').value.line, prop(item, 'surface').value.col, 'E-SURFACE', `${where}.surface '${surface}' is outside the frozen surface enum`);
      }
      if (feature !== null && !FEATURE_PATTERN.test(feature)) {
        ctx.diag(file, prop(item, 'feature').value.line, prop(item, 'feature').value.col, 'E-FEATURE', `${where}.feature '${feature}' has an invalid shape`);
      }
      if (contract !== null) {
        if (escapesCaseDir(contract) || !isSafeRelativePath(contract)) {
          ctx.diag(file, prop(item, 'contract').value.line, prop(item, 'contract').value.col, 'E-PATH-ESCAPE', `${where}.contract '${contract}' must be a safe path relative to suite/`);
        } else {
          const expected = surface !== null && feature !== null ? `drivers/${surface}/${feature}.md` : null;
          if (expected !== null && contract !== expected) {
            ctx.diag(file, prop(item, 'contract').value.line, prop(item, 'contract').value.col, 'E-DRIVER-PATH', `${where}.contract '${contract}' must be '${expected}'`);
            continue;
          }
          if (!(await pathExists(suiteDir, contract))) {
            ctx.diag(file, prop(item, 'contract').value.line, prop(item, 'contract').value.col, 'E-FILE-MISSING', `${where}.contract '${contract}' does not exist under suite/`);
          }
        }
      }
    }
  } else if (driversEntry) {
    ctx.diag(file, driversEntry.value.line, driversEntry.value.col, 'E-TYPE', "'drivers' must be an array");
  }

  // case registry.
  const registry = [];
  const casesEntry = prop(suiteNode, 'cases');
  if (casesEntry && casesEntry.value.kind === 'array') {
    const seenIds = new Set();
    casesEntry.value.items.forEach((item, itemIndex) => {
      const where = `cases[${itemIndex}]`;
      if (!requireObject(ctx, file, item, where)) return;
      requireProps(ctx, file, item, where, ['id', 'path']);
      const idEntry = prop(item, 'id');
      const id = requireString(ctx, file, idEntry, `${where}.id`);
      if (id !== null) {
        if (seenIds.has(id)) {
          ctx.diag(file, idEntry.value.line, idEntry.value.col, 'E-ID-DUP', `duplicate case id '${id}' in the registry`);
        }
        seenIds.add(id);
        validateIdShape(ctx, file, idEntry, id);
      }
      const pathEntry = prop(item, 'path');
      const casePath = requireString(ctx, file, pathEntry, `${where}.path`);
      if (casePath !== null) {
        if (escapesCaseDir(casePath) || !isSafeRelativePath(casePath)) {
          ctx.diag(file, pathEntry.value.line, pathEntry.value.col, 'E-PATH-ESCAPE', `${where}.path '${casePath}' must be a safe path relative to suite/`);
        } else if (id !== null) {
          const expectedDir = caseDirOf(id);
          if (expectedDir !== null && casePath !== expectedDir) {
            ctx.diag(file, pathEntry.value.line, pathEntry.value.col, 'E-ID-PATH-MISMATCH', `${where}.path '${casePath}' does not match the directory derived from id '${id}' (expected '${expectedDir}')`);
          }
        }
      }
      if (id !== null && casePath !== null) registry.push({ id, casePath, pathEntry });
    });
  } else if (casesEntry) {
    ctx.diag(file, casesEntry.value.line, casesEntry.value.col, 'E-TYPE', "'cases' must be an array");
  }

  // declared suiteDigest must match the frozen algorithm.
  const digestEntry = prop(suiteNode, 'suiteDigest');
  if (digestEntry) {
    const declared = requireString(ctx, file, digestEntry, "suite.json 'suiteDigest'");
    if (declared !== null) {
      if (!HEX64_PATTERN.test(declared)) {
        ctx.diag(file, digestEntry.value.line, digestEntry.value.col, 'E-DIGEST-FORMAT', `'suiteDigest' must be 64 lowercase hex characters`);
      } else if (digestValue !== null && declared !== digestValue) {
        ctx.diag(file, digestEntry.value.line, digestEntry.value.col, 'E-DIGEST-MISMATCH', `declared suiteDigest '${declared}' does not match the computed corpus digest '${digestValue}'`);
      }
    }
  }

  return { registry, suiteVersion };
}

// ---------------------------------------------------------------------------
// case.json validation
// ---------------------------------------------------------------------------

function validateAssertion(ctx, file, item, index, where) {
  if (!requireObject(ctx, file, item, where)) return;
  const typeEntry = prop(item, 'type');
  const type = typeEntry ? stringOf(typeEntry) : null;
  const anchor = typeEntry ? { line: typeEntry.keyLine, col: typeEntry.keyCol } : { line: item.line, col: item.col };
  if (type === null || !ASSERTION_TYPE_SET.has(type)) {
    ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-TYPE', `${where} has type outside the frozen assertion vocabulary (${ASSERTION_TYPES.join(', ')}), found '${String(type)}'`);
    return;
  }
  const needsPointer = ['json-pointer-equals', 'exists', 'absent', 'array-length', 'unordered-set-equals', 'numeric-close'].includes(type);
  const needsValue = ['http-status', 'json-pointer-equals', 'error-code', 'array-length', 'unordered-set-equals', 'numeric-close'].includes(type);
  if (needsPointer) {
    const pointerEntry = prop(item, 'pointer');
    const pointer = pointerEntry ? stringOf(pointerEntry) : null;
    if (pointer === null) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (${type}) requires a string 'pointer'`);
    } else if (!JSON_POINTER_PATTERN.test(pointer)) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (${type}) pointer '${pointer}' is not a valid RFC 6901 JSON Pointer`);
    }
  }
  if (needsValue && !prop(item, 'value')) {
    ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (${type}) requires a 'value'`);
  }
  if (type === 'http-status') {
    const valueEntry = prop(item, 'value');
    if (valueEntry && (valueEntry.value.kind !== 'number' || !Number.isInteger(valueEntry.value.value) || valueEntry.value.value < 100 || valueEntry.value.value > 599)) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (http-status) value must be an integer in [100, 599]`);
    }
  }
  if (type === 'error-code') {
    const valueEntry = prop(item, 'value');
    if (valueEntry && (valueEntry.value.kind !== 'string' || valueEntry.value.value === '')) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (error-code) value must be a non-empty string`);
    }
  }
  if (type === 'array-length') {
    const valueEntry = prop(item, 'value');
    if (valueEntry && (valueEntry.value.kind !== 'number' || !Number.isInteger(valueEntry.value.value) || valueEntry.value.value < 0)) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (array-length) value must be a non-negative integer`);
    }
  }
  if (type === 'unordered-set-equals') {
    const valueEntry = prop(item, 'value');
    if (valueEntry && valueEntry.value.kind !== 'array') {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (unordered-set-equals) value must be an array`);
    }
  }
  if (type === 'numeric-close') {
    const valueEntry = prop(item, 'value');
    if (valueEntry && valueEntry.value.kind !== 'number') {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (numeric-close) value must be a number`);
    }
    const absoluteEntry = prop(item, 'absolute');
    const ulpEntry = prop(item, 'ulp');
    const relativeEntry = prop(item, 'relative');
    const hasTolerance = [absoluteEntry, ulpEntry, relativeEntry].some((entry) => entry !== undefined);
    if (!hasTolerance) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (numeric-close) requires at least one of 'absolute', 'ulp', 'relative'`);
    }
    for (const [entry, name, kind] of [
      [absoluteEntry, 'absolute', 'number'],
      [relativeEntry, 'relative', 'number'],
    ]) {
      if (entry && (entry.value.kind !== 'number' || !(entry.value.value > 0))) {
        ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (numeric-close) '${name}' must be a number > 0`);
      }
    }
    if (ulpEntry && (ulpEntry.value.kind !== 'number' || !Number.isInteger(ulpEntry.value.value) || ulpEntry.value.value < 1)) {
      ctx.diag(file, anchor.line, anchor.col, 'E-ASSERT-PARAM', `${where} (numeric-close) 'ulp' must be a positive integer`);
    }
  }
  // No extra keys beyond the frozen shapes.
  const allowed = new Set(['type', 'pointer', 'value', 'absolute', 'ulp', 'relative']);
  for (const entry of item.props) {
    if (!allowed.has(entry.key)) {
      ctx.diag(file, entry.keyLine, entry.keyCol, 'E-ASSERT-PARAM', `${where} (${type}) has unknown parameter '${entry.key}'`);
    }
  }
}

async function validateCase(ctx, suiteDir, relPath, text, expectedRelDir, suiteInfo) {
  const file = relPath;
  const node = parseStrict(ctx, file, text);
  if (!node) return;
  if (!requireObject(ctx, file, node, 'case.json root')) return;
  requireProps(ctx, file, node, 'case.json root', ['schema', 'id', 'title', 'surface', 'feature', 'scenario', 'steps']);

  const schemaEntry = prop(node, 'schema');
  if (schemaEntry && stringOf(schemaEntry) !== 'nop-compat-case/1') {
    ctx.diag(file, schemaEntry.value.line, schemaEntry.value.col, 'E-SCHEMA', `case.json 'schema' must be "nop-compat-case/1", found '${stringOf(schemaEntry)}'`);
  }

  const idEntry = prop(node, 'id');
  const id = idEntry ? requireString(ctx, file, idEntry, "case.json 'id'") : null;
  const surfaceEntry = prop(node, 'surface');
  const surface = surfaceEntry ? requireString(ctx, file, surfaceEntry, "case.json 'surface'") : null;
  const featureEntry = prop(node, 'feature');
  const feature = featureEntry ? requireString(ctx, file, featureEntry, "case.json 'feature'") : null;
  const scenarioEntry = prop(node, 'scenario');
  const scenario = scenarioEntry ? requireString(ctx, file, scenarioEntry, "case.json 'scenario'") : null;

  if (id !== null) validateIdShape(ctx, file, idEntry, id);
  if (surface !== null && !SURFACE_SET.has(surface)) {
    ctx.diag(file, surfaceEntry.value.line, surfaceEntry.value.col, 'E-SURFACE', `'surface' '${surface}' is outside the frozen surface enum`);
  }
  if (feature !== null && !FEATURE_PATTERN.test(feature)) {
    ctx.diag(file, featureEntry.value.line, featureEntry.value.col, 'E-FEATURE', `'feature' '${feature}' has an invalid shape`);
  }
  if (scenario !== null && !SCENARIO_PATTERN.test(scenario)) {
    ctx.diag(file, scenarioEntry.value.line, scenarioEntry.value.col, 'E-SCENARIO', `'scenario' '${scenario}' must be lowercase kebab-case`);
  }
  if (id !== null && surface !== null && feature !== null && scenario !== null) {
    const parts = /^([^:]+):([^#]+)#(.+)$/u.exec(id);
    if (parts && (parts[1] !== surface || parts[2] !== feature || parts[3] !== scenario)) {
      const anchor = idEntry ? { line: idEntry.keyLine, col: idEntry.keyCol } : { line: node.line, col: node.col };
      ctx.diag(file, anchor.line, anchor.col, 'E-ID-DIR-MISMATCH', `case id '${id}' does not agree with surface/feature/scenario '${surface}:${feature}#${scenario}'`);
    }
  }
  if (expectedRelDir !== null) {
    const derived = id !== null ? caseDirOf(id) : null;
    const dirMatches = derived !== null ? derived === expectedRelDir : false;
    if (!dirMatches) {
      const anchor = idEntry ? { line: idEntry.keyLine, col: idEntry.keyCol } : { line: node.line, col: node.col };
      ctx.diag(file, anchor.line, anchor.col, 'E-ID-DIR-MISMATCH', `case id '${String(id)}' does not match its directory '${expectedRelDir}'`);
    }
  }

  const titleEntry = prop(node, 'title');
  if (titleEntry && (titleEntry.value.kind !== 'string' || titleEntry.value.value === '')) {
    ctx.diag(file, titleEntry.value.line, titleEntry.value.col, 'E-TYPE', "'title' must be a non-empty string");
  }

  const caseDir = path.posix.dirname(relPath);
  const stepsEntry = prop(node, 'steps');
  const stepIds = [];
  if (stepsEntry && stepsEntry.value.kind === 'array') {
    if (stepsEntry.value.items.length === 0) {
      ctx.diag(file, stepsEntry.value.line, stepsEntry.value.col, 'E-STEPS', "'steps' must contain at least one step");
    }
    const seenStepIds = new Set();
    for (let index = 0; index < stepsEntry.value.items.length; index += 1) {
      const item = stepsEntry.value.items[index];
      const where = `steps[${index}]`;
      if (!requireObject(ctx, file, item, where)) continue;
      requireProps(ctx, file, item, where, ['id', 'action', 'input', 'expected']);

      const stepIdEntry = prop(item, 'id');
      const stepId = stepIdEntry ? requireString(ctx, file, stepIdEntry, `${where}.id`) : null;
      if (stepId !== null) {
        if (!STEP_ID_PATTERN.test(stepId)) {
          ctx.diag(file, stepIdEntry.value.line, stepIdEntry.value.col, 'E-STEP-ID', `${where}.id '${stepId}' must be lowercase kebab-case`);
        }
        if (seenStepIds.has(stepId)) {
          ctx.diag(file, stepIdEntry.value.line, stepIdEntry.value.col, 'E-STEP-ID-DUP', `duplicate step id '${stepId}'`);
        }
        seenStepIds.add(stepId);
        stepIds.push(stepId);
      }

      const actionEntry = prop(item, 'action');
      const action = actionEntry ? requireString(ctx, file, actionEntry, `${where}.action`) : null;
      if (action !== null && !ACTION_PATTERN.test(action)) {
        ctx.diag(file, actionEntry.value.line, actionEntry.value.col, 'E-ACTION', `${where}.action '${action}' must be a dotted external action name (e.g. 'dsl.load')`);
      }

      const inputEntry = prop(item, 'input');
      if (inputEntry && requireObject(ctx, file, inputEntry.value, `${where}.input`)) {
        const rootEntry = prop(inputEntry.value, 'root');
        let inputRoot = null;
        if (rootEntry) {
          const root = requireString(ctx, file, rootEntry, `${where}.input.root`);
          if (root !== null) {
            inputRoot = root;
            if (escapesCaseDir(root) || !isSafeRelativePath(root)) {
              ctx.diag(file, rootEntry.value.line, rootEntry.value.col, 'E-PATH-ESCAPE', `${where}.input.root '${root}' escapes the case directory or is not a safe relative path`);
            } else if (!(await pathExists(suiteDir, path.posix.join(caseDir, root)))) {
              ctx.diag(file, rootEntry.value.line, rootEntry.value.col, 'E-FILE-MISSING', `${where}.input.root '${root}' does not exist under ${caseDir}`);
            }
          }
        }
        const entryEntry = prop(inputEntry.value, 'entry');
        if (entryEntry) {
          const entryPath = requireString(ctx, file, entryEntry, `${where}.input.entry`);
          if (entryPath !== null) {
            const resolvedEntry = inputRoot !== null ? `${inputRoot}/${entryPath}` : entryPath;
            if (escapesCaseDir(entryPath) || !isSafeRelativePath(entryPath) || escapesCaseDir(resolvedEntry)) {
              ctx.diag(file, entryEntry.value.line, entryEntry.value.col, 'E-PATH-ESCAPE', `${where}.input.entry '${entryPath}' escapes the case directory or is not a safe relative path`);
            } else if (!(await pathExists(suiteDir, path.posix.join(caseDir, resolvedEntry)))) {
              ctx.diag(file, entryEntry.value.line, entryEntry.value.col, 'E-FILE-MISSING', `${where}.input.entry '${entryPath}' does not exist under ${caseDir}${inputRoot !== null ? `/${inputRoot}` : ''}`);
            }
          }
        }
        const paramsEntry = prop(inputEntry.value, 'params');
        if (paramsEntry && paramsEntry.value.kind !== 'object') {
          ctx.diag(file, paramsEntry.value.line, paramsEntry.value.col, 'E-TYPE', `${where}.input.params must be an object`);
        }
        const allowedInput = new Set(['root', 'entry', 'params']);
        for (const extra of inputEntry.value.props) {
          if (!allowedInput.has(extra.key)) {
            ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `${where}.input has unknown key '${extra.key}'`);
          }
        }
      }

      const expectedFileEntry = prop(item, 'expected');
      if (expectedFileEntry && requireObject(ctx, file, expectedFileEntry.value, `${where}.expected`)) {
        requireProps(ctx, file, expectedFileEntry.value, `${where}.expected`, ['file', 'comparator']);
        const fileEntry = prop(expectedFileEntry.value, 'file');
        const expectedFile = fileEntry ? requireString(ctx, file, fileEntry, `${where}.expected.file`) : null;
        if (expectedFile !== null) {
          if (escapesCaseDir(expectedFile) || !isSafeRelativePath(expectedFile)) {
            ctx.diag(file, fileEntry.value.line, fileEntry.value.col, 'E-PATH-ESCAPE', `${where}.expected.file '${expectedFile}' escapes the case directory or is not a safe relative path`);
          } else if (!(await pathExists(suiteDir, path.posix.join(caseDir, expectedFile)))) {
            ctx.diag(file, fileEntry.value.line, fileEntry.value.col, 'E-FILE-MISSING', `${where}.expected.file '${expectedFile}' does not exist under ${caseDir}`);
          }
        }
        const comparatorEntry = prop(expectedFileEntry.value, 'comparator');
        const comparator = comparatorEntry ? requireString(ctx, file, comparatorEntry, `${where}.expected.comparator`) : null;
        if (comparator !== null) {
          if (!COMPARATOR_SET.has(comparator)) {
            ctx.diag(file, comparatorEntry.value.line, comparatorEntry.value.col, 'E-COMPARATOR', `${where}.expected.comparator '${comparator}' is outside the frozen comparator set`);
          } else if (suiteInfo && suiteInfo.declaredComparators && !suiteInfo.declaredComparators.has(comparator)) {
            ctx.diag(file, comparatorEntry.value.line, comparatorEntry.value.col, 'E-COMPARATOR', `${where}.expected.comparator '${comparator}' is not declared in suite.json 'comparators'`);
          }
        }
        const allowedExpected = new Set(['file', 'comparator']);
        for (const extra of expectedFileEntry.value.props) {
          if (!allowedExpected.has(extra.key)) {
            ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `${where}.expected has unknown key '${extra.key}'`);
          }
        }
      }

      const assertionsEntry = prop(item, 'assertions');
      if (assertionsEntry) {
        if (assertionsEntry.value.kind === 'array') {
          assertionsEntry.value.items.forEach((assertionItem, assertionIndex) => {
            validateAssertion(ctx, file, assertionItem, assertionIndex, `${where}.assertions[${assertionIndex}]`);
          });
        } else {
          ctx.diag(file, assertionsEntry.value.line, assertionsEntry.value.col, 'E-TYPE', `${where}.assertions must be an array`);
        }
      }

      const codeChecksEntry = prop(item, 'codeChecks');
      if (codeChecksEntry) {
        if (codeChecksEntry.value.kind === 'array') {
          for (const checkItem of codeChecksEntry.value.items) {
            if (checkItem.kind !== 'string') {
              ctx.diag(file, checkItem.line, checkItem.col, 'E-TYPE', `${where}.codeChecks entries must be strings`);
              continue;
            }
            if (!CHECK_ID_PATTERN.test(checkItem.value)) {
              ctx.diag(file, checkItem.line, checkItem.col, 'E-CHECK-ID', `${where}.codeChecks id '${checkItem.value}' has an invalid shape`);
              continue;
            }
            const checkDoc = path.posix.join(caseDir, 'checks', `${checkItem.value}.md`);
            if (!(await pathExists(suiteDir, checkDoc))) {
              ctx.diag(file, checkItem.line, checkItem.col, 'E-CHECK-DOC-MISSING', `${where}.codeChecks '${checkItem.value}' has no checks/${checkItem.value}.md document in the case directory`);
            }
          }
        } else {
          ctx.diag(file, codeChecksEntry.value.line, codeChecksEntry.value.col, 'E-TYPE', `${where}.codeChecks must be an array`);
        }
      }

      const bindingsEntry = prop(item, 'bindings');
      if (bindingsEntry) {
        if (bindingsEntry.value.kind === 'object') {
          for (const binding of bindingsEntry.value.props) {
            if (!requireObject(ctx, file, binding.value, `${where}.bindings.${binding.key}`)) continue;
            requireProps(ctx, file, binding.value, `${where}.bindings.${binding.key}`, ['step', 'pointer']);
            const bindingStepEntry = prop(binding.value, 'step');
            const bindingStep = bindingStepEntry ? requireString(ctx, file, bindingStepEntry, `${where}.bindings.${binding.key}.step`) : null;
            if (bindingStep !== null) {
              const sourceIndex = stepIds.indexOf(bindingStep);
              if (sourceIndex === -1 || sourceIndex >= stepIds.length - 1) {
                ctx.diag(file, bindingStepEntry.value.line, bindingStepEntry.value.col, 'E-BINDING-STEP', `${where}.bindings.${binding.key} references step '${bindingStep}' which is not a strictly earlier step of this case`);
              }
            }
            const pointerEntry = prop(binding.value, 'pointer');
            const pointer = pointerEntry ? requireString(ctx, file, pointerEntry, `${where}.bindings.${binding.key}.pointer`) : null;
            if (pointer !== null && !JSON_POINTER_PATTERN.test(pointer)) {
              ctx.diag(file, pointerEntry.value.line, pointerEntry.value.col, 'E-POINTER', `${where}.bindings.${binding.key}.pointer '${pointer}' is not a valid RFC 6901 JSON Pointer`);
            }
          }
        } else {
          ctx.diag(file, bindingsEntry.value.line, bindingsEntry.value.col, 'E-TYPE', `${where}.bindings must be an object`);
        }
      }

      const allowedStep = new Set(['id', 'action', 'input', 'expected', 'assertions', 'codeChecks', 'bindings']);
      for (const extra of item.props) {
        if (!allowedStep.has(extra.key)) {
          ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `${where} has unknown key '${extra.key}'`);
        }
      }
    }
  } else if (stepsEntry) {
    ctx.diag(file, stepsEntry.value.line, stepsEntry.value.col, 'E-TYPE', "'steps' must be an array");
  }

  const allowedRoot = new Set(['schema', 'id', 'title', 'surface', 'feature', 'scenario', 'steps', 'profile']);
  const profileEntry = prop(node, 'profile');
  if (profileEntry) {
    if (requireObject(ctx, file, profileEntry.value, "'profile'")) {
      const allowedProfile = new Set(['login', 'excludePointers', 'config']);
      for (const extra of profileEntry.value.props) {
        if (!allowedProfile.has(extra.key)) {
          ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `case.json 'profile' has unknown key '${extra.key}'`);
        }
      }
      const loginEntry = prop(profileEntry.value, 'login');
      if (loginEntry) {
        if (requireObject(ctx, file, loginEntry.value, "'profile.login'")) {
          const allowedLogin = new Set(['userField', 'passwordField', 'endpoint', 'tokenPointer']);
          for (const extra of loginEntry.value.props) {
            if (!allowedLogin.has(extra.key)) {
              ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `'profile.login' has unknown key '${extra.key}'`);
            } else if (extra.value.kind !== 'string' || extra.value.value === '') {
              ctx.diag(file, extra.value.line, extra.value.col, 'E-TYPE', `'profile.login.${extra.key}' must be a non-empty string`);
            }
          }
        }
      }
      const excludeEntry = prop(profileEntry.value, 'excludePointers');
      if (excludeEntry) {
        if (excludeEntry.value.kind !== 'array') {
          ctx.diag(file, excludeEntry.value.line, excludeEntry.value.col, 'E-TYPE', "'profile.excludePointers' must be an array of RFC 6901 JSON Pointer strings");
        } else if (excludeEntry.value.items.length === 0) {
          ctx.diag(file, excludeEntry.value.line, excludeEntry.value.col, 'E-STRUCT', "'profile.excludePointers' must not be empty (omit the field instead)");
        } else {
          excludeEntry.value.items.forEach((item, index) => {
            if (item.kind !== 'string' || !JSON_POINTER_PATTERN.test(item.value)) {
              ctx.diag(
                file,
                item.line,
                item.col,
                'E-POINTER',
                `'profile.excludePointers[${index}]' '${String(item.value)}' is not a valid RFC 6901 JSON Pointer string`,
              );
            }
          });
        }
      }
      const configEntry = prop(profileEntry.value, 'config');
      if (configEntry) {
        if (requireObject(ctx, file, configEntry.value, "'profile.config'")) {
          const allowedConfig = new Set(['group', 'sysProps', 'env', 'bootOutcome']);
          if (prop(configEntry.value, 'group') === null) {
            ctx.diag(
              file,
              configEntry.value.line,
              configEntry.value.col,
              'E-STRUCT',
              "'profile.config' is missing required key 'group'",
            );
          }
          for (const extra of configEntry.value.props) {
            if (!allowedConfig.has(extra.key)) {
              ctx.diag(
                file,
                extra.keyLine,
                extra.keyCol,
                'E-STRUCT',
                `'profile.config' has unknown key '${extra.key}'`,
              );
            }
          }
          const groupEntry = prop(configEntry.value, 'group');
          if (groupEntry && (groupEntry.value.kind !== 'string' || !/^[a-z0-9]+(-[a-z0-9]+)*$/.test(groupEntry.value.value))) {
            ctx.diag(
              file,
              groupEntry.value.line,
              groupEntry.value.col,
              'E-STRUCT',
              `'profile.config.group' must be a lowercase kebab-case string`,
            );
          }
          for (const mapKey of ['sysProps', 'env']) {
            const mapEntry = prop(configEntry.value, mapKey);
            if (mapEntry) {
              if (mapEntry.value.kind !== 'object') {
                ctx.diag(file, mapEntry.value.line, mapEntry.value.col, 'E-TYPE', `'profile.config.${mapKey}' must be an object of string values`);
              } else {
                if (mapEntry.value.props.length === 0) {
                  ctx.diag(file, mapEntry.value.line, mapEntry.value.col, 'E-STRUCT', `'profile.config.${mapKey}' must not be empty (omit the field instead)`);
                }
                for (const item of mapEntry.value.props) {
                  if (item.value.kind !== 'string') {
                    ctx.diag(file, item.value.line, item.value.col, 'E-TYPE', `'profile.config.${mapKey}.${item.key}' must be a string`);
                  }
                }
              }
            }
          }
          const outcomeEntry = prop(configEntry.value, 'bootOutcome');
          if (outcomeEntry && (outcomeEntry.value.kind !== 'string' || !['ready', 'boot-fail'].includes(outcomeEntry.value.value))) {
            ctx.diag(file, outcomeEntry.value.line, outcomeEntry.value.col, 'E-STRUCT', `'profile.config.bootOutcome' must be 'ready' or 'boot-fail'`);
          }
        }
      }
    }
  }
  for (const extra of node.props) {
    if (!allowedRoot.has(extra.key)) {
      ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `case.json root has unknown key '${extra.key}'`);
    }
  }
}

// ---------------------------------------------------------------------------
// cases/ <-> registry bidirectional consistency + registry file existence
// ---------------------------------------------------------------------------

async function scanCaseDirs(suiteDir) {
  const found = [];
  const casesRoot = path.join(suiteDir, 'cases');
  let entries;
  try {
    entries = await readdir(casesRoot, { withFileTypes: true });
  } catch {
    return found;
  }
  for (const surface of entries) {
    if (!surface.isDirectory()) continue;
    let features;
    try {
      features = await readdir(path.join(casesRoot, surface.name), { withFileTypes: true });
    } catch {
      continue;
    }
    for (const feature of features) {
      if (!feature.isDirectory()) continue;
      let scenarios;
      try {
        scenarios = await readdir(path.join(casesRoot, surface.name, feature.name), { withFileTypes: true });
      } catch {
        continue;
      }
      for (const scenario of scenarios) {
        if (!scenario.isDirectory()) continue;
        const relDir = `cases/${surface.name}/${feature.name}/${scenario.name}`;
        const caseFilePath = path.join(casesRoot, surface.name, feature.name, scenario.name, 'case.json');
        let hasCaseJson = false;
        try {
          await readFile(caseFilePath);
          hasCaseJson = true;
        } catch {
          hasCaseJson = false;
        }
        if (hasCaseJson) found.push(relDir);
      }
    }
  }
  return found;
}

// ---------------------------------------------------------------------------
// report validation (nop-compat-report/1)
// ---------------------------------------------------------------------------

function aggregationPriority(status) {
  switch (status) {
    case 'fail':
      return 3;
    case 'error':
      return 2;
    case 'not-run':
      return 1;
    default:
      return 0;
  }
}

function aggregateStatus(statuses) {
  if (statuses.length === 0) return 'pass';
  return statuses.reduce((best, status) => (aggregationPriority(status) > aggregationPriority(best) ? status : best), 'pass');
}

function validateStatusReason(ctx, file, container, where) {
  const statusEntry = prop(container, 'status');
  const status = statusEntry ? stringOf(statusEntry) : null;
  if (status === null) {
    const anchor = statusEntry ? { line: statusEntry.value.line, col: statusEntry.value.col } : { line: container.line, col: container.col };
    ctx.diag(file, anchor.line, anchor.col, 'E-REPORT-STATUS', `${where} requires a string 'status'`);
  } else if (!STATUSES.includes(status)) {
    ctx.diag(file, statusEntry.value.line, statusEntry.value.col, 'E-REPORT-STATUS', `${where} status '${status}' is outside the frozen vocabulary pass|fail|not-run|error`);
  }

  const reasonEntry = prop(container, 'reason');
  const reason = reasonEntry ? stringOf(reasonEntry) : null;
  if (status === 'not-run') {
    if (reason === null) {
      const anchor = reasonEntry ? { line: reasonEntry.value.line, col: reasonEntry.value.col } : { line: container.line, col: container.col };
      ctx.diag(file, anchor.line, anchor.col, 'E-REPORT-REASON', `${where} status 'not-run' requires 'reason' in ${REASONS.join(' | ')}`);
    } else if (!REASONS.includes(reason)) {
      ctx.diag(file, reasonEntry.value.line, reasonEntry.value.col, 'E-REPORT-REASON', `${where} reason '${reason}' is outside the frozen enum ${REASONS.join(' | ')}`);
    }
  } else if (reasonEntry) {
    ctx.diag(file, reasonEntry.value.line, reasonEntry.value.col, 'E-REPORT-REASON', `${where} 'reason' is only allowed when status is 'not-run'`);
  }

  const detailEntry = prop(container, 'detail');
  if (detailEntry && detailEntry.value.kind !== 'string') {
    ctx.diag(file, detailEntry.value.line, detailEntry.value.col, 'E-TYPE', `${where}.detail must be a string`);
  }
  return status;
}

function validateReport(ctx, file, reportNode, suiteDir, digestValue, suiteVersion) {
  if (!requireObject(ctx, file, reportNode, 'report root')) return;
  requireProps(ctx, file, reportNode, 'report root', ['schema', 'suiteVersion', 'suiteDigest', 'results', 'summary']);

  const schemaEntry = prop(reportNode, 'schema');
  if (schemaEntry && stringOf(schemaEntry) !== 'nop-compat-report/1') {
    ctx.diag(file, schemaEntry.value.line, schemaEntry.value.col, 'E-SCHEMA', `report 'schema' must be "nop-compat-report/1", found '${stringOf(schemaEntry)}'`);
  }

  const versionEntry = prop(reportNode, 'suiteVersion');
  const reportVersion = requireString(ctx, file, versionEntry, "report 'suiteVersion'");
  if (reportVersion !== null) {
    if (!SEMVER_PATTERN.test(reportVersion)) {
      ctx.diag(file, versionEntry.value.line, versionEntry.value.col, 'E-SEMVER', `'suiteVersion' must be SemVer (X.Y.Z), found '${reportVersion}'`);
    } else if (suiteVersion !== null && reportVersion !== suiteVersion) {
      ctx.diag(file, versionEntry.value.line, versionEntry.value.col, 'E-REPORT-SUITE-VERSION', `report suiteVersion '${reportVersion}' does not match suite.json suiteVersion '${suiteVersion}'`);
    }
  }

  const digestEntry = prop(reportNode, 'suiteDigest');
  const reportDigest = requireString(ctx, file, digestEntry, "report 'suiteDigest'");
  if (reportDigest !== null) {
    if (!HEX64_PATTERN.test(reportDigest)) {
      ctx.diag(file, digestEntry.value.line, digestEntry.value.col, 'E-DIGEST-FORMAT', `'suiteDigest' must be 64 lowercase hex characters`);
    } else if (digestValue !== null && reportDigest !== digestValue) {
      ctx.diag(file, digestEntry.value.line, digestEntry.value.col, 'E-REPORT-DIGEST', `report suiteDigest '${reportDigest}' does not match the computed corpus digest '${digestValue}'`);
    }
  }

  const counts = { pass: 0, fail: 0, 'not-run': 0, error: 0 };
  const statuses = [];
  const resultsEntry = prop(reportNode, 'results');
  if (resultsEntry && resultsEntry.value.kind === 'array') {
    resultsEntry.value.items.forEach((item, index) => {
      const where = `results[${index}]`;
      if (!requireObject(ctx, file, item, where)) return;
      requireProps(ctx, file, item, where, ['id', 'status']);
      const idEntry = prop(item, 'id');
      const id = requireString(ctx, file, idEntry, `${where}.id`);
      if (id !== null && !CASE_ID_PATTERN.test(id)) {
        ctx.diag(file, idEntry.value.line, idEntry.value.col, 'E-ID-FORMAT', `${where}.id '${id}' must match <surface>:<feature>#<scenario>`);
      }
      const status = validateStatusReason(ctx, file, item, where);
      if (status !== null) {
        statuses.push(status);
        counts[status] += 1;
      }
      const stepsEntry = prop(item, 'steps');
      if (stepsEntry) {
        if (stepsEntry.value.kind === 'array') {
          const stepStatuses = [];
          stepsEntry.value.items.forEach((stepItem, stepIndex) => {
            const stepWhere = `${where}.steps[${stepIndex}]`;
            if (!requireObject(ctx, file, stepItem, stepWhere)) return;
            requireProps(ctx, file, stepItem, stepWhere, ['id', 'status']);
            const stepStatus = validateStatusReason(ctx, file, stepItem, stepWhere);
            if (stepStatus !== null) stepStatuses.push(stepStatus);
            const allowedStepResult = new Set(['id', 'status', 'reason', 'detail']);
            for (const extra of stepItem.props) {
              if (!allowedStepResult.has(extra.key)) {
                ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `${stepWhere} has unknown key '${extra.key}'`);
              }
            }
          });
          if (status !== null && stepStatuses.length > 0 && aggregateStatus(stepStatuses) !== status) {
            const itemStatusEntry = prop(item, 'status');
            const anchorLine = itemStatusEntry ? itemStatusEntry.value.line : item.line;
            const anchorCol = itemStatusEntry ? itemStatusEntry.value.col : item.col;
            ctx.diag(file, anchorLine, anchorCol, 'E-REPORT-AGGREGATION', `${where} status '${status}' does not match the aggregated step status '${aggregateStatus(stepStatuses)}' (priority fail > error > not-run > pass)`);
          }
        } else {
          ctx.diag(file, stepsEntry.value.line, stepsEntry.value.col, 'E-TYPE', `${where}.steps must be an array`);
        }
      }
      const allowedResult = new Set(['id', 'status', 'reason', 'detail', 'steps']);
      for (const extra of item.props) {
        if (!allowedResult.has(extra.key)) {
          ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `${where} has unknown key '${extra.key}'`);
        }
      }
    });
  } else if (resultsEntry) {
    ctx.diag(file, resultsEntry.value.line, resultsEntry.value.col, 'E-TYPE', "'results' must be an array");
  }

  const summaryEntry = prop(reportNode, 'summary');
  if (summaryEntry && requireObject(ctx, file, summaryEntry.value, 'summary')) {
    const summary = summaryEntry.value;
    requireProps(ctx, file, summary, 'summary', ['pass', 'fail', 'not-run', 'error', 'status']);
    for (const key of ['pass', 'fail', 'not-run', 'error']) {
      const entry = prop(summary, key);
      if (entry && (entry.value.kind !== 'number' || !Number.isInteger(entry.value.value) || entry.value.value < 0)) {
        ctx.diag(file, entry.value.line, entry.value.col, 'E-REPORT-SUMMARY', `summary '${key}' must be a non-negative integer`);
      }
    }
    for (const key of ['pass', 'fail', 'not-run', 'error']) {
      const entry = prop(summary, key);
      if (entry && entry.value.kind === 'number' && Number.isInteger(entry.value.value) && entry.value.value !== counts[key]) {
        ctx.diag(file, entry.value.line, entry.value.col, 'E-REPORT-SUMMARY', `summary '${key}' = ${entry.value.value} does not match the result count ${counts[key]}`);
      }
    }
    const summaryStatusEntry = prop(summary, 'status');
    const summaryStatus = summaryStatusEntry ? stringOf(summaryStatusEntry) : null;
    if (summaryStatus !== null) {
      if (!STATUSES.includes(summaryStatus)) {
        ctx.diag(file, summaryStatusEntry.value.line, summaryStatusEntry.value.col, 'E-REPORT-STATUS', `summary status '${summaryStatus}' is outside the frozen vocabulary pass|fail|not-run|error`);
      } else {
        const aggregated = aggregateStatus(statuses);
        if (summaryStatus !== aggregated) {
          ctx.diag(file, summaryStatusEntry.value.line, summaryStatusEntry.value.col, 'E-REPORT-AGGREGATION', `summary status '${summaryStatus}' does not match the aggregated status '${aggregated}' (priority fail > error > not-run > pass)`);
        }
      }
    }
    const allowedSummary = new Set(['pass', 'fail', 'not-run', 'error', 'status']);
    for (const extra of summary.props) {
      if (!allowedSummary.has(extra.key)) {
        ctx.diag(file, extra.keyLine, extra.keyCol, 'E-STRUCT', `summary has unknown key '${extra.key}'`);
      }
    }
  }
}

// ---------------------------------------------------------------------------
// main
// ---------------------------------------------------------------------------

function parseArgs(argv) {
  const options = { suiteDir: null, digest: false, report: null };
  const positional = [];
  for (let index = 0; index < argv.length; index += 1) {
    const arg = argv[index];
    if (arg === '--digest') {
      options.digest = true;
    } else if (arg === '--report') {
      const value = argv[index + 1];
      if (!value || value.startsWith('--')) {
        throw new Error('--report requires a file path argument');
      }
      options.report = value;
      index += 1;
    } else if (arg.startsWith('--')) {
      throw new Error(`unknown option '${arg}'`);
    } else {
      positional.push(arg);
    }
  }
  if (positional.length !== 1) {
    throw new Error('exactly one suiteDir positional argument is required');
  }
  options.suiteDir = positional[0];
  return options;
}

async function main() {
  let options;
  try {
    options = parseArgs(process.argv.slice(2));
  } catch (error) {
    console.error(`[validate-suite] Usage: node validate-suite.mjs <suiteDir> [--digest] [--report <reportFile>]`);
    console.error(`[validate-suite] Error: ${error.message}`);
    process.exit(2);
  }
  const suiteDir = path.resolve(options.suiteDir);
  const ctx = new Ctx();
  let digestValue = null;
  let suiteVersion = null;

  let suiteFiles;
  try {
    suiteFiles = await collectFiles(suiteDir);
  } catch (error) {
    console.error(`[validate-suite] Error: cannot read suite dir ${suiteDir} (${error.message})`);
    process.exit(2);
  }
  if (!suiteFiles.includes('suite.json')) {
    console.error(`[validate-suite] Error: ${suiteDir} does not contain suite.json`);
    process.exit(2);
  }

  digestValue = await computeDigest(suiteDir);

  let suiteInfo = { registry: [], suiteVersion: null, declaredComparators: null };
  const suiteText = await readFile(path.join(suiteDir, 'suite.json'), 'utf8');
  const suiteNode = parseStrict(ctx, 'suite.json', suiteText);
  if (suiteNode) {
    const comparatorsEntry = suiteNode.kind === 'object' ? prop(suiteNode, 'comparators') : undefined;
    if (comparatorsEntry && comparatorsEntry.value.kind === 'array') {
      suiteInfo.declaredComparators = new Set(
        comparatorsEntry.value.items.filter((item) => item.kind === 'string').map((item) => item.value),
      );
    }
    const validated = await validateSuite(ctx, suiteDir, suiteNode, digestValue);
    if (validated) {
      suiteInfo.registry = validated.registry;
      suiteInfo.suiteVersion = validated.suiteVersion;
      suiteVersion = validated.suiteVersion;
    }
  }

  // Registry entries must point at existing case directories with case.json.
  for (const entry of suiteInfo.registry) {
    const caseFilePath = path.posix.join(entry.casePath, 'case.json');
    if (!(await pathExists(suiteDir, entry.casePath))) {
      ctx.diag('suite.json', entry.pathEntry.value.line, entry.pathEntry.value.col, 'E-REGISTRY-STALE', `registry path '${entry.casePath}' for id '${entry.id}' does not exist under cases/`);
      continue;
    }
    if (!(await pathExists(suiteDir, caseFilePath))) {
      ctx.diag('suite.json', entry.pathEntry.value.line, entry.pathEntry.value.col, 'E-REGISTRY-STALE', `registry path '${entry.casePath}' for id '${entry.id}' has no case.json`);
    }
  }

  // Every case directory must be registered.
  const caseDirs = await scanCaseDirs(suiteDir);
  const registeredPaths = new Set(suiteInfo.registry.map((entry) => entry.casePath));
  const registryByPath = new Map(suiteInfo.registry.map((entry) => [entry.casePath, entry]));
  for (const relDir of caseDirs) {
    if (!registeredPaths.has(relDir)) {
      ctx.diag('suite.json', 1, 1, 'E-REGISTRY-MISSING', `case directory '${relDir}' has a case.json but is missing from the suite.json case registry`);
    }
  }

  // Validate every case.json found on disk.
  for (const relDir of caseDirs) {
    const relPath = path.posix.join(relDir, 'case.json');
    const text = await readFile(path.join(suiteDir, relPath), 'utf8');
    await validateCase(ctx, suiteDir, relPath, text, relDir, suiteInfo);
  }

  // Report mode.
  if (options.report) {
    const reportFile = path.resolve(options.report);
    let reportText;
    try {
      reportText = await readFile(reportFile, 'utf8');
    } catch (error) {
      console.error(`[validate-suite] Error: cannot read report file ${reportFile} (${error.message})`);
      process.exit(2);
    }
    const displayFile = options.report;
    const reportNode = parseStrict(ctx, displayFile, reportText);
    if (reportNode) {
      validateReport(ctx, displayFile, reportNode, suiteDir, digestValue, suiteVersion);
    }
  }

  if (options.digest) {
    console.log(`suiteDigest ${digestValue}`);
  }

  if (ctx.hasErrors()) {
    console.error(`[validate-suite] ${ctx.diagnostics.length} violation(s):`);
    for (const diagnostic of ctx.diagnostics) {
      console.error(`  ${diagnostic.format()}`);
    }
    process.exit(1);
  }

  const caseCount = caseDirs.length;
  const registryCount = suiteInfo.registry.length;
  console.log(
    `[validate-suite] ${path.relative(process.cwd(), suiteDir) || '.'}: suite.json + ${caseCount} case(s) (registry ${registryCount}) + digest ok` +
      (options.report ? `; report ok` : '') +
      '.',
  );
}

main().catch((error) => {
  console.error('[validate-suite] Error:', error);
  process.exit(1);
});

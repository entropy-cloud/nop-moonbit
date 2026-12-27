// compare.mjs — comparator + assertion semantics for the incubation Nop
// recorder (owner doc docs/architecture/nop-compat-suite.md §5).
//
// DUPLICATION-OF-VERIFIED-SYNC (same arrangement as nop-compat/tools/
// embed-suite.mjs duplicates the frozen suiteDigest algorithm): this module
// duplicates the WI3 runner comparator/assertion semantics from
// nop-compat/runner/{compare,assert}.mbt. The suite corpus must stay
// language-neutral, so the recorder cannot import MoonBit code; the JS
// implementation below is kept in verified sync by recorder.test.mjs, which
// exercises the same positive/negative semantics as runner_tests.mbt:
//
// - json-normalized: object key order irrelevant, array order significant,
//   null vs missing vs "" vs [] all distinct, no implicit type conversion,
//   numbers compared as exact rationals via their source lexemes.
// - text-exact: codepoint sequence equality (JS strings; corpus files are
//   UTF-8 text, binary comparisons are out of recorder scope).
// - assertions: the runner's eight-type vocabulary; this recorder implements
//   the six structural types (http-status, json-pointer-equals, exists,
//   absent, error-code, array-length) and refuses the two tolerance-based
//   types (unordered-set-equals, numeric-close) as non-evaluable so a case
//   needing them fails loudly instead of silently relaxing semantics.
//
// Strict-format corpus validation (comments/trailing commas/JSON5) is owned
// by nop-compat/tools/validate-suite.mjs and intentionally NOT duplicated
// here. What IS duplicated here (DUPLICATION-OF-VERIFIED-SYNC, exercised by
// recorder.test.mjs) is the lexeme-preserving JSON parse: plain JSON.parse
// collapses number lexemes into IEEE doubles, which loses the source lexeme
// that json-normalized number equality is defined on (WI5 audit finding F-1:
// `9007199254740993` vs `9007199254740992` must compare unequal, exactly as
// the MoonBit runner does with preserve_number_repr). parseJsonLexeme keeps
// each number's source lexeme in a JsonNumber wrapper; it is strict JSON —
// comments, trailing commas and JSON5 forms are still rejected, mirroring
// JSON.parse's acceptance surface, plus duplicate keys are rejected (H-7:
// same verdict as validate-suite's strict tokenizer — last-wins would let
// the two tools disagree on the same corpus). All recorder feed sites use
// it: the corpus read (core.mjs readJsonFile), compareByComparator's
// expected/actual text parse, the driver request-envelope read AND the
// driver response/stdout capture (H-2: driver text feeds go through
// parseJsonLexeme and leave the recorder via serializeJsonLexeme, which
// emits source lexemes — no JSON.parse→JSON.stringify double collapse in
// either direction of the driver flow).

// Number node carrying its source lexeme (no Double is ever consulted for
// json-normalized equality — sync of runner compare.mbt semantics).
export class JsonNumber {
  constructor(lexeme) {
    this.lexeme = lexeme;
  }
}

// Strict-JSON parser that preserves number lexemes. Throws SyntaxError on
// anything JSON.parse would reject (same acceptance surface: no comments, no
// trailing commas, no JSON5 literals/hex/single quotes).
export function parseJsonLexeme(text) {
  let i = 0;
  const fail = (msg) => {
    throw new SyntaxError(`${msg} at position ${i}`);
  };
  const skipWs = () => {
    while (i < text.length) {
      const c = text[i];
      if (c === '\t' || c === '\n' || c === '\r' || c === ' ') i += 1;
      else break;
    }
  };
  function parseString() {
    i += 1; // opening quote
    let out = '';
    for (;;) {
      if (i >= text.length) fail('unterminated string');
      const c = text[i];
      if (c === '"') {
        i += 1;
        return out;
      }
      if (c === '\\') {
        i += 1;
        const esc = text[i];
        i += 1;
        if (esc === 'u') {
          const hex = text.slice(i, i + 4);
          if (!/^[0-9a-fA-F]{4}$/u.test(hex)) fail('invalid \\u escape');
          i += 4;
          out += String.fromCharCode(parseInt(hex, 16));
        } else if (esc === 'b') out += '\b';
        else if (esc === 'f') out += '\f';
        else if (esc === 'n') out += '\n';
        else if (esc === 'r') out += '\r';
        else if (esc === 't') out += '\t';
        else if (esc === '"' || esc === '\\' || esc === '/') out += esc;
        else fail(`invalid escape '\\${esc}'`);
      } else {
        const code = text.charCodeAt(i);
        if (code < 0x20) fail('unescaped control character in string');
        out += c;
        i += 1;
      }
    }
  }
  function parseNumber() {
    const start = i;
    const m = /^-?(0|[1-9][0-9]*)(\.[0-9]+)?([eE][+-]?[0-9]+)?/u.exec(text.slice(i));
    if (!m || m[0] === '') fail('invalid number literal');
    i += m[0].length;
    // Reject extensions the regex would otherwise leave partially consumed.
    const after = text[i];
    if (after !== undefined && /[0-9.eE+-]/u.test(after)) fail('invalid number literal');
    return new JsonNumber(m[0]);
  }
  function parseArray() {
    i += 1; // '['
    const arr = [];
    skipWs();
    if (text[i] === ']') {
      i += 1;
      return arr;
    }
    for (;;) {
      arr.push(parseValue());
      skipWs();
      if (text[i] === ',') {
        i += 1;
        skipWs();
        if (text[i] === ']') fail('trailing comma in array');
        continue;
      }
      if (text[i] === ']') {
        i += 1;
        return arr;
      }
      fail("expected ',' or ']'");
    }
  }
  function parseObject() {
    i += 1; // '{'
    const obj = {};
    skipWs();
    if (text[i] === '}') {
      i += 1;
      return obj;
    }
    for (;;) {
      skipWs();
      if (text[i] !== '"') fail('expected string key');
      const key = parseString();
      skipWs();
      if (text[i] !== ':') fail("expected ':'");
      i += 1;
      if (Object.prototype.hasOwnProperty.call(obj, key)) fail(`duplicate key '${key}'`);
      obj[key] = parseValue();
      skipWs();
      if (text[i] === ',') {
        i += 1;
        if (text[i] === '}') fail('trailing comma in object');
        continue;
      }
      if (text[i] === '}') {
        i += 1;
        return obj;
      }
      fail("expected ',' or '}'");
    }
  }
  function parseValue() {
    skipWs();
    if (i >= text.length) fail('unexpected end of input');
    const c = text[i];
    if (c === '{') return parseObject();
    if (c === '[') return parseArray();
    if (c === '"') return parseString();
    if (c === '-' || (c >= '0' && c <= '9')) return parseNumber();
    if (text.startsWith('true', i)) {
      i += 4;
      return true;
    }
    if (text.startsWith('false', i)) {
      i += 5;
      return false;
    }
    if (text.startsWith('null', i)) {
      i += 4;
      return null;
    }
    fail(`unexpected token '${c}'`);
  }
  const value = parseValue();
  skipWs();
  if (i !== text.length) fail('trailing content after JSON value');
  return value;
}

// ---------------------------------------------------------------------------
// Lexeme-preserving serialization (H-2, inverse feed direction of
// parseJsonLexeme): JsonNumber nodes emit their SOURCE lexeme, so numbers a
// driver captured as text keep that lexeme on the way out. Plain JS numbers
// serialize as String(n) (JSON.stringify semantics: non-finite -> null,
// -0 -> "0"; the json-normalized comparator canonicalizes -0 and 0 alike to
// 0e0, per profile defaults). Formatting mirrors JSON.stringify(value, null,
// 2) exactly for plain values, so expected files recorded before H-2 stay
// byte-compatible for safe-integer corpora.
// ---------------------------------------------------------------------------

function serializeLexemeInner(value, unit, level) {
  if (value instanceof JsonNumber) return value.lexeme;
  if (value === null) return 'null';
  const t = typeof value;
  if (t === 'string') return JSON.stringify(value);
  if (t === 'boolean') return value ? 'true' : 'false';
  if (t === 'number') return Number.isFinite(value) ? String(value) : 'null';
  const childPad = unit.repeat(level + 1);
  const closePad = unit.repeat(level);
  if (Array.isArray(value)) {
    if (value.length === 0) return '[]';
    const items = value.map((v) => `${childPad}${serializeLexemeInner(v, unit, level + 1)}`);
    return `[\n${items.join(',\n')}\n${closePad}]`;
  }
  if (t === 'object') {
    const entries = [];
    for (const k of Object.keys(value)) {
      const v = value[k];
      if (v === undefined) continue; // JSON.stringify object semantics
      entries.push(`${childPad}${JSON.stringify(k)}: ${serializeLexemeInner(v, unit, level + 1)}`);
    }
    if (entries.length === 0) return '{}';
    return `{\n${entries.join(',\n')}\n${closePad}}`;
  }
  return 'null';
}

export function serializeJsonLexeme(value, indent = 2) {
  const unit = typeof indent === 'number' ? ' '.repeat(indent) : typeof indent === 'string' ? indent : '';
  return serializeLexemeInner(value, unit, 0);
}

// ---------------------------------------------------------------------------
// Exact-rational number comparison (sync of runner normalize_number_lexeme).
// ---------------------------------------------------------------------------

const DIGITS = /^[0-9]$/;

function isDigit(ch) {
  return ch !== undefined && DIGITS.test(ch);
}

// Canonical form of a JSON number lexeme: `<sign><digits>e<exp>` where digits
// has no leading/trailing zero and exp is the power-of-ten exponent of the
// last digit. Zero canonicalizes to "0e0". Arbitrary length. Returns null on
// an invalid lexeme.
export function normalizeNumberLexeme(lex) {
  let i = 0;
  let neg = false;
  if (lex[0] === '-') {
    neg = true;
    i = 1;
  }
  let intDigits = '';
  while (i < lex.length && isDigit(lex[i])) {
    intDigits += lex[i];
    i += 1;
  }
  let fracDigits = '';
  if (lex[i] === '.') {
    i += 1;
    while (i < lex.length && isDigit(lex[i])) {
      fracDigits += lex[i];
      i += 1;
    }
  }
  let exp = 0;
  if (lex[i] === 'e' || lex[i] === 'E') {
    i += 1;
    let expNeg = false;
    if (lex[i] === '+' || lex[i] === '-') {
      expNeg = lex[i] === '-';
      i += 1;
    }
    let dstr = '';
    while (i < lex.length && isDigit(lex[i])) {
      dstr += lex[i];
      i += 1;
    }
    if (dstr.length === 0 || dstr.length > 9) return null;
    exp = Number(dstr);
    if (expNeg) exp = -exp;
  }
  if (i !== lex.length || intDigits.length === 0) return null;
  const digits = intDigits + fracDigits;
  let exp10 = exp - fracDigits.length;
  let start = 0;
  while (start < digits.length - 1 && digits[start] === '0') start += 1;
  let body = digits.slice(start);
  if (/^0+$/.test(body)) return '0e0';
  let end = body.length;
  while (end > 0 && body[end - 1] === '0') {
    end -= 1;
    exp10 += 1;
  }
  body = body.slice(0, end);
  return `${neg ? '-' : ''}${body}e${exp10}`;
}

// Integral value of a number lexeme, parsed from its SOURCE lexeme with no
// Double round trip (sync of runner suite_model.mbt int_of_lexeme, used by
// the runner's http-status / array-length numeric assertion parameters).
// Returns the integer as a JS number, or null when the lexeme is not a
// clean in-range integer: fraction/exponent digits must all be '0', and the
// zero-trimmed integer part may not exceed 9 digits (the runner's Int32
// range). The recorder maps null to 'not-evaluable' — the loud outcome —
// instead of a silent numeric coercion.
export function intOfLexeme(lex) {
  let body = lex;
  let neg = false;
  if (body.startsWith('-')) {
    neg = true;
    body = body.slice(1);
  }
  const stop = body.search(/[.eE]/);
  const intPart = stop === -1 ? body : body.slice(0, stop);
  if (!/^[0-9]+$/.test(intPart)) return null;
  const rest = stop === -1 ? '' : body.slice(stop);
  for (const c of rest) {
    if (c === '.' || c === 'e' || c === 'E' || c === '-' || c === '+') continue;
    if (c !== '0') return null; // any nonzero fraction/exponent digit
  }
  let trimmed = intPart.replace(/^0+/, '');
  if (trimmed.length === 0) trimmed = '0';
  if (trimmed.length > 9) return null;
  const v = Number(trimmed);
  return neg ? -v : v;
}

// json-normalized comparator. Returns null on malformed number lexemes
// (non-evaluable), otherwise boolean.
export function jsonNormalized(a, b) {
  if (a === null || b === null) return a === null && b === null;
  // Numbers (plain or lexeme-bearing) compare via their SOURCE lexeme —
  // sync of runner compare.mbt: no implicit conversions, no Double in this
  // path. For a plain JS number the only lexeme recoverable is String(n).
  const na = a instanceof JsonNumber || typeof a === 'number';
  const nb = b instanceof JsonNumber || typeof b === 'number';
  if (na || nb) {
    if (!na || !nb) return false; // number vs bool/string/null/array/object
    const la = a instanceof JsonNumber ? a.lexeme : String(a);
    const lb = b instanceof JsonNumber ? b.lexeme : String(b);
    const ca = normalizeNumberLexeme(la);
    const cb = normalizeNumberLexeme(lb);
    if (ca === null || cb === null) return null;
    return ca === cb;
  }
  if (typeof a === 'boolean' || typeof a === 'string') {
    return typeof b === typeof a && a === b;
  }
  if (Array.isArray(a)) {
    if (!Array.isArray(b)) return false;
    if (a.length !== b.length) return false;
    for (let i = 0; i < a.length; i += 1) {
      const eq = jsonNormalized(a[i], b[i]);
      if (eq === null || !eq) return eq;
    }
    return true;
  }
  if (typeof a === 'object') {
    const ka = Object.keys(a);
    const kb = Object.keys(b);
    if (ka.length !== kb.length) return false;
    for (const k of ka) {
      if (!Object.prototype.hasOwnProperty.call(b, k)) return false;
      const eq = jsonNormalized(a[k], b[k]);
      if (eq === null || !eq) return eq;
    }
    return true;
  }
  return false;
}

export function textExact(a, b) {
  return a === b;
}

// ---------------------------------------------------------------------------
// RFC 6901 JSON Pointer (read-only subset, sync of runner assert.mbt).
// ---------------------------------------------------------------------------

function decodeToken(token) {
  return token.replace(/~1/g, '/').replace(/~0/g, '~');
}

// Returns the decoded token array, or null on an invalid pointer.
export function pointerTokens(pointer) {
  if (pointer === '') return [];
  if (typeof pointer !== 'string' || !pointer.startsWith('/')) return null;
  const tokens = [];
  let cur = '';
  let i = 1;
  while (i < pointer.length) {
    const ch = pointer[i];
    if (ch === '/') {
      tokens.push(decodeToken(cur));
      cur = '';
      i += 1;
    } else if (ch === '~') {
      if (i + 1 >= pointer.length) return null;
      if (pointer[i + 1] === '0') cur += '~';
      else if (pointer[i + 1] === '1') cur += '/';
      else return null;
      i += 2;
    } else {
      cur += ch;
      i += 1;
    }
  }
  tokens.push(decodeToken(cur));
  return tokens;
}

// Resolve result: { found: true, value } or { found: false }. Returns null on
// an invalid pointer.
export function resolvePointer(root, pointer) {
  const tokens = pointerTokens(pointer);
  if (tokens === null) return null;
  let cur = root;
  for (const token of tokens) {
    if (Array.isArray(cur)) {
      if (!/^[0-9]+$/.test(token)) return { found: false };
      if (token.length > 1 && token[0] === '0') return { found: false };
      const idx = Number(token);
      if (idx >= cur.length) return { found: false };
      cur = cur[idx];
    } else if (cur !== null && typeof cur === 'object') {
      if (!Object.prototype.hasOwnProperty.call(cur, token)) return { found: false };
      cur = cur[token];
    } else {
      return { found: false };
    }
  }
  return { found: true, value: cur };
}

// ---------------------------------------------------------------------------
// profile.excludePointers (WI9): JSON Pointer removal applied to BOTH sides
// before json-normalized comparison (owner §5 "契约声明可忽略路径 + 记录理由").
// Removal is not a comparison tolerance: the pointers delete matched object
// keys / array elements from each side independently, so a field missing on
// one side after exclusion is equal to its absence on the other — and only
// explicitly declared, reviewable paths may enter profile.excludePointers
// (no global tolerance; a pointer that matches nothing on a side is a no-op
// there). Array-index pointers are applied sequentially in the declared
// order, each against the state left by the previous removal (re-indexing is
// inherent to element removal); corpus pointers therefore pin exact indices.
// ---------------------------------------------------------------------------

// Returns `value` with the node at `pointer` removed (object key deleted /
// array element spliced), or `value` unchanged when the pointer matches
// nothing. Throws on a malformed pointer (callers validate corpus pointers;
// an invalid pointer is a case-authoring bug and must fail loudly).
export function excludeJsonPointer(value, pointer) {
  const tokens = pointerTokens(pointer);
  if (tokens === null) throw new Error(`invalid JSON Pointer '${pointer}'`);
  return removeAtPointer(value, tokens);
}

function removeAtPointer(value, tokens) {
  // F-3 (WI16): whole-document pointer "" removes the entire document —
  // aligned with the MoonBit runner (compare.mbt remove_at_pointer returns
  // Json::null): both sides now produce JSON null, not JS undefined.
  if (tokens.length === 0) return null;
  const token = tokens[0];
  const rest = tokens.slice(1);
  if (Array.isArray(value)) {
    if (!/^[0-9]+$/.test(token)) return value;
    const idx = Number(token);
    if (idx >= value.length) return value;
    const copy = value.slice();
    if (rest.length === 0) copy.splice(idx, 1);
    else copy[idx] = removeAtPointer(copy[idx], rest);
    return copy;
  }
  if (value !== null && typeof value === 'object') {
    if (!Object.prototype.hasOwnProperty.call(value, token)) return value;
    const copy = { ...value };
    if (rest.length === 0) delete copy[token];
    else copy[token] = removeAtPointer(copy[token], rest);
    return copy;
  }
  return value;
}

// Apply the declared exclusion list in order. Non-string entries are skipped
// (validate-suite rejects them; the recorder stays total here).
export function excludeJsonPointers(value, pointers) {
  if (!Array.isArray(pointers)) return value;
  let out = value;
  for (const p of pointers) {
    if (typeof p !== 'string') continue;
    out = excludeJsonPointer(out, p);
  }
  return out;
}

// ---------------------------------------------------------------------------
// Assertions (sync of runner assert.mbt; recorder subset — see file header).
// ---------------------------------------------------------------------------

// Numeric assertion parameter (http-status / array-length; H-1): corpus
// values arrive as lexeme-bearing JsonNumber — Number(JsonNumber) was NaN
// and made both active cases fail forever. Plain numbers keep Number
// equality (the plain-object self-test feed shape). Returns { int } on
// success or { notEvaluable: reason } for the loud outcomes.
function assertionIntValue(a) {
  if (a.value instanceof JsonNumber) {
    const n = intOfLexeme(a.value.lexeme);
    if (n === null) {
      return { notEvaluable: `assertion value lexeme '${a.value.lexeme}' is not a clean integer` };
    }
    return { int: n };
  }
  if (typeof a.value === 'number' && Number.isInteger(a.value)) return { int: a.value };
  return { notEvaluable: 'assertion value must be an integer number' };
}

// Outcome of one assertion: 'passed' | 'failed' | 'not-evaluable'.
export function evalAssertion(a, output) {
  switch (a.type) {
    case 'http-status': {
      let v;
      if (typeof output === 'number') v = output;
      else if (output !== null && typeof output === 'object' && !Array.isArray(output))
        v = output.status;
      if (typeof v !== 'number') return 'not-evaluable';
      // a.value may be a lexeme-bearing JsonNumber from the corpus read:
      // compare via its source lexeme as an exact integer (H-1).
      const ev = assertionIntValue(a);
      if (ev.notEvaluable !== undefined) return 'not-evaluable';
      return v === ev.int ? 'passed' : 'failed';
    }
    case 'json-pointer-equals': {
      const r = resolvePointer(output, a.pointer);
      if (r === null) return 'not-evaluable';
      if (!r.found) return 'failed';
      const eq = jsonNormalized(r.value, a.value);
      return eq === null ? 'not-evaluable' : eq ? 'passed' : 'failed';
    }
    case 'exists': {
      const r = resolvePointer(output, a.pointer);
      if (r === null) return 'not-evaluable';
      return r.found ? 'passed' : 'failed';
    }
    case 'absent': {
      const r = resolvePointer(output, a.pointer);
      if (r === null) return 'not-evaluable';
      return r.found ? 'failed' : 'passed';
    }
    case 'error-code': {
      let candidate;
      if (output !== null && typeof output === 'object' && !Array.isArray(output)) {
        if (typeof output.code === 'string') candidate = output.code;
        else if (
          output.error !== null &&
          typeof output.error === 'object' &&
          typeof output.error.code === 'string'
        )
          candidate = output.error.code;
      }
      if (candidate === undefined) return 'not-evaluable';
      // The runner pins error-code expected values as strings (assert.mbt
      // parses the expected code as Json::String); a lexeme-bearing number
      // is outside the assertion vocabulary — stay loud, don't coerce.
      if (a.value instanceof JsonNumber) return 'not-evaluable';
      return candidate === a.value ? 'passed' : 'failed';
    }
    case 'array-length': {
      const r = resolvePointer(output, a.pointer);
      if (r === null) return 'not-evaluable';
      if (!r.found) return 'failed';
      if (!Array.isArray(r.value)) return 'not-evaluable';
      const ev = assertionIntValue(a);
      if (ev.notEvaluable !== undefined) return 'not-evaluable';
      return r.value.length === ev.int ? 'passed' : 'failed';
    }
    default:
      // unordered-set-equals / numeric-close: outside the recorder's
      // implemented subset — fail loudly as non-evaluable (owner §5: no
      // silent tolerance).
      return 'not-evaluable';
  }
}

// All assertions must pass; first failure or non-evaluable wins.
export function evalAssertions(list, output) {
  for (const a of list) {
    const outcome = evalAssertion(a, output);
    if (outcome !== 'passed') return outcome;
  }
  return 'passed';
}

// ---------------------------------------------------------------------------
// Comparator dispatch by expected.comparator.
// ---------------------------------------------------------------------------

// Returns 'pass' | 'fail' | 'not-evaluable'.
export function compareByComparator(comparator, expectedText, actualText) {
  if (comparator === 'json-normalized') {
    let a;
    let b;
    try {
      a = parseJsonLexeme(expectedText);
      b = parseJsonLexeme(actualText);
    } catch {
      return 'not-evaluable';
    }
    const eq = jsonNormalized(a, b);
    if (eq === null) return 'not-evaluable';
    return eq ? 'pass' : 'fail';
  }
  if (comparator === 'text-exact') {
    return textExact(expectedText, actualText) ? 'pass' : 'fail';
  }
  // bytes-exact needs a byte-faithful channel; the recorder drivers carry
  // content as UTF-8 strings, so binary comparators are refused loudly.
  return 'not-evaluable';
}

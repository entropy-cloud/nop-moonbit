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
// here; this module reads corpus files with plain JSON.parse.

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

// json-normalized comparator. Returns null on malformed number lexemes
// (non-evaluable), otherwise boolean.
export function jsonNormalized(a, b) {
  if (a === null || b === null) return a === null && b === null;
  const ta = typeof a;
  const tb = typeof b;
  if (ta !== tb) return false; // no implicit conversions; bool/string/number distinct
  if (ta === 'boolean' || ta === 'string') return a === b;
  if (ta === 'number') {
    const ca = normalizeNumberLexeme(String(a));
    const cb = normalizeNumberLexeme(String(b));
    if (ca === null || cb === null) return null;
    return ca === cb;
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
  if (ta === 'object') {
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
// Assertions (sync of runner assert.mbt; recorder subset — see file header).
// ---------------------------------------------------------------------------

// Outcome of one assertion: 'passed' | 'failed' | 'not-evaluable'.
export function evalAssertion(a, output) {
  switch (a.type) {
    case 'http-status': {
      let v;
      if (typeof output === 'number') v = output;
      else if (output !== null && typeof output === 'object' && !Array.isArray(output))
        v = output.status;
      if (typeof v !== 'number') return 'not-evaluable';
      return v === a.value ? 'passed' : 'failed';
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
      return candidate === a.value ? 'passed' : 'failed';
    }
    case 'array-length': {
      const r = resolvePointer(output, a.pointer);
      if (r === null) return 'not-evaluable';
      if (!r.found) return 'failed';
      if (!Array.isArray(r.value)) return 'not-evaluable';
      return r.value.length === a.value ? 'passed' : 'failed';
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
      a = JSON.parse(expectedText);
      b = JSON.parse(actualText);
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

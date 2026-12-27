// driver-http.mjs — http/graphql driver channel of the incubation Nop
// reference recorder. Sends the generic request envelope from the case
// `input/` (owner doc §4: method, path, optional headers, query, body) to the
// fixed Nop server and returns the generic response envelope
// { status, headers?, body } as the step output.
//
// Envelope rules (frozen by the suite format, not redefined here):
// - request body that is a JSON object/array is sent as application/json;
//   a string body is sent verbatim (text/plain).
// - if step.input.params.bearer is present (typically populated by a
//   declarative bindings entry from an earlier login step), the driver sends
//   `Authorization: Bearer <value>`; no string templating of files ever
//   happens — the value travels only in memory.
// - the recorded response envelope keeps only the `content-type` response
//   header (all other transport headers vary per run and are not part of the
//   compatibility surface).
// - a response body is parsed with the lexeme-preserving parser when its
//   content-type declares JSON and it parses (H-2: plain JSON.parse would
//   collapse number lexemes into IEEE doubles before comparison); otherwise
//   it is kept as a string. Number lexemes leave the recorder through
//   serializeJsonLexeme (core.mjs record/verify), never JSON.stringify.

import { readFile } from 'fs/promises';
import path from 'path';
import { parseJsonLexeme, serializeJsonLexeme, JsonNumber } from './compare.mjs';

function notRun(reason, detail) {
  const e = new Error(detail);
  e.notRun = true;
  e.reason = reason;
  return e;
}

// Scalar envelope value as a string (query params / header values): a
// lexeme-bearing number contributes its source lexeme verbatim.
function scalarText(v) {
  return v instanceof JsonNumber ? v.lexeme : String(v);
}

// WI12 declarative bound params (core.mjs bindStepParams resolved them from
// strictly earlier step outputs; values travel in memory only, no file
// templating). Consumed shapes:
//   bearer          -> Authorization: Bearer header (WI9, unchanged)
//   query.<name>    -> merged into the envelope query string
//   body.<dotted>   -> merged into the envelope JSON body at that dotted path
//                      (intermediate objects are created; body must be or
//                      become a JSON object)
// Anything else is a loud contract violation, never silently ignored.
function applyBoundParams(envelope, params, stepId) {
  for (const [key, value] of Object.entries(params || {})) {
    if (key === 'bearer' || key === 'verbose' || key === 'files') continue;
    if (key.startsWith('query.')) {
      if (!envelope.query || typeof envelope.query !== 'object') envelope.query = {};
      envelope.query[key.slice('query.'.length)] = value;
      continue;
    }
    if (key.startsWith('body.')) {
      if (envelope.body === undefined || envelope.body === null) envelope.body = {};
      if (typeof envelope.body !== 'object' || Array.isArray(envelope.body)) {
        throw new Error(
          `step '${stepId}': bound param '${key}' needs a JSON-object request body`,
        );
      }
      const segments = key.slice('body.'.length).split('.');
      let node = envelope.body;
      for (let i = 0; i < segments.length - 1; i += 1) {
        const seg = segments[i];
        if (typeof node[seg] !== 'object' || node[seg] === null) node[seg] = {};
        node = node[seg];
      }
      node[segments[segments.length - 1]] = value;
      continue;
    }
    throw new Error(
      `step '${stepId}': unsupported bound param key '${key}' ` +
        '(allowed: bearer | query.<name> | body.<dotted.path>)',
    );
  }
  return envelope;
}

export function createHttpDriver({ baseUrl, fetchImpl = fetch } = {}) {
  return {
    async runStep({ caseDir, step, context }) {
      // entry is relative to the case's input root (owner §4: input.root)
      const envelopeRel = step.input.entry || 'request.json';
      const envelopePath = path.join(caseDir, step.input.root || 'input', envelopeRel);
      let envelope;
      try {
        // Lexeme-preserving envelope read (H-2): request-body number lexemes
        // must reach the wire exactly as written in the corpus, not rounded
        // through an IEEE double by plain JSON.parse.
        envelope = parseJsonLexeme(await readFile(envelopePath, 'utf8'));
      } catch (e) {
        throw new Error(`cannot read request envelope '${envelopeRel}': ${e.message}`);
      }
      if (typeof envelope.path !== 'string' || !envelope.path.startsWith('/')) {
        throw new Error(`${envelopeRel}: request envelope path must be an absolute path string`);
      }
      // WI12: merge declarative bound params (from step.bindings) into the
      // envelope before URL/body construction — in-memory values only.
      applyBoundParams(envelope, step.input && step.input.params, step.id);
      const url = new URL(envelope.path, baseUrl);
      if (envelope.query && typeof envelope.query === 'object') {
        for (const [k, v] of Object.entries(envelope.query)) url.searchParams.set(k, scalarText(v));
      }
      const headers = {};
      for (const [k, v] of Object.entries(envelope.headers || {})) headers[k] = scalarText(v);
      // WI9 login binding: the case-level runtime token (profile.login) is
      // injected here, in memory only. An explicit envelope Authorization
      // header always wins (anonymous-401 cases simply declare no profile).
      const bearer = step.input && step.input.params ? step.input.params.bearer : undefined;
      if (
        !headers.Authorization &&
        context &&
        typeof context.authToken === 'string' &&
        context.authToken.length > 0
      ) {
        headers.Authorization = `Bearer ${context.authToken}`;
      }
      if (typeof bearer === 'string' && bearer.length > 0) {
        headers.Authorization = `Bearer ${bearer}`;
      }
      let body;
      if (envelope.body !== undefined && envelope.body !== null) {
        if (typeof envelope.body === 'string') {
          body = envelope.body;
          if (!headers['Content-Type']) headers['Content-Type'] = 'text/plain';
        } else {
          // Lexeme-preserving outbound body (H-2): source lexemes on the wire.
          body = serializeJsonLexeme(envelope.body);
          if (!headers['Content-Type']) headers['Content-Type'] = 'application/json';
        }
      }
      let res;
      try {
        res = await fetchImpl(url, {
          method: envelope.method || 'GET',
          headers,
          body,
        });
      } catch (e) {
        throw notRun('host-unavailable', `cannot reach ${baseUrl}: ${e.message}`);
      }
      const rawBody = await res.text();
      const contentType = res.headers.get('content-type') || '';
      let parsedBody = rawBody;
      if (/json/i.test(contentType)) {
        try {
          // Lexeme-preserving capture (H-2): response lexemes survive into
          // the recorded/compared output (they leave via serializeJsonLexeme).
          parsedBody = parseJsonLexeme(rawBody);
        } catch {
          parsedBody = rawBody;
        }
      }
      return {
        status: res.status,
        headers: contentType ? { 'content-type': contentType } : undefined,
        body: parsedBody,
      };
    },
  };
}

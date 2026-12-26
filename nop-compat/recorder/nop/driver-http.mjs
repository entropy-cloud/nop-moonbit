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
// - a response body is parsed into JSON when its content-type declares JSON
//   and it parses; otherwise it is kept as a string.

import { readFile } from 'fs/promises';
import path from 'path';

function notRun(reason, detail) {
  const e = new Error(detail);
  e.notRun = true;
  e.reason = reason;
  return e;
}

export function createHttpDriver({ baseUrl, fetchImpl = fetch } = {}) {
  return {
    async runStep({ caseDir, step, context }) {
      // entry is relative to the case's input root (owner §4: input.root)
      const envelopeRel = step.input.entry || 'request.json';
      const envelopePath = path.join(caseDir, step.input.root || 'input', envelopeRel);
      let envelope;
      try {
        envelope = JSON.parse(await readFile(envelopePath, 'utf8'));
      } catch (e) {
        throw new Error(`cannot read request envelope '${envelopeRel}': ${e.message}`);
      }
      if (typeof envelope.path !== 'string' || !envelope.path.startsWith('/')) {
        throw new Error(`${envelopeRel}: request envelope path must be an absolute path string`);
      }
      const url = new URL(envelope.path, baseUrl);
      if (envelope.query && typeof envelope.query === 'object') {
        for (const [k, v] of Object.entries(envelope.query)) url.searchParams.set(k, String(v));
      }
      const headers = {};
      for (const [k, v] of Object.entries(envelope.headers || {})) headers[k] = String(v);
      const bearer = step.input && step.input.params ? step.input.params.bearer : undefined;
      if (typeof bearer === 'string' && bearer.length > 0) {
        headers.Authorization = `Bearer ${bearer}`;
      }
      let body;
      if (envelope.body !== undefined && envelope.body !== null) {
        if (typeof envelope.body === 'string') {
          body = envelope.body;
          if (!headers['Content-Type']) headers['Content-Type'] = 'text/plain';
        } else {
          body = JSON.stringify(envelope.body);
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
          parsedBody = JSON.parse(rawBody);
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

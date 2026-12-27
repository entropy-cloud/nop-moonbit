# cli:convert#error-unsupported-target-format

- Input is the real upstream `code-semantics.xdef` (nop-code _vfs; Nop commit pinned in record-meta).
- Deliberate error face: converting xdef to json has no registered transformation — expected pins the deterministic failure `java.lang.IllegalArgumentException: unsupported transformation from xdef to json` with exit 1 (no partial artifact).
- Complements the success faces: same channel, loud-fail semantics, no exclusion needed.

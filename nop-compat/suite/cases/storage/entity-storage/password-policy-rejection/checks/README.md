# storage:entity-storage#password-policy-rejection

- Authenticated single-step case on the real NopAuthUser save endpoint (dev/H2 boot, nop/123 login via profile.login; Nop commit + jar sha pinned in record-meta).
- Deliberate rejection face: the saved password deliberately lacks special characters; expected pins the exact error `nop.err.auth.password-contains-too-few-special-char` (json-normalized on the error envelope).
- Input corrected by live probe: a <8-char password hits the length rule first, so the landed input is length-valid but special-char-invalid — the case tests the special-char rule specifically.
- No write cleanup needed: the save is rejected, no row is created.

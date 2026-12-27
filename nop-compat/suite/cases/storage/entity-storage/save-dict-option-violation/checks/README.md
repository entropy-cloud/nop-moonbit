# storage:entity-storage#save-dict-option-violation

- Authenticated single-step case on the real NopAuthUser save endpoint (dev/H2 boot, nop/123 login via profile.login).
- Deliberate constraint-rejection face: gender 99 is outside the gender dictionary options; expected pins the exact error `nop.err.biz.invalid-dict-option` (json-normalized).
- Save is rejected, no row persists — no cleanup step required; no unstable fields in the error envelope, so no excludePointers.

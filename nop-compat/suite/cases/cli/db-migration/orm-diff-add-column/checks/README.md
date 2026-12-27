# cli:db-migration#orm-diff-add-column

- Inputs are two real ORM model versions (old/new) derived from the nop-benchmark orm model with an added EMAIL column; the pair is stored byte-exact in input/.
- Channel is the quarkus nop-cli `gen-migration` OFFLINE ORM diff (no live DB): expected pins the deterministic addColumn migration.xml text + sha256 for version `wi12-0.5.0`.
- Live-DB migrate/plan/validate forms are deferred with reasoning (external DB lifecycle exceeds single-case determinism) — see plan/log; this case is the WI12 observable DDL/migration probe required by review fix ③.

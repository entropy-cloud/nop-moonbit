// Audit probe module for the 2026-12-26 docs/design deep audit.
//
// Nested module on purpose (same isolation as examples/registry): the root
// `moon` commands skip it, so the intentionally broken negative probes here
// can never turn the root verification gates red. Run probes per package:
//   ./run-all.sh            (everything, observed vs expected)
//   moon check --deny-warn -p <probe-package>
name = "entropy-cloud/nop-moonbit-audit-probes"

version = "0.1.0"

preferred_target = "wasm"

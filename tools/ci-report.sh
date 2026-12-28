#!/usr/bin/env bash
# tools/ci-report.sh — repo-root thin wrapper (WI2) delegating to
# nop-compat/tools/ci-report.sh. No validation logic lives here: the five-check
# chain (schema / summary counts / matrix↔registry / not-run vocabulary /
# suiteVersion+suiteDigest cross-check) is owned by the nop-compat tool.
# Arguments pass through unchanged (`--self-test`); the exit code propagates
# verbatim via exec.
#
# Usage:
#   bash tools/ci-report.sh [--self-test]

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec bash "$ROOT/nop-compat/tools/ci-report.sh" "$@"

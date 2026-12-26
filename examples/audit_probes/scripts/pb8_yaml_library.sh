#!/usr/bin/env bash
# PB8 — is there a usable YAML library on mooncakes? (reflection-metadata-codegen.md R-3
# says "YAML 解析无生态库时规范文件采用 JSON 形态"; nop-config / compat §4.4 need YAML.)
#
# Builds a throw-away module, adds moonbit-community/yaml and parses two documents on
# all four backends:
#   1. the reflect-spec sample of reflection-metadata-codegen.md §3.2
#   2. a Nop-config-style document using anchors, merge keys (`<<:`), block scalars,
#      tags, quoted keys and multi-document markers
# Needs the network for the first `moon add` (the registry cache makes reruns offline).
set -u
export PATH="$HOME/.moon/bin:$PATH"

WORK="$(mktemp -d "${TMPDIR:-/tmp}/nop-moonbit-pb8.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/probe"
cat > "$WORK/moon.mod" <<'EOF'
name = "entropy-cloud/yaml-audit-probe"

version = "0.1.0"

preferred_target = "wasm"
EOF
cat > "$WORK/probe/moon.pkg" <<'EOF'
pkgtype(kind: "executable")

import {
  "moonbit-community/yaml" @yaml,
}
EOF
cat > "$WORK/probe/main.mbt" <<'EOF'
///|
fn emit(label : String, src : String) -> Unit {
  let docs = try @yaml.Yaml::load_from_string(src) catch {
    e => {
      println("\{label}: YAML ERROR \{e.to_repr()}")
      return
    }
  }
  println("\{label}: documents=\{docs.length()}")
  for i, d in docs {
    println("\{label}: doc[\{i}]=" + d.to_json().stringify())
  }
}

///|
fn main {
  let spec =
    #|module: iot.device
    #|types:
    #|  DeviceShadow:
    #|    reflect: full
    #|    depth: 1
    #|    props:
    #|      reported: { access: read }
    #|      desired:  { access: read_write }
    #|      version:  { access: read, doc: "乐观锁版本" }
    #|    methods:
    #|      merge_from: { access: call, arity: 1, raises: true }
    #|    annotations:
    #|      - { name: Audited, args: { level: "strict" } }
    #|    constructor:
    #|      fields: [reported, desired]
    #|      inject: [bean:config, VNull]
    #|functions:
    #|  eval_threshold:
    #|    as: THRESHOLD
    #|    namespace: math
    #|    arity: 2
    #|    raises: true
  emit("reflect-spec-sample", spec)
  let anchors =
    #|defaults: &defaults
    #|  adapter: postgres
    #|  port: 5432
    #|development:
    #|  <<: *defaults
    #|  database: dev
  emit("anchors-merge-keys", anchors)
  let scalars =
    #|literal: |
    #|  line1
    #|  line2
    #|folded: >
    #|  folded
    #|  text
  emit("block-scalars", scalars)
  let tags =
    #|typed: !!str 123
    #|"quoted key": yes
    #|switch: on
  emit("tags-quoted-keys-yaml11-words", tags)
  let multi =
    #|first: 1
    #|---
    #|second: 2
  emit("multi-document", multi)
}
EOF

( cd "$WORK" && moon add moonbit-community/yaml@0.0.10 ) >/dev/null 2>&1 || {
  echo "PB8: could not add moonbit-community/yaml (offline?)"; exit 77; }
echo "PB8: dependency $(grep -o 'moonbit-community/yaml@[^"]*' "$WORK/moon.mod")"
for target in wasm wasm-gc js native; do
  echo "--- target $target"
  ( cd "$WORK" && moon run --target "$target" probe ) 2>&1 \
    | sed $'s/\e\\[[0-9;]*m//g' | grep -E '^(reflect|anchors|block|tags|multi)|^Error' \
    || echo "(run failed on $target)"
done

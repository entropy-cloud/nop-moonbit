/// inventory `yml-config` family 全量语料（24 items = src 12 +
/// 构建副本 12（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct YmlConfigCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 ymlconfig_text_0
let ymlconfig_text_0 : String = "# The fail-closed fixture: an uncompilable files glob must not load.\n" +
  "id: demo/bad-glob-ruleset\n" +
  "rules: []\n" +
  "exemptions:\n" +
  "  - rule: demo/whatever\n" +
  "    files: \"[[[unbalanced\"\n" +
  "    reason: \"broken glob on purpose\"\n" +
  ""

///|
///文本常量 ymlconfig_text_1
let ymlconfig_text_1 : String = "# The fail-closed fixture: an exemption without a reason must not load\n" +
  "# (design 09 §4 — an undocumented exemption is a load failure).\n" +
  "id: demo/bad-reason-ruleset\n" +
  "rules: []\n" +
  "exemptions:\n" +
  "  - rule: demo/whatever\n" +
  "    files: \"**/legacy/**\"\n" +
  ""

///|
///文本常量 ymlconfig_text_2
let ymlconfig_text_2 : String = "# The fail-closed fixture: an inline ruleset rule whose id collides with a\n" +
  "# standalone rule file in the same prefix — dual-source drift must not load.\n" +
  "id: demo/dup-ruleset\n" +
  "rules:\n" +
  "  - id: demo/dup-rule\n" +
  "    language: Java\n" +
  "    severity: warning\n" +
  "    message: \"Inline duplicate\"\n" +
  "    rule:\n" +
  "      pattern: \"dupCall()\"\n" +
  ""

///|
///文本常量 ymlconfig_text_3
let ymlconfig_text_3 : String = "# The fail-closed fixture: an exemption whose rule id nothing in the prefix\n" +
  "# declares — the delayed unknown-rule-id validation must reject it even\n" +
  "# though it is the only file (the id set is complete after this one load).\n" +
  "id: demo/orphan-ruleset\n" +
  "rules: []\n" +
  "exemptions:\n" +
  "  - rule: demo/never-declared\n" +
  "    files: \"**/legacy/**\"\n" +
  "    reason: \"points nowhere\"\n" +
  ""

///|
///文本常量 ymlconfig_text_4
let ymlconfig_text_4 : String = "# The ruleset exemption fixture (roadmap item 27 Phase 1): a ruleset with an\n" +
  "# inline rule plus an exemption whose rule id is declared by a STANDALONE rule\n" +
  "# file loaded later in path order — the green case pins the delayed\n" +
  "# unknown-rule-id validation (exempt-target.rule.yml sorts after this file).\n" +
  "id: demo/exempt-ruleset\n" +
  "rules:\n" +
  "  - id: demo/exempt-inline\n" +
  "    language: Java\n" +
  "    severity: warning\n" +
  "    message: \"Inline call flagged\"\n" +
  "    rule:\n" +
  "      pattern: \"inlineCall(\u{24}\u{24}\u{24}ARGS)\"\n" +
  "exemptions:\n" +
  "  - rule: demo/exempt-target\n" +
  "    files: \"**/legacy/**\"\n" +
  "    reason: \"legacy module, refactor planned\"\n" +
  ""

///|
///文本常量 ymlconfig_text_5
let ymlconfig_text_5 : String = "# The transform ruleset fixture (nop-refactor WI3): an inline transform rule\n" +
  "# plus an exemption whose rule id is declared by the standalone rewrite-target\n" +
  "# rule file — the exemption gates the rewrite channel exactly like the fix\n" +
  "# channel (plan 04 adjudication 4).\n" +
  "id: demo/rewrite-ruleset\n" +
  "rules:\n" +
  "  - id: demo/rewrite-inline\n" +
  "    language: Java\n" +
  "    message: \"Rewrite inline call\"\n" +
  "    rule:\n" +
  "      pattern: \"inlineCall(\u{24}\u{24}\u{24}ARGS)\"\n" +
  "    transform:\n" +
  "      description: \"Rewrite inline call to direct call\"\n" +
  "      template: \"directCall(\u{24}\u{24}\u{24}ARGS)\"\n" +
  "exemptions:\n" +
  "  - rule: demo/rewrite-target\n" +
  "    files: \"**/legacy/**\"\n" +
  "    reason: \"legacy module, rewrite planned\"\n" +
  ""

///|
///文本常量 ymlconfig_text_6
let ymlconfig_text_6 : String = "# The transform ruleset fixture (nop-refactor WI3): an inline transform rule\n" +
  "# plus an exemption whose rule id is declared by the standalone rewrite-target\n" +
  "# rule file — the exemption gates the rewrite channel exactly like the fix\n" +
  "# channel (plan 04 adjudication 4).\n" +
  "id: demo/rewrite-ruleset\n" +
  "rules:\n" +
  "  - id: demo/rewrite-inline\n" +
  "    language: Java\n" +
  "    message: \"Rewrite inline call\"\n" +
  "    rule:\n" +
  "      pattern: \"inlineCall(\u{24}\u{24}\u{24}ARGS)\"\n" +
  "    transform:\n" +
  "      description: \"Rewrite inline call to direct call\"\n" +
  "      template: \"directCall(\u{24}\u{24}\u{24}ARGS)\"\n" +
  "exemptions:\n" +
  "  - rule: demo/rewrite-target\n" +
  "    files: \"**/legacy/**\"\n" +
  "    reason: \"legacy module, rewrite planned\"\n" +
  ""

///|
///文本常量 ymlconfig_text_7
let ymlconfig_text_7 : String = "# The conflict fixture (nop-refactor WI7): two transform rules matching the\n" +
  "# same range — the earlier declaration wins the merge, the later one is a\n" +
  "# counted conflict surfaced through the WI5 skipped list.\n" +
  "id: demo/conflict-ruleset\n" +
  "rules:\n" +
  "  - id: demo/rewrite-a\n" +
  "    language: Java\n" +
  "    message: \"first rewrite\"\n" +
  "    rule:\n" +
  "      pattern: \"foo(\u{24}\u{24}\u{24}A)\"\n" +
  "    transform:\n" +
  "      description: \"rewrite to bar\"\n" +
  "      template: \"bar(\u{24}\u{24}\u{24}A)\"\n" +
  "  - id: demo/rewrite-b\n" +
  "    language: Java\n" +
  "    message: \"second rewrite\"\n" +
  "    rule:\n" +
  "      pattern: \"foo(\u{24}\u{24}\u{24}A)\"\n" +
  "    transform:\n" +
  "      description: \"rewrite to baz\"\n" +
  "      template: \"baz(\u{24}\u{24}\u{24}A)\"\n" +
  ""

///|
///文本常量 ymlconfig_text_8
let ymlconfig_text_8 : String = "# The mixed-ruleset load-gate fixture (nop-refactor WI7): a reporting rule\n" +
  "# rides the same prefix as a transform rule — the CLI load gate must reject\n" +
  "# the whole load (a report finding would be silently dropped on the rewrite\n" +
  "# face).\n" +
  "id: demo/mixed-ruleset\n" +
  "rules:\n" +
  "  - id: demo/mixed-report\n" +
  "    language: Java\n" +
  "    severity: warning\n" +
  "    message: \"reporting rule\"\n" +
  "    rule:\n" +
  "      pattern: \"foo(\u{24}\u{24}\u{24}A)\"\n" +
  "  - id: demo/mixed-transform\n" +
  "    language: Java\n" +
  "    message: \"transform rule\"\n" +
  "    rule:\n" +
  "      pattern: \"inlineCall(\u{24}\u{24}\u{24}A)\"\n" +
  "    transform:\n" +
  "      description: \"rewrite\"\n" +
  "      template: \"directCall(\u{24}\u{24}\u{24}A)\"\n" +
  ""

///|
///文本常量 ymlconfig_text_9
let ymlconfig_text_9 : String = "# The guard-rollback fixture (nop-refactor WI7): the rewrite template breaks\n" +
  "# the file's syntax, so the EditPlanApplier re-parse guard rolls the file\n" +
  "# back — preview and apply must both surface ROLLED_BACK and exit 1.\n" +
  "id: demo/rollback-ruleset\n" +
  "rules:\n" +
  "  - id: demo/rewrite-break\n" +
  "    language: Java\n" +
  "    message: \"breaking rewrite\"\n" +
  "    rule:\n" +
  "      pattern: \"foo()\"\n" +
  "    transform:\n" +
  "      description: \"rewrite to a stray identifier\"\n" +
  "      template: \"new\"\n" +
  ""

///|
///文本常量 ymlconfig_text_10
let ymlconfig_text_10 : String = "# The GraphQL e2e ruleset fixture (nop-refactor WI6): an inline transform\n" +
  "# rule plus the ruleset exemption referencing the standalone rewrite-target\n" +
  "# rule — the same semantics the CLI face exercises, through the GraphQL\n" +
  "# contract face.\n" +
  "id: demo/graphql-rewrite-ruleset\n" +
  "rules:\n" +
  "  - id: demo/rewrite-inline\n" +
  "    language: Java\n" +
  "    message: \"Rewrite inline call\"\n" +
  "    rule:\n" +
  "      pattern: \"inlineCall(\u{24}\u{24}\u{24}A)\"\n" +
  "    transform:\n" +
  "      description: \"Rewrite inline call to direct call\"\n" +
  "      template: \"directCall(\u{24}\u{24}\u{24}A)\"\n" +
  "exemptions:\n" +
  "  - rule: demo/rewrite-target\n" +
  "    files: \"**/legacy/**\"\n" +
  "    reason: \"legacy module, rewrite planned\"\n" +
  ""

///|
///文本常量 ymlconfig_text_11
let ymlconfig_text_11 : String = "# The WI8 p0 demo ruleset (plan nop-refactor/08): an exemption-only ruleset\n" +
  "# over the three standalone p0 rules in this prefix — (a) is exempted for\n" +
  "# the legacy tree, which must surface as NonApply(OUT_OF_SCOPE) in the\n" +
  "# payload, never a silent drop.\n" +
  "id: p0/p0-demo\n" +
  "exemptions:\n" +
  "  - rule: p0/println-to-loginfo\n" +
  "    files: \"**/legacy/**\"\n" +
  "    reason: \"legacy module, rewrite planned\"\n" +
  ""

///|
/// `yml-config` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn ymlconfig_corpus_items() -> Array[YmlConfigCorpusItem] {
  [
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-rules-exempt-badglob/demo/bad-glob.ruleset.yml",
      rel_path: "test/lint/cli-rules-exempt-badglob/demo/bad-glob.ruleset.yml",
      sha256: "de05dbc37647d45cc8eb60c42397790dcb3d9827b5f4d382153171eda49af2d5",
      text: ymlconfig_text_0,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-rules-exempt-badreason/demo/bad-reason.ruleset.yml",
      rel_path: "test/lint/cli-rules-exempt-badreason/demo/bad-reason.ruleset.yml",
      sha256: "640fd3f17a9402415d805591683e1907713b18c9aa5757d2056e3a7b0573a9b2",
      text: ymlconfig_text_1,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-rules-exempt-dupid/demo/dup-inline.ruleset.yml",
      rel_path: "test/lint/cli-rules-exempt-dupid/demo/dup-inline.ruleset.yml",
      sha256: "b1b61ce142f2eaa72570aa48f633cfe741f19927ed6a4feebb9c7638fe34dd1b",
      text: ymlconfig_text_2,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-rules-exempt-orphan/demo/orphan.ruleset.yml",
      rel_path: "test/lint/cli-rules-exempt-orphan/demo/orphan.ruleset.yml",
      sha256: "8ef0c2536625c18d71ece227aaae0f54fb5c69de9fde9432c3828c7923e1c706",
      text: ymlconfig_text_3,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-rules-exempt/demo/exempt-print.ruleset.yml",
      rel_path: "test/lint/cli-rules-exempt/demo/exempt-print.ruleset.yml",
      sha256: "587f2f6cada9d25a0af48cd8481966cc1763aa6037da2393de9915463123ea4f",
      text: ymlconfig_text_4,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-rules-transform/demo/rewrite-print.ruleset.yml",
      rel_path: "test/lint/cli-rules-transform/demo/rewrite-print.ruleset.yml",
      sha256: "6b98f88a99d60a09e9fb5a9009e4368653acf09e5c79da47a9de51a33cc14e71",
      text: ymlconfig_text_5,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-core/src/test/resources/_vfs/test/lint/cli-rules-transform/demo/rewrite-print.ruleset.yml",
      rel_path: "test/lint/cli-rules-transform/demo/rewrite-print.ruleset.yml",
      sha256: "6b98f88a99d60a09e9fb5a9009e4368653acf09e5c79da47a9de51a33cc14e71",
      text: ymlconfig_text_6,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-core/src/test/resources/_vfs/test/lint/refactor-cli-conflict/demo/rewrite-conflict.ruleset.yml",
      rel_path: "test/lint/refactor-cli-conflict/demo/rewrite-conflict.ruleset.yml",
      sha256: "03992edb44c6995abe693211ba0bbdc2b069ecee4ee26641861425eef4a0868c",
      text: ymlconfig_text_7,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-core/src/test/resources/_vfs/test/lint/refactor-cli-mixed/demo/mixed.ruleset.yml",
      rel_path: "test/lint/refactor-cli-mixed/demo/mixed.ruleset.yml",
      sha256: "f08b4d801e3b9866114f3957c68d10b0e50802c9c71832fb3e4dce7459d6f7e7",
      text: ymlconfig_text_8,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-core/src/test/resources/_vfs/test/lint/refactor-cli-rollback/demo/rewrite-break.ruleset.yml",
      rel_path: "test/lint/refactor-cli-rollback/demo/rewrite-break.ruleset.yml",
      sha256: "6a2f16b4bd1d14930d7fd9833105d2ae82d50bb9b5d8bfd6004d0c92873b8f57",
      text: ymlconfig_text_9,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/test/resources/_vfs/test/lint/graphql-rewrite/demo/rewrite-rules.ruleset.yml",
      rel_path: "test/lint/graphql-rewrite/demo/rewrite-rules.ruleset.yml",
      sha256: "bab5f293d4db802041e26091c2b1349a2b0427b599f64036dc46659917d41311",
      text: ymlconfig_text_10,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/test/resources/_vfs/test/lint/refactor-p0/p0-demo.ruleset.yml",
      rel_path: "test/lint/refactor-p0/p0-demo.ruleset.yml",
      sha256: "f782fddf66fc961f1b3008a50deee645a5766bd4ed7a5c7626d7425041b1d534",
      text: ymlconfig_text_11,
    },
  ]
}

///|
/// inventory `yml-config` family 全量 item 数（total = src + build）。
pub const EXPECTED_YMLCONFIG_COUNT : Int32 = 24

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_YMLCONFIG_SRC_COUNT : Int32 = 12

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_YMLCONFIG_BUILD_COUNT : Int32 = 12

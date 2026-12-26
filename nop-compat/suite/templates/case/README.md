# nop-compat suite/templates/case/

新 case 空白模板区（模板不计入 active cases）。格式 v1 已由 `docs/roadmaps/nop-compat-suite-roadmap.md` WI2 冻结：

- case 格式规范：`schema/case-1.json`（`nop-compat-case/1`，严格 JSON：UTF-8、无注释、无 JSON5 特性）；suite manifest：`schema/suite-1.json`；报告：`schema/report-1.json`。
- 格式约束以 `docs/architecture/nop-compat-suite.md` §4/§5/§7 为准：ID `<surface>:<feature>#<scenario>` 与目录一一对应；路径相对 case 目录且不逃逸；断言词汇为八类冻结集（`http-status`/`json-pointer-equals`/`exists`/`absent`/`error-code`/`array-length`/`unordered-set-equals`/`numeric-close`）；多步传值只用 JSON Pointer 显式绑定，无模板/表达式。
- 模板实体（case.json + input/expected/checks 占位）由复制手写生成；本 WI 裁决不落模板 case.json 实体，避免与 cases 演进形成双源。校验：`node nop-compat/tools/validate-suite.mjs nop-compat/suite`。

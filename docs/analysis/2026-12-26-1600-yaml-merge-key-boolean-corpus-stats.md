# YAML 合并键与 1.1 布尔用量统计（nop-entropy 语料，PB8 / ISS-0021）

- 日期：2026-12-26（执行计划 `docs/plans/standalone/2026-12-26-1540-compat-architecture-alignment-plan.md` Phase 3）
- 语料：`~/app/nop-entropy`（symlink → `nop-entropy-wt/nop-entropy-master`，只读）
- 语料 HEAD：`26c47f9f7a9eefe71a63fedd6cd2fbb7513c6c0f`（2026-12-26 14:44:11 +0800，"docs(roadmap): cost-aware routing C1 -> planned"）
- 探针事实（PB8，`examples/audit_probes/scripts/pb8_yaml_library.sh`）：`moonbit-community/yaml@0.0.10` 不处理 `<<:` 合并键（落成普通键 `"<<"`）；`yes`/`on` 按 YAML 1.2 解析为字符串（Java 侧 snakeyaml 按 YAML 1.1 解析为布尔）。

## 命令与口径

排除目录：`_tmp`、`_dump`、`target`、`node_modules`、`.git`（grep `--exclude-dir`）。文件范围：`*.yaml`、`*.yml`。语料内符合条件的 yaml/yml 文件共 **1968** 个（`find -L ~/app/nop-entropy/ \( -name '*.yaml' -o -name '*.yml' \)` 排除后计数；grep 需带尾斜杠 `$C/` 才跟随 symlink 根目录下钻）。

1. 合并键：`grep -rc --include='*.yaml' --include='*.yml' --exclude-dir=_tmp --exclude-dir=_dump --exclude-dir=target --exclude-dir=node_modules --exclude-dir=.git '<<:' ~/app/nop-entropy/`
2. YAML 1.1 布尔（行尾锚定裸值）：`grep -rEc --include='*.yaml' --include='*.yml' --exclude-dir=_tmp --exclude-dir=_dump --exclude-dir=target --exclude-dir=node_modules --exclude-dir=.git ':[[:space:]]*(yes|no|on|off)[[:space:]]*$' ~/app/nop-entropy/`

## 结果

- **`<<:` 合并键：0 次**（逐目录计数全部为 0，无命中文件）。
- **裸 `yes`/`no`/`on`/`off` 值：0 行**（逐目录计数全部为 0）。人工剔除口径复核：宽匹配 `:[[:space:]]*["']?(yes|no|on|off)`（含引号包裹与子串）的命中均为注释行或以 `nop`/`nop-test`/`none` 等词开头的子串误命中（如 `username: nop`、`value: none`），无一为真正的 YAML 1.1 布尔取值；行尾锚定口径下零残留。

## 结论（登记进 scope §4.4）

合并键与 YAML 1.1 布尔在上游 Nop 配置语料（固定 HEAD `26c47f9f`）中**零实际使用** → 按 watch-only 登记，不阻塞 `nop-config`（kernel roadmap WI22）开工；若后续语料演进出现实际使用或声明需要支持含合并键/1.1 布尔的部署配置，重开事件为"corpus accessible / nop-config WI22 start"（见计划 `## Deferred But Adjudicated`）。

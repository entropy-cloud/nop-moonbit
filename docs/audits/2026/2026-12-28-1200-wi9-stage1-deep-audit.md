# 2026-12-28-1200-wi9-stage1-deep-audit — 阶段 1 独立深度审核（M1 八 module：契约保真 / Value-error 谱系 / 跨模块接口 / 测试真实性与后端矩阵，480bcb2）

- Auditor: wi9-deep-auditor（冷启动独立；非本 roadmap 任一 executor / plan-reviewer / reverifier / closure-auditor（wi1kr–wi8kr 全体 actor），非 lead）
- Date: 2026-12-28（Asia/Shanghai）
- Audited object: nop-kernel-runtime WI1–WI8 交付的 8 个 module——`modules/{nop-serialization,nop-vfs,nop-cache,nop-dataset,nop-graph,nop-jpath,nop-validate,nop-security}`（HEAD `480bcb2`，工作树零代码改动，仅本报告与审计临时日志 `_tmp/wi9-*.log`）
- Basis: `docs/architecture/nop-moonbit-module-map.md` §6.1/§6.2、`docs/roadmaps/nop-kernel-runtime-roadmap.md` WI1–WI8、各 module `README.mbt.md`/包 README/INV 注记、`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` 等契约来源、`docs/age-guides/audit-execution.md`、AGENTS.md
- 方法：`export PATH="$HOME/.moon/bin:$PATH"`；`NOP_PG_LIVE_TESTS` 全程 unset；全部门禁与计数为本次实跑（非引用回执）
- 本报告为冻结记录；disposition 状态只活在各 finding 的 carrier，不回写本报告。

## Verdict

**pass-with-findings** — 零 P0、零 P1、零 P2；P3 ×1，显式 carrier（WI10）。按 audit guide 门槛（无 P0、无未裁决 P1 即 pass；P3 可记录）不阻塞 WI9 accept。

全量门禁独立复跑全绿且计数与 roadmap/回执口径逐位一致（§Provenance）；owner-doc 契约保真抽样全部核实（含对上游 worktree 的只读机械对账）；Value/error 单一谱系成立；8 个 module 测试均为实质断言，无 vacuous test。

## 逐维度审计结论（①–⑤）

### ① Owner-doc 契约保真（module map §6.1/§6.2 行 ↔ README/API 面/上游探针）

- **行职责 ↔ 交付面对账**：8 行的「职责（可移植核心）」与各 module 包布局/API 面一一对应，module map 状态列的包数/测试数/INV 编号与实际逐位一致（计数机械核验见 §Provenance 表）。
- **抽样保真对账（上游 worktree 只读探针，文件实存 + 关键语义机械比对）**：
  - `nop-serialization` codec 谱系 = 裁决 (b) 包装扩展：`src/json` 不重定义 `Value::to_json`/`value_from_json`，转发 nop-core 边界，且有「包装谱系一致：本包转发与 nop-core 直调恒等」测试钉死（`json.mbt:270`）；INV-S3 宽松绑定开关在动态 `Value` 层的投影（重复键 strict/lenient）在包内注释与 README 均显式披露映射理由（动态吸收无「未知属性」概念）——诚实降级，非静默改义。INV-S2 多态标签为编译期注册表 + 穷尽 `match` 编译期拦截，对齐 Jackson `@JsonTypeInfo` 语义面。
  - `nop-vfs` tenant/delta 层：`DeltaResourceStore` app→product→platform 逐层先命中先返回（INV-R2，7 个测试含层序胜出/未命中层不干扰/base 透传/租户前缀敏感）；租户隔离 = 显式 `/tenant:<id>/` 前缀组合（INV-R3），Java ThreadLocal 形态降级在 README 保真/降级表显式声明。
  - `nop-cache` TieredCache：近层优先调用序以探针缓存钉定、miss-promotion 回填 L1、write-through 两层（`tiered_test.mbt` 7 个测试）；null-not-write：`compute_if_absent` loader 返回 None 两层不写 + 测试断言「None 两层不写」，与负缓存 `Cache[K, Option[V]]` 文档模式的边界（裁决②）在 contract 包 README 在案。
  - `nop-dataset` pinned agg 语义：agg 包为**声明式本地扩展**（上游 65 文件零聚合/排序契约的声明经本审只读 `ls` 旁证：探针根实存且为流式 ResultSet 面）；`AVG_SCALE=4` 固定、跨型 `IncomparableColumns`、`VNull` 跳过/空集 None、group_by 首现序、sort 稳定性均有测试逐条钉定（`agg_test.mbt` 14 个）。
  - `nop-graph` PageRank：**机械比对上游 `PageRank.java`**——`DAMPING_FACTOR = 0.85`（:16）、`CONVERGENCE_THRESHOLD = 1e-6` 声明未用（上游 grep 无使用/提前退出），MoonBit 侧固定 iterations 无收敛检查 + 悬挂重分配公式逐式一致 + 出度一次预计算；手算近似测试（1 轮四值 + 质量守恒 + 对称双环稳定值）为实质数值断言。
  - `nop-jpath` colon-slice 语法：`[i]`/`[i:j]`/`[i:]`/`[-i:-j]` 在 parser 注记钉定并有语法面测试；`..*`/`.[]`/裸 `[a]`/`[:-n]` 类钉定偏差在包 README/module map 双处声明。
  - `nop-validate` ValidationError + collector：`ValidationError{code,message,path}` 结构化（INV-V1）；collect-all 缺省 / fail_fast 显式开关 + ErrCtx 同形桥接（`@core_error.classify` 归 Other 互通）有专项测试（含桥接互通/嵌套路径/require_value）。
  - `nop-security` 教义红线：`grep -rniE "sha|rsa|md5|encrypt|aes|ecdsa"` 全 src 零实现命中（仅白名单常量名与测试字段名）；`SignatureVerifier.verify` 为注入原语 trait 注释明文「零自有密码学」；README §教义红线 + 保真/降级表（RSA/BouncyCastle/keystore 全 ⬇ 宿主）——红线成立。
- 上游探针根实存核验：`nop-kernel/nop-dataset`、`nop-graph/nop-graph-core`、`nop-kernel/nop-jpath/JsonPathParser.java`、`nop-core-framework/nop-security`（key/rsa/utils/SecurityConstants.java）均在 `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 实存；README 逐文件出处抽查命中。

### ② Value / error 谱系

- **Value 单一出口**：serialization/json/poly/xml/yaml/record、cache contract（`[String, Value]` 契约实例 + local/tiered 泛型实现）、dataset meta/row/dataset/agg、jpath api/exec、validate error/rules/schema 全部以 `entropy-cloud/nop-core/value` 的 `Value` 为动态值出口，无第二值模型。
- **error 风格**：各域 suberror（`JsonCodecError`/`YamlUnsupported`/`VfsError`/`CacheError`/`DataSetError`/`GraphError`/`JPathError`/`SigError`/`ValidateError`）统一「显式分类、可 `match` 判别、`raise` 受检传播」；裸 suberror（vfs 不引 ErrCtx）与 ErrCtx 同形桥接（validate）均为已披露裁决面，非漂移。唯一未消费 nop-core 的 `nop-security`（String/字节面纯编排）为 README 显式披露的声明性依赖（见 F-1）。**谱系成立，无第二错误模型。**

### ③ 跨模块接口 / 依赖边

- `moon.pkg` 实际 import 边逐包核对：serialization 五包 → nop-core/value（json/record 另 @cjson）；jpath segment（零依赖）→ exec → api，全走 nop-core/value；graph core（零依赖）← algo/path；security cert（零依赖）← keys ← sig；vfs path（零依赖）← store/delta/tenant/vfs；dataset meta → row → dataset/agg；cache contract → local/tiered（tiered 测试 @local）；validate error → rules → schema，error 桥接 `@core_error`。**与 module map §6 规划依赖一致（graph 零依赖、security 按 §6.2 规划声明 nop-core），无意外耦合、无环。**
- `moon.mod` 声明 import 与包级消费的一致性：serialization/cache/dataset/validate 的 nop-core 为真实消费；vfs/security 声明未消费、jpath 的 serialization 为声明未消费——其中两处已披露、一处披露口径不一致（F-1，P3）。

### ④ 测试 / 验证真实性

- 门禁全实跑（§Provenance）：`moon check --deny-warn`（145 tasks）、`--target all`、`moon fmt --check`、`moon test --target all` 全 exit 0；age-docs 三门（references/timeliness/garbled --blocking）全 exit 0。
- 成员级计数：8 module 按**包级 `-p` 过滤逐包求和**，与 module map 状态列逐位一致（serialization 35 / vfs 24 / cache 26 / dataset 41 / graph 24 / jpath 36 / validate 27 / security 19）。注：模块级 `-p entropy-cloud/nop-<m>` 过滤会跑出比成员更宽的集合（如 vfs 123）——moon 过滤语义按依赖闭包扩展，非成员缺陷；后续回执引用成员计数应以包级求和或全树计数为准。
- 断言实质抽样（4+ 文件逐行读）：graph `algo_test.mbt` PageRank 手算数值 + 守恒 + 固定循环语义判别；jpath `segment_test.mbt` 语法负例带位置 + 降级面显式 PUnsupported；serialization `json.mbt` 100 组往返恒等 + Int64>2^32 精度 + 重复键 strict/lenient 双向 + 谱系恒等；cache `tiered_test.mbt` 探针调用序 + promotion + 双 miss 单次 loader + 重入错误。dataset `row_test.mbt`/`agg_test.mbt`、validate `error_test.mbt` 同为实质断言。**未发现 vacuous test（无恒真断言、无只测不抛、无空测试体）。**
- unsupported 基线：wasm-gc 4（examples/concurrency + examples/prototypes/porting_verify/concurrency_tx 的 async 测试）、native 2——**全部在 `examples/`，与本审 8 module 无关**，8 module 内零 unsupported。

### ⑤ 后端矩阵

- 四后端全绿：wasm 783/783、wasm-gc 740+4 unsupported、js 746/746、native 786+2 unsupported——与 lead 给定基线逐位一致；`moon check --deny-warn --target all` exit 0。纯算法 module 四后端承诺成立；宿主/async 面全部切分在降级声明或 examples，未混入四后端面。

## Findings

### F-1 · P3 · 声明未消费 module import 的披露口径在三 module 间不一致（nop-vfs 未披露零包级消费）

- **Anchor**: `modules/nop-vfs/moon.mod`（`import { "entropy-cloud/nop-core@0.1.0" }`，包级 `moon.pkg` 零 nop-core import、src 零 `@core` 引用）+ `modules/nop-vfs/README.mbt.md`「依赖方向」段（「module 显式 `import entropy-cloud/nop-core@0.1.0`（module map §6.1 dep）」——未注明三包零消费）；对照 `modules/nop-security/README.mbt.md`（「nop-core 为 moon.mod 声明依赖（本期三包未消费其面，保留 module 图谱一致性）」）与 `modules/nop-jpath/README.mbt.md`（「`nop-serialization` 为 module map 声明的伴生依赖，moon.mod 双 import 保行一致」）
- **Evidence**: `grep -rn "nop-core" nop-vfs/src` 仅命中一条注释（「nop-core error 域规范：…」风格性引用，无 import/调用）；`cat nop-vfs/src/*/moon.pkg` 五包 import 全部为模块内包，无 nop-core。
- **Why this level**: 依赖边名义上与 module map §6.1 规划一致（声明 import 保行一致本身是合法策略，security/jpath 已如此披露），无行为影响、无假依赖引入的风险面（`moon check --deny-warn` 无未用 import 告警）；纯文档口径一致性问题（后续 WI26 依赖对账时 vfs 行「声明=消费」的表述会被误读）→ P3。
- **Why-new**: WI1–WI8 各自独立交付，跨 module 的「声明未消费」披露口径无统一检查面；本审首次做三 module 横向对比。
- **Carrier**: WI10（`nop-vfs/README.mbt.md` 依赖方向段补一句与 security/jpath 同形的零消费披露；三 module 口径统一为「声明依赖 + 本期包级零消费（保留图谱一致性）」或按 WI26 对账结论真实消费/移除）
- Disposition: → WI10

## Provenance（who / when / how）

- **Who**: wi9-deep-auditor，冷启动独立深度审核（本会话首次读取被审对象；异于 wi1kr–wi8kr 全体 actor 与 lead）。
- **When**: 2026-12-28 05:26–05:4x（Asia/Shanghai），审计 HEAD `480bcb2`，工作树零代码改动；上游 worktree `/Volumes/data2/app/nop-entropy-wt/nop-entropy-master` 只读（ls/grep 只操作）。
- **How — 独立复跑**（全部本机实跑，`NOP_PG_LIVE_TESTS` unset）：

| Gate | Command | Exit | Evidence |
| --- | --- | --- | --- |
| typecheck | `moon check --deny-warn` | 0 | 145 tasks（`_tmp/wi9-audit-gates1.log`） |
| 全后端 typecheck | `moon check --deny-warn --target all` | 0 | 同上 |
| format | `moon fmt --check` | 0 | 同上 |
| 全量测试 | `moon test --target all` | 0 | wasm 783/783；wasm-gc 740+4 unsupported；js 746/746；native 786+2 unsupported（`_tmp/wi9-audit-test-all.log`） |
| 成员级计数 | `moon test --target wasm -p entropy-cloud/<m>/<pkg>` 逐包 | 0 | serialization 35 / vfs 24 / cache 26 / dataset 41 / graph 24 / jpath 36 / validate 27 / security 19（逐包和，与 module map 状态列一致） |
| age-docs 三门 | `node tools/check-doc-references.mjs` / `check-doc-timeliness.mjs` / `check-docs-garbled.mjs --blocking` | 0/0/0 | 167 active docs；64 docs 无 timeliness findings；garbled 无 blocking finding |

- 与基线对账：四后端计数与 lead 交给本审的期望值（wasm 783 / wasm-gc 740+4 / js 746 / native 786+2）逐位一致；8 module 内零 unsupported（4+2 个 unsupported 全部位于 `examples/` 的 async 测试，wasm-gc verbose 输出逐条定位）。
- 抽样保真对账方法：上游 Java 只读 grep/机械比对（PageRank 常量与公式、探针文件实存）+ MoonBit 侧实现/测试逐行读；未运行任何上游 Java。

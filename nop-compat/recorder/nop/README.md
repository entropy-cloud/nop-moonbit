# nop-compat incubation Nop reference recorder（record/verify 操作手册）

本目录是 `nop-compat` 孵化期的**临时 Nop 参考 record/verify 工具**（WI4；owner：`docs/architecture/nop-compat-suite.md` §2/§5/§6/§7）。它在固定 Nop checkout/commit、命令与时钟源下：

- `record.mjs`（record 模式）：读取已注册 case 的 `input/`，驱动固定 Nop 参考（`--driver http|cli`），候选 expected + `record-meta.json` 写入**暂存目录** `staging/<safe-case-id>/`（`staging/` 已 gitignore），**绝不写 active `suite/cases/.../expected/`**。
- `verify.mjs`（verify 模式，**只读**）：对 suite 注册清单中每个 case，以该 surface 固定路由的 driver 通道跑 Nop 基线，按与 WI3 MoonBit runner 相同的 comparator/assertion 语义核对 active expected，输出 `nop-compat-report/1` 统一状态报告（`pass|fail|not-run|error`；聚合优先级 fail > error > not-run > pass；not-run 必带 reason，not-run/error 不计通过）。

## 用法

```bash
# record（单 case；候选写 staging，不动 suite）
node nop-compat/recorder/nop/record.mjs \
  --suite nop-compat/suite \
  --case dsl:xdef#extends-basic \
  --driver cli \
  --out nop-compat/recorder/nop/staging

node nop-compat/recorder/nop/record.mjs \
  --suite nop-compat/suite \
  --case graphql:Query#introspection-auth-gate \
  --driver http --base-url http://127.0.0.1:8080 \
  --out nop-compat/recorder/nop/staging

# verify（全量注册 case；只读；报告落盘）
node nop-compat/recorder/nop/verify.mjs \
  --suite nop-compat/suite \
  --report nop-compat/reports/baseline-wi18.json
```

默认值（均可覆盖）：`--nop-dir /Volumes/data2/app/nop-entropy-wt/nop-entropy-master`（固定参考 checkout；Nop commit 由 `git -C <nop-dir> rev-parse HEAD` 写入 record-meta）、`--base-url http://127.0.0.1:8080`。driver 路由按 surface 固定：`dsl → cli`、`graphql → http`、`http → http`（/r/、/p/ 面）、`rpc → http`（/jsonrpc 面）、`config → config`（WI11：boot 脚本 + 探活/签名，驱动自管 boot 生命周期）；其余 surface 尚无孵化 driver，verify 报 `error`。verify 另行校验 `suite.json` 的 `suiteDigest`（与 `nop-compat/tools/validate-suite.mjs` 同一冻结算法的 duplicate-of-verified-sync 实现），失配即 exit 1；verify 还消费 staging record-meta 的 cli oracle pin（H-4）：当前 resolve 的 cli jar 与 `meta.cliJar`（path+sha256）不一致 → 该 case 报 `error`（oracle 不可信），绝不静默继续；pre-WI8 无 pin 的 meta 不强制（无从核对），录制后不 rebuild cli jar，否则重录。

Exit code 对照（record.mjs vs verify.mjs，各自内部一致；F-5 注记）：

| 错误轴 | record.mjs | verify.mjs |
| --- | --- | --- |
| 用法错误（参数/ case id 形态/registry 未注册/suite 目录不存在） | exit 1 | exit 2 |
| 前提缺失（server 未 boot、cli jar 不在、Nop commit 不可读——not-run） | exit 2（候选未产出） | exit 1（报告 summary 计 not-run/error） |
| 语料/内容结果（comparator fail、case 判 fail/error/not-run、suiteDigest 失配） | exit 1（record 失败） | exit 1（`0` 仅当 summary `pass`） |
| 全部成功 | exit 0（候选已写 staging） | exit 0（summary `pass`） |

## Driver 通道

- **cli**（`driver-cli.mjs`）：把 case 输入逐字节复制进 Nop 仓 gitignored 工作区 `<nop-dir>/_tmp/nop-compat-record/<safe-case-id>/`（保留 case 相对路径），在 `<nop-dir>` 下执行 `java -jar nop-kernel/nop-kernel-cli/target/nop-kernel-cli-*.jar validate <work-rel-paths> [-v]`，运行后清理工作区。结构化输出只取确定性结果面：`{exitCode, files:[{file,status}...], summary}`——`file` 归一为 case 相对路径（剥工作区前缀），`status` 为命令逐文件打印的 `[OK]`/`[FAIL]`/`[ERROR]`，`summary` 为 `Validation completed:` 行；日志时间戳等易变输出不入 expected。`/nop/schema/*.xdef` 经 jar 内置 classpath VFS 解析，case 输入不遮蔽。
- **http**（`driver-http.mjs`）：按 §4 通用请求信封（`method`/`path`/可选 `headers`/`query`/`body`，读 `input/request.json` 或 `input.entry`）向已 boot 的固定 server 发请求；响应输出为通用响应信封 `{status, headers, body}`，headers 只保留 `content-type`（其余传输头非兼容面）；body 按 content-type JSON 解析。`params.bearer`（可由前一步 declarative bindings 绑定登录 token）注入 `Authorization: Bearer`——无任何文件模板/表达式。WI9 起支持 case.json 可选 `profile.login`（默认 `/r/LoginApi__login`、principalId/principalSecret、固定 %dev 种子 nop/123 + loginType 1，tokenPointer `/data/accessToken`）：record/verify 每 case 运行时登录一次，token 只在内存 context 中传给 driver 注入 bearer，绝不写入 case.json/expected/record-meta；信封自带 Authorization 头时以信封为准。可选 `profile.excludePointers`（RFC 6901 指针数组）在比较前从 expected 与 actual 双侧剔除（missing-after-exclusion 相等）；全文档指针 `""` 双侧口径一致——剔除整个文档、解析为 JSON null（WI16 F-3 与 MoonBit runner `compare.mbt` 对齐，绝不产生 JS undefined），双侧同时全文档剔除即相等。record 模式在候选写出前同样剔除，易变值（accessToken/exp、boot 时刻时间戳）因此不进入 expected。
- **config**（`driver-config.mjs`，WI11）：config surface 的可观察行为由「以声明覆盖组 boot 固定 Nop 参考 + 探活/签名」产生，driver 自管 boot 生命周期（record 每次单 case 自管 boot/stop；verify 按组分批）。case.json 可选 `profile.config` 声明 `{group（必填）, sysProps?, env?, bootOutcome?}`（契约 drivers/config/bootstrap.md §b）；boot 命令 = `JAVA_TOOL_OPTIONS="-Dnop.web.render-mode=flux <sysProps 各 -Dk=v>"` + env 覆盖 + nop-ib dev launcher（`<home>/nop-ib/bin/ib-run-dev nop-auth/nop-auth-app "" --framework quarkus --profile dev --port 8080 --start`，cwd=Nop checkout；e2e-server.sh 会覆盖 JAVA_TOOL_OPTIONS、无法携带覆盖组——WI11 实测约束）。**分批 boot 语义**：相同 `group` 的 case 必须声明完全相同的 config 块，每组恰好一次 boot；verify 先跑全部非 config case（操作员默认 boot 的 server），再按组名排序逐组 boot→逐 case verify→stop；全 pass 口径 = 各组批次各自 pass。step 词汇：`config.probe`（§4 http 信封探活请求，响应信封/断言词汇同 http 驱动）、`config.boot`（`bootOutcome:"boot-fail"` 组：boot 不就绪后输出确定性签名 `{boot:"boot-fail", ready:false, errorCodes:[...]}`，errorCodes = boot 日志最后一个 `Picked up JAVA_TOOL_OPTIONS` 段内 `errorCode=<token>` 去重列表——日志时间戳/堆栈不入快照）。
- comparator/assertion 语义在 `compare.mjs` 中按 WI3 runner 语义 duplicate-of-verified-sync 复刻（`recorder.test.mjs` 与 `runner_tests.mbt` 同题正负例对齐）：`json-normalized`（键序无关/数组有序/null≠缺失≠""≠[]/无隐式转换/数字源词面精确有理数）、`text-exact`；断言子集为六个结构型（http-status、json-pointer-equals、exists、absent、error-code、array-length），两个容差型（numeric-close、unordered-set-equals）与 `bytes-exact` 在本工具中判 not-evaluable（不静默放宽）。

## 可复制的 record → 审核 → 锁定流程（owner §6）

1. **record**：按上面用法对目标 case 跑 `record.mjs`（driver 按 surface 固定；前提：Nop 参考环境就绪——cli 通道需 `nop-kernel-cli` jar 已构建，http 通道需按 case manifest 记录的命令 boot server）。候选落在 `nop-compat/recorder/nop/staging/<safe-case-id>/expected/`，同目录 `record-meta.json` 记 Nop commit、**录制时 `suiteDigest`、每个 input 文件的 `{path, sha256}` pin（H-3）**、cli 通道的 **`cliJar {path, sha256}` oracle pin（H-4）**、命令行、endpoint、`timestampSource: fixed`。审核第一步即机械对照：`meta.suiteDigest` == 当前 suite digest、`meta.inputs` sha256 == 当前 input 文件——任一失配即 stale 候选，重录。`<safe-case-id>` 由 `core.mjs safeCaseDirName` 生成：单射可逆百分号编码（`%`→`%25`、`:`→`%3A`、`#`→`%23`；不用 `:` 字面量，Nop VFS 拒绝含 `:` 的资源路径），`decodeSafeCaseDirName` 可还原。
2. **语义审核（人工/独立）**：审阅候选 expected——①对照原始输出形态（cli 通道可重跑命令抽查；http 通道可重放请求）；②确认无时间戳/会话 ID/环境路径等易变数据混入（`record-summary.txt` 有检查单）；③确认 case 的声明式断言仍钉住业务语义（防快照漂移）。审核结论记入 `docs/logs/` 当日日志。
3. **拷入 active expected**：审核通过后将 `staging/<safe-case-id>/expected/` 拷入 `nop-compat/suite/cases/<surface>/<feature>/<scenario>/expected/`，补齐/复核 `case.json` 断言与 `checks/` 说明；**禁止静默重录掩盖回归**。
4. **提交摘要 + bump**：跑 `node nop-compat/tools/validate-suite.mjs nop-compat/suite --digest` 重算并写入 `suite.json` 的 `suiteDigest`；新增/变更 active case 或语义需按 owner §7 bump `suiteVersion`，并在 `docs/logs/` 记录相对上一版的 case/契约差异（版本、digest、case 清单）。
5. **复跑 verify**：`node nop-compat/recorder/nop/verify.mjs --suite nop-compat/suite --report nop-compat/reports/baseline-wi18.json` 全 pass 后，套件回到基线态。重钉基线报告是 **committed artifact**（owner doc §3.3）：逐 case 状态 + summary + `pinnedCommit`（Nop HEAD）+ `suiteDigest`（钉定时刻冻结值）+ `mtime` 一并入库；`/tmp` 一次性报告不再是任何基线声明的证据载体。

## 自测与边界

- 自测：`node --test nop-compat/recorder/nop/recorder.test.mjs`（mock driver：record 只写 staging、verify 全程只读、报告聚合、§4 信封形态、comparator/断言语义 sync、cli 输出解析）。
- 本工具是 Nop 参考 oracle 工具，不是端口 runner；MoonBit/其他端口禁止 record，只 verify。迁移到 `nop-entropy` 后由 `nop-compat-nop` 接管，本目录孵化逻辑随迁移归档/移除。

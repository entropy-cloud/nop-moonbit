# drivers/dsl/api-model.md — API/BizModel 模型 DSL 契约（validate 通道 + 操作面投影降级口径）

## §a 职责与外部边界

本 driver 覆盖 Nop API/BizModel 模型文件的外部可见行为。范围说明（WI11 实测）：上游 nop-auth 无 `.api` 文件；BizModel 以 `*.xbiz`（`x:schema=/nop/schema/biz/xbiz.xdef`，`x:extends=_<Entity>.xbiz` 同目录基文件 + gen-extends/post-extends 机制）承载自定义动作（如 `NopAuthUser.xbiz` 的 `active_findPage`，经 `bo:DoFindPage` 注入 status=ACTIVE 过滤）。两个断言口径分开：

1. **DSL 加载/校验口径（surface=dsl，cli 通道）**：**WI11 实测不可达** —— `nop-kernel-cli validate` 对 `xbiz` 文件类型报 `nop.err.core.component.unknown-model-file-type`（xbiz 模型类型未在 kernel-cli classpath 注册；与 orm.xml 同批三文件全 `[FAIL]`，Nop commit `fbfa9a25aa06`）。显式降级分支同 drivers/dsl/orm.md §a：cli 通道不落 xbiz 校验 case。

**WI4 通道裁决（2026-12-30，Phase 2 已冻结）**：2026-12-30 复测（oracle jar，最小形态 `xbiz` 样例）复现 `[FAIL]` + `nop.err.core.component.unknown-model-file-type`（`fileType=xbiz`）。采纳裁决两项：**(1) 首批 case 形态 = channel-gap 冻结形态**（orm/xbiz 同批先例，显式标注 channel-gap），`[OK]` validate 形态同样阻塞于 kernel-cli xbiz 模型类型注册的人类批准（同 ISS-0054 + WI4 计划占位点）；**(2) 不新建独立 `dsl:xbiz` 契约**——xbiz 的外部可见面已由本契约完整承载（cli 通道 channel-gap 形态 + graphql/http 投影 case，WI11 两例已落地），独立契约会形成双源重复；roadmap 的 `dsl:xbiz` 需求单逐项落 **本契约名下**的 case（Phase 2，channel-gap 冻结 validate 形态 + 既有投影形态按需求单逐项对账），唯一 carrier = 本契约 + parity-wi4 计划，不静默遗漏。**首批 case（Phase 2 落地）**：`dsl:api-model#xbiz-minimal-cli-gap`（最小 `xbiz` 样例 `[FAIL]` + `unknown-model-file-type`，channel-gap 冻结；即 `dsl:xbiz` 需求单 cli 校验口径项的 api-model 名下 carrier）——模型语义/操作面口径由 WI11 既有投影两例（graphql + http）承载（见 §b）。
2. **操作面投影口径（http 通道 + dev/H2 boot）**：xbiz 模型定义的动作经运行中的 Nop server 投影到 GraphQL 面与 REST `/r/` 面。投影 case 按真实外部界面注册（graphql surface 走 drivers/graphql/Query.md 契约、http surface 走 drivers/http/REST.md 契约），断言对象 = xbiz 模型驱动的可观察行为（自定义动作存在性、动作语义如 ACTIVE 过滤），两类界面各自落 case、断言口径分开。

## §b action 词汇与 step input/expected 形态

- `xbiz.validate`（cli 通道，**当前不可达**）：形态沿 `xdef.validate`（drivers/dsl/xdef.md §b）；`xbiz` 输入当前确定性输出为 `[FAIL]` + `unknown-model-file-type`（已落 `dsl:api-model#xbiz-minimal-cli-gap` case）。词汇位保留以备 xbiz 类型注册后的 `[OK]` 形态。
- **投影 case（graphql / http surface）**：graphql 走 `graphql.request`（§4 信封，响应信封 comparator `json-normalized`）；REST 走 `http.request`。WI11 落地两例：`graphql:Query#xbiz-active-findpage`（认证态 `NopAuthUser__active_findPage` → total=1、items[0].status=1 —— xbiz 自定义动作 + ACTIVE 过滤语义）、`http:REST#xbiz-active-findpage`（认证态 POST `/r/NopAuthUser__active_findPage` → data.total=1；`items/0/id`、`items/0/userId` 为 per-boot 随机 UUID 主键，按 WI9 excludePointers 机制双侧剔除）。

## §c 断言/codeChecks 适用面

- `xbiz.validate` 通道：同 xdef.md §c。
- 投影 case：沿各自外部界面契约（graphql/Query.md、http/REST.md §c）。REST 例的稳定语义由断言钉住（total=1、status=0 信封），excludePointers 剔除域外的差异仍 fail。

## §d requires/not-run 口径

- `xbiz.validate`：同 xdef.md §d；xbiz 类型未注册时 `[FAIL]` 是正常快照对照。
- 投影 case 前提：dev/H2 boot + 认证态（profile.login）；server 不可达 → `not-run(host-unavailable)`；MoonBit 端无 BizModel 能力 → `not-run(missing-capability)`。

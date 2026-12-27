# drivers/storage/entity-storage.md — 实体持久化外部契约（/r/ 数据面）

## §a 职责与外部边界

本 driver 覆盖 Nop 平台实体数据面的外部可见持久化行为：经 `/r/{BizObj__op}`（生成 CRUD + 权限检查）对真实内置实体（本批：`NopAuthUser`，%dev 种子库）执行**单 case 内有序步骤**的 create→get→update→delete 序列与约束/校验拒绝形态（唯一键、非空属性、字典项越界、密码策略）。所有写入通过平台公开 REST 信封，不触及 ORM 内部类/DAO API；`expected` 用确定性投影 + `profile.excludePointers` 排除口径表达（同 drivers/http/REST.md 语义，storage 面复用该 http 驱动通道与信封格式）。

**通道实测（WI12，Nop commit `799ecd1e4fc9`，dev/H2 boot @8080，nop/123 写权限实测放行）**：
- 可写面实测：`POST /r/NopAuthUser__save`（body `{"data":{...}}`）200 返回含服务端生成 `id`/`openId`/`createTime`/`updateTime` 的完整实体投影；`__get?id=`（query 参数）按 id 取行；`__update`（body `{"data":{"id":...}}`）version 0→1；`__delete?id=` 返回 `{"data":true,"status":0}`；删除后 `__get` 500 `nop.err.dao.unknown-entity`。
- 约束拒绝（确定性错误码）：重复唯一键 → `nop.err.biz.entity-with-same-key-already-exists`；非空属性缺失（nickName）→ `nop.err.orm.mandatory-prop-is-null`；字典项越界（gender=99）→ `nop.err.biz.invalid-dict-option`；密码策略 → `nop.err.auth.password-contains-too-few-special-char`。
- 查询过滤面：`/r/ findPage` 的 `filter` TreeBean 在本 build 上**不可用作确定性单行投影**（bare `name/op/value` 形态报 `nop.err.core.filter.op-is-null`；`$type:"and"` 形态被静默忽略）——如实登记，本契约的"query"步骤用按 id 取行表达，不用过滤分页。
- 服务端 Excel 导入/导出（NopDynModuleBizModel importExcel/exportExcel）在 dev/H2 auth-only boot 上不可达（`NopDynModule` 未注册为 biz 对象，`nop.err.biz.unknown-biz-obj-name`）——登记为该 boot 拓扑的事实，不落 case。
- 写序列安全口径：内存 H2 每 boot 重新播种，boot 之间隔离；**同一 boot 上一次 verify 运行 = 每个 case 恰好执行一次**（写 case 的 create 行在 case 序列内清理），重复 verify 需重新 boot。

## §b action 词汇与 step input/expected 形态

- `http.request`：与 drivers/http/REST.md §b 完全同形（通用请求/响应信封、`profile.login` 运行时登录绑定、`content-type` 之外的 header 不留存）。storage 面新增**有序步骤绑定语义**（owner §4 的 declarative bindings）：
  - step 可声明 `bindings: { <key>: { "step": "<严格更早的 step id>", "pointer": "<RFC 6901 JSON Pointer>" } }`；recorder/runner 在执行该 step 前从被引用 step 的输出按 pointer 抽取值、合并进本 step 的 `input.params`（仅内存传递，无文件模板/表达式）。
  - http 通道消费的 bound params 形态：`query.<name>`（合并进请求 URL 查询串）、`body.<dotted.path>`（合并进请求 JSON body 的对应路径，中间对象自动创建）、`bearer`（WI9 语义不变）。其他形态的 key 为契约违例，响亮报错。
  - 本契约的典型序列：save → get/update/delete（`query.id` / `body.data.id` 绑定 save 输出的 `/body/data/id`）→ get-after-delete（断言拒绝错误码）。
  - `expected` 文件：通用响应信封 `{status, headers, body}`，comparator `json-normalized`；`profile.excludePointers` 在双侧捕获/比较前剔除（排除理由记 case `checks/README`）。

## §c 断言/codeChecks 适用面

同 drivers/http/REST.md §c：`http-status`、`json-pointer-equals`/`exists`/`absent`、`array-length`、`error-code`（Nop REST 错误信封钉 `/body/code`）。`numeric-close`、`unordered-set-equals` 不适用。无本面 code check ID（数据库副作用全部经响应投影外部化）。

## §d requires/not-run 口径

执行前提：按 case manifest/record-meta 记录的命令 boot 的固定 Nop server（本孵化期：`nop-entropy-e2e/scripts/e2e-server.sh auth start`，nop-auth-app dev/H2 @8080；Nop commit 钉 record-meta）+ 固定 %dev 种子凭证（nop/123，运行时登录绑定）。server/登录端点不可达 → `not-run(host-unavailable)`；MoonBit 端无 Nop 平台 REST/ORM 层 → `not-run(missing-capability)`（owner §7）。写序列 case 在同一 boot 上不可重跑（单次执行语义，见 §a）；需重验必须重新 boot。

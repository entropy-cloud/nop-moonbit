# nop-sys

`entropy-cloud/nop-sys` 是 nop 平台 MoonBit 移植的系统支撑纯逻辑 core
module（编码规则模式模板 + 序列段推进 / 数据字典扁平模型 / i18n 三元组
locale 分桶 / Maker-Checker 审批投影 / 分布式锁租约与 fencing 谓词）：
上游 `nop-sys/`（7 maven 子模块 + model/ 目录，src/main java 167：api 59 /
dao 112 / service 35 / web 2 / app 1 / codegen 1，测试 java 43）可移植面为
nop-sys-dao 内五个纯逻辑闭面（Closed Adjudication (a)-(e)），其余为宿主面
（(g) 排除面确认）。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，`git merge-base --is-ancestor` 对上游 HEAD `533c6017304f` OK）。
逐文件探针钉定：

- `nop-sys-dao/.../coderule/DefaultCodeRule.java`（模板渲染 + 九变量闭集 +
  MAX_COUNT=20 + seq 溢出显式抛）
- `nop-sys-dao/.../seq/SysSequenceGenerator.java`（SeqItem 字段闭集 + 段推进）
- `nop-sys-dao/.../dict/SysDictLoader.java` + `entity/_gen/_NopSysDict.java` +
  `entity/_gen/_NopSysDictOption.java`（字典扁平面）
- `nop-sys-dao/.../i18n/SysI18nMessageLoader.java` +
  `entity/_gen/_NopSysI18n.java`（i18n 三元组分桶）
- `nop-sys-dao/.../entity/_gen/_NopSysMakerCheckerRecord.java`（23-prop 闭面）
  + ORM `_app.orm.xml:241`（status 裸 int）
- `nop-sys-dao/.../lock/SysDaoResourceLockManager.java` +
  `lock/EntityResourceLockState.java` + `entity/_gen/_NopSysLock.java`
  （lease/fencing 面）

**关键发现（闭裁决逐项）**：

- **无重置周期实现**（(a)）：`NopSysSequence` 实体含 maxValue/resetType 列，
  但 `SysSequenceGenerator` 源码零读取（grep 无 getResetType/getMaxValue）——
  重置周期仅 schema 存在未实现，本投影不移植、不臆造语义。
- **seq 超宽显式抛**（(a)）：源注释「序列全局单调递增且无按周期重置逻辑，
  截取末 N 位会与历史编码静默重复（数据级错误）」——`ESeqValueExceed`
  显式失败提示扩大位数，不静默回绕。
- **上游无状态 enum**（(d)）：status 为裸 int 列（ORM 仅「审批状态」
  INTEGER mandatory）；契约在 nop-biz `IMakerCheckerProvider` +
  `MakerCheckerTryServiceAction`（try 实际执行 → sendForCheck 落表）。
- **checker 批复侧上游未实现**（(d)，上游研究档
  `ai-dev/analysis/2026-09/2026-09-22-maker-checker-mechanism-research.md`
  Conclusion）——**保真注记：PENDING→APPROVED/REJECTED 三态与 SoD
  maker≠checker 守卫为本裁决投影（投影语义），非上游已有实现的上移；
  上游 status 语义未定义 enum，批复侧留宿主/后续 WI**。
- **锁 fencing 双条件**（(e)）：续约/释放均带 holderId + version 双条件
  （C2-001：重建行 version 恒 0，仅 version 条件会被旧持有者无声续约；
  C2-002：续约成功必须回写内存实体，否则第二次续约必败）；resourceId =
  lockGroup + "/" + lockName。

**deps 口径（(f)）**：moon.mod 按 owner 行（module map §6.5）声明
`nop-core`；上游实消费点（SysDictLoader 的 IDictLoader/DictProvider、
SysSequenceGenerator 的 SQL/BaseTestCase）均在 loader/DB 装载=宿主侧，
本 module 两包纯逻辑面**零 import**——按 WI11「声明未消费」口径登记。

## 保真 / 降级表

| 上游面 | 本 module 形态 | 状态 |
| --- | --- | --- |
| 模板渲染 `{@var:options}` + 九变量闭集（DefaultCodeRule:44-136） | `serial.render`/`parse_pattern` 逐变量投影 | 保真 |
| MAX_COUNT=20 rand/seq 双守（:60-62/:79-81） | `serial.MAX_COUNT` + ECharCountExceed | 保真 |
| seq 超宽显式抛不回绕（:85-95） | `ESeqValueExceed` | 保真 |
| prop:path[,len] 右取/左补零（:97-113） | `resolve_prop` | 保真 |
| SeqItem 段推进 cacheSize/stepSize/nextValue（:228-234） | `SeqItem::take` 窗口投影 | 保真 |
| doSyncFromDb 段装载回写（:295-318） | `SeqItem::sync_from_db` 纯投影（DB 行写=宿主） | 纯投影 |
| SEQ_DEFAULT 回退项 copyConfigFrom（:106-116） | `SeqItem::copy_config_from` | 保真 |
| **maxValue/resetType 重置周期** | 不落（generator 零读取，schema-only） | 上游未实现，不移植 |
| DB 原子分配 / 行锁 / REQUIRES_NEW | 不落 | 宿主 |
| snowflake / UUID / secureRandom 随机源 | 注入投影（RuleVars.rand/seq） | 注入 + 宿主 |
| Dict→DictOption 扁平两层（_NopSysDict/_NopSysDictOption） | `sysm.Dict`/`DictOption` 闭面 | 保真 |
| SysDictLoader value 倒序装载 + deprecated 语义 | `validate_dict`/`effective_options` 校验投影 | 投影 |
| i18n (i18nKey,i18nLocale,value) + locale 分桶注册（SysI18nMessageLoader:21-35） | `sysm.I18nEntry`/`I18nBuckets` | 保真 |
| 缺 locale → 默认 locale 回退 | 不落 | 宿主（I18nMessageManager 单例） |
| MakerCheckerRecord 23-prop 闭面 | `sysm.MakerCheckerRecord` 逐字段投影 | 保真 |
| **状态集/迁移表** | PENDING→APPROVED/REJECTED + SoD 守卫 | **裁决投影**（上游无 enum、无批复侧——保真注记） |
| 锁 lease=holderId+expireAt / version 单调（_NopSysLock） | `sysm.LockRecord` 闭面 | 保真 |
| resourceId=group+"/"+name（EntityResourceLockState:19-21） | `LockRecord::resource_id` | 保真 |
| holderId+version 双条件续约/释放（SysDaoResourceLockManager:229-281） | `renew`/`release` 条件谓词 | 保真（谓词面） |
| 锁获取/释放线程、锁等待、Redis/ZK | 不落 | 宿主 |
| 条件写持久化（条件更新 0 行判定） | 投影为 ENotHolder/EVersionsMismatch 错误面 | 投影 |
| SysCodeRuleGenerator DB 装载+缓存壳 / dao entity/_gen / service BizModel CRUD / web/meta/codegen/app/deploy / REST 治理 / 事件队列族 / elector/naming | 不落 | 宿主（(g) 排除面） |
| WI5 DELTA 残留：sequence/dict/i18n CRUD 重复面（已交付 32 块零重做）；web 层 | 本 WI 增 Maker-Checker 状态机走查 + 锁租约边界注入闭包块（sysm_wbtest） | 零重做（CRUD 重复面/web → 宿主） |

## 包

- `src/serial/`：`parse_pattern`/`render`（INV-S1~S6）、`SeqItem`
  （INV-S7~S10）、`SerialError` suberror、`left_pad`。
- `src/sysm/`：`Dict`/`DictOption` + `validate_dict`/`effective_options`
  （INV-D1~D3）、`I18nEntry`/`I18nBuckets`（INV-I1~I3）、
  `MakerCheckerRecord`（INV-M1~M5）、`LockRecord`（INV-L1~L6）、
  `SysError` suberror。

## Non-Goals（宿主）

DB 原子分配；锁获取/释放线程；字典/i18n 资源加载；REST/治理。

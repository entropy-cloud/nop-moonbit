# WI13 数据服务层跨层依赖/契约一致性对账（冷启动独立审计）

- 日期：2026-12-28（UTC+8 2400 档）
- 审计者：wi13ds-reconciler（冷启动独立，非 WI1–WI12 任一执行/复审/审计者，非 lead）
- Work item：`docs/roadmaps/nop-data-service-roadmap.md` WI13（Owner: `docs/architecture/nop-moonbit-module-map.md` §6）
- 方法：逐 module 解析 `modules/*/moon.mod` import 块 + 全部 `src/**/moon.pkg` import 块（含 `examples/nop-service/` 嵌套 module），与 module map §6.3–§6.4（及 §2 nop-eql 面）deps 单元对账；消费判定按 import 别名在 `.mbt` 源码中的 `@alias.` 使用计数；逐 module 独立 `moon check`。
- 口径：deps 列 = moon.mod 声明边（WI26 对账裁决）。「声明未消费」仅用于 moon.mod 已声明的边；未声明且未消费的规划边标「预留边未声明」。

## 1. 对账表（§6.3–§6.4 十 module）

声明边 = moon.mod import（实测）；实际边 = moon.pkg 跨 module import（去 module 内自引用）；消费 = 别名在源码 `.mbt` 的使用计数。

| module | 声明边（moon.mod 实测） | 实际边（moon.pkg 实测） | 消费（@alias 使用计数） | verdict | 修复 |
| --- | --- | --- | --- | --- | --- |
| `nop-dao` | nop-core、nop-eql | core/value、eql | @vae 27、@eql 21 | ✅ 图行一致 | — |
| `nop-orm-model` | nop-core、nop-eql（nop-dao 未声明） | core/value、eql | @vae 3、@eql 15；nop-dao 未 import | ✅ 「预留边未声明（WI3 裁决⑤：未声明亦未消费）」标注与实测一致 | — |
| `nop-dbtool` | nop-core、nop-eql、nop-orm-model（nop-dao 未声明） | core/value、eql、orm-model/{model,ddl} | @vae 15、@eql 27、@mdl 91；nop-dao 未 import | ✅ 「nop-dao 预留边未声明（WI13 口径：未声明亦未消费）」标注与实测一致 | — |
| `nop-biz` | nop-core、nop-dao、nop-orm-model（**nop-ioc 未声明**） | core/value、dao/driver、orm-model/model | @vae 75、@drv 21、@mdl 3；无 ioc import | ⚠️→✅ 行内「`nop-ioc` 声明未消费」与实测矛盾（未声明） | F-1 |
| `nop-auth` | nop-core、nop-biz、nop-eql | core/value（pathauth+acauth）、biz/core、eql（均 acauth） | @vae 27、@biz 7、@eql 43（⑥真实消费成立） | ✅ 行一致 | — |
| `nop-query` | nop-core、nop-eql | core/value、eql（+ module 内自引用 query/model） | @vae 79、@eql 83 | ✅ 行一致 | — |
| `nop-rpc` | **仅 nop-core**（serialization/biz 未声明） | 无任何跨 module import（src/core 纯逻辑自足） | nop-core 声明未消费（零 import） | ⚠️→✅ 行内「`nop-serialization`/`nop-biz` 声明未消费」与实测矛盾（未声明未消费）；nop-core 声明未消费如实 | F-2 |
| `nop-postgres` | nop-core、nop-eql | core/value、eql | @value.Value 全链装箱/解箱、@eql 3（gen_sql/Dialect/Select） | ✅ §2 行一致 | — |
| `nop-core` / `nop-eql` | 零 nop 依赖 / 仅 nop-core | — / core/value @vae | — / @vae（ast.mbt 绑定面） | ✅ §2 行一致；nop-eql mbti 实测 **零 Driver/MockDriver/with_tx 残留**，五面（Driver/DriverEvent/MockDriver/MockDriver::new/with_tx）实测在 `nop-dao` driver 包 mbti——§2 注 face-shrink 迁出登记与源码一致 | — |
| `examples/nop-service`（WI12 竖切片） | 8 个 nop module：auth、biz、core、dao、eql、orm-model、postgres、query | slice 包 import auth/biz/core/dao/eql/orm-model/query 七面（@drv/@eql/@mdl/@qexec/@qmdl 消费）；pg 包独占 nop-postgres + core/value + @eql（live 门） | ✅ 与 roadmap WI12 交付口径（8 module 竖切片）逐边一致，无超界边 | — | — |

module 内自引用（如 `entropy-cloud/nop-dao/driver`、`entropy-cloud/nop-vfs/path`）为同 module 包间 `moon.pkg` 边，不计 module 依赖，均无 moon.mod 声明错位。

## 2. 开放线程裁决（证据）

- **WI5 F-3「声明未消费 vs 预留边未声明」**：实测 orm-model/dbtool 两 module 的 moon.mod 均无 `nop-dao` 声明、源码零 nop-dao import → 「预留边未声明（未声明亦未消费）」措辞正确，WI6 修复态维持，无需再改。
- **nop-biz「`nop-ioc` 声明未消费」（F-1）**：`modules/nop-biz/moon.mod` import 仅 core/dao/orm-model；README L14 措辞「nop-ioc 不 import」与实测一致，map 行内括注的「声明未消费」为唯一矛盾点 → 改「预留边未声明——WI13 对账实测：moon.mod 未声明、包级零消费」。
- **nop-rpc「`nop-serialization`/`nop-biz` 声明未消费」（F-2）**：moon.mod 声明边仅 `nop-core`（包级实际零 import，声明未消费如实保留）；serialization/biz 不在声明边 → 改「未声明未消费（裁决④…）」。
- **nop-auth deps = core/biz/eql（⑥真实消费）**：acauth 包 import 三面且 @biz 7/@eql 43/@vae 27 使用在案，⑥判定成立。

## 3. 契约一致性抽查（mbti pub face vs README 推导声明）

- `nop-biz/src/core/pkg.generated.mbti`：BizError 五变体（ENotSupportedAction/ENoSvcContext/EDuplicateAction/EEmptyData/EUnknown）+ apply_decorators + import 三面，与 README 推导句一致。
- `nop-auth/src/acauth/pkg.generated.mbti`：apply_data_auth/apply_data_auth_sc 落 `@nop-eql.Select`、extract_user_ctx 取 ServiceContext——与 §6.4 行⑥真实消费描述一致。
- `nop-eql/src/pkg.generated.mbti`：无 Driver 族残留（§2 注破坏性变更登记闭环）。
- 逐 module 独立 `moon check`（2026-12-28 实测）：nop-core/nop-eql/nop-dao/nop-query/nop-orm-model/nop-dbtool/nop-biz/nop-auth/nop-rpc/nop-postgres + examples/nop-service 全部 Finished，0 error。

## 4. 修复清单（module map 仅此两处，一事实一面）

| # | 行 | before | after |
| --- | --- | --- | --- |
| F-1 | §6.4 nop-biz deps 单元 | （`nop-ioc` 声明未消费——纯逻辑注册表即 struct face 显式注入无容器，WI8 先例形偏离登记，M2-WI9） | （`nop-ioc` 预留边未声明——WI13 对账实测：moon.mod 未声明、包级零消费；纯逻辑注册表即 struct face 显式注入无容器，WI8 先例形偏离登记，M2-WI9） |
| F-2 | §6.4 nop-rpc deps 单元 | 初版单依赖——裁决④：`nop-serialization`/`nop-biz` 声明未消费，api-core 契约面无 ServiceContext 接触点，WI8/WI9 先例形偏离登记；包级实际零 import 纯逻辑自足 | 初版单依赖——WI13 对账实测：moon.mod 声明边仅 `nop-core`，包级实际零 import 声明未消费（纯逻辑自足）；`nop-serialization`/`nop-biz` 未声明未消费（裁决④：api-core 契约面无 ServiceContext 接触点，WI8/WI9 先例形偏离登记） |

无新缺陷需立 ISS（F-1/F-2 均为 deps 单元措辞与实测矛盾，属 deps-cell 范围，已修复）。未触碰代码/README/roadmap；不提交。

## 5. 可复跑命令

```bash
cd /Volumes/data2/app/nop-moonbit
for m in modules/*/; do grep -o 'entropy-cloud/nop-[a-z0-9-]*' "$m/moon.mod" 2>/dev/null | sed 's|entropy-cloud/||'; done | sort -u   # 声明边全集
grep -rho 'entropy-cloud/nop-[a-z0-9-]*' modules/*/src --include='moon.pkg' | sed 's|entropy-cloud/||' | sort -u                       # 包级边全集
grep -rc '@vae\.\|@eql\.\|@drv\.\|@mdl\.\|@biz\.' modules/nop-*/src --include='*.mbt'                                                  # 消费计数
export PATH="$HOME/.moon/bin:$PATH"; for d in modules/nop-{core,eql,dao,query,orm-model,dbtool,biz,auth,rpc,postgres} examples/nop-service; do (cd "$d" && moon check); done
```

# nop-xlang

`entropy-cloud/nop-xlang` 是 nop 平台 MoonBit 移植的 XLang 表达式语言前端 module：enum AST → 指令编译 → 栈式 VM 执行，并与树遍历求值器全量对拍；绑定值/运算结果统一收敛到 `entropy-cloud/nop-core/value` 的 `Value`（module-map §4 方案①，INV-L6）。

## 值域收敛（module-map §4 方案①已登记）

JS 语义投影原型（`examples/prototypes/enum_vm`，保留为对照资产）到 nop-core `Value` 的收敛映射（详见 module-map §4）：

| JS 投影 | nop-core `Value` |
| --- | --- |
| `VNull` | `VNull` |
| `VUndef` | `VNull`（undefined/null 合一，不进 nop 投影） |
| `VBool(b)` / `VStr(s)` / `VList` | `VBool(b)` / `VStr(s)` / `VList` |
| `VNum(Double)` | `VInt(Int64)` / `VDec(Dec)`（字面量 `dec_parse`；JS double → nop 精确算术） |
| `VObj(assoc-list)` | `VMap(Map[String, Value])` |

算术收敛语义（§4 声明）：拼接分支本地实现（任一操作数 `VStr` → 字符串投影拼接）；数值分支走 `value_add`/`dec_sub`/`dec_mul`，非数值操作数 → 求值错误 `EBadOperand`（不做 JS `Number()` 强转）；除零 → `EDivZero` 求值错误（Infinity 不可表示）；JS truthiness 规则在收敛值域上原样保留（分支判定语义不收敛）。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-xlang`），单包 7 文件：

- `expr.mbt`：`Expr` AST、收敛 `Value` 求值辅助（truthy/字面量收敛/拼接分支/成员读取）与树遍历求值器（W-2 对照物）。
- `instr.mbt`：`Instr` 指令集（常量/算术/比较/跳转/成员/内置调用）。
- `compiler.mbt`：AST → 指令序列编译（绝对地址跳转回填；IF 展开为 lazy 跳转组）。
- `vm.mbt`：栈式 VM 解释循环（与树遍历共享同一套收敛语义辅助，错误分类逐位一致）。
- `vectors.mbt`：WI16 差分向量构造面（按 §4 收敛语义逐条改写并留痕：23 改写 + 2 数值面新增正向、7 错误，删除 0 条）。
- `contract.mbt`：对拍契约测试（W-1..W-4 + 指令结构 + 深嵌套压力，10 test 块）。
- `reject_tests.mbt`：WI6 显式拒绝面契约向量（6 test 块）——已交付子集外的构造（未收编二元/一元运算符、内置表外函数调用、非数值算术/一元操作数、未定义变量、null 非 optional 成员访问）一律 fail-loud（`EBadOperand`/`EBadCallTarget`/`EUndefinedVar`/`EUnpopulatedAccess` 显式分类），零静默降级；契约裁决表见 `docs/moonbit-guide/05-nop-platform/xlang-xpl-xpath.md` §10。

保真/降级口径（不变 + WI6 声明）：JS double → `VInt/VDec` 精确算术、`undefined`/缺属性 → `VNull`、无 JS `Number()` 强转、内置表收窄 IF/SUM/LEN（§10.2 偏差 D-1~D-5）；宿主排除项 = XScript 完整语句面/宿主函数调用/Java 类引用（显式拒绝，不宣称支持）。`.xrun` 装载通道 reject face 落位 `nop-compat/runner` adapter（`dsl:xlang` `xlang.validate`），不在本 module（runner 边界 + 落位裁决见该文件头注）。

依赖：`entropy-cloud/nop-core/value`（`@vae`）——本地 `Value` 定义已删除（grep 零残留）。lexer/parser 待补（module-map §2 表行 3），属后续 WI。

## 契约来源

- 原型 `examples/prototypes/enum_vm/`（INV/W-1..W-4 注释头承袭；JS 语义投影保留作对照，示例 import 切换归 WI18）。
- 值域裁决与收敛映射表：`docs/architecture/nop-moonbit-module-map.md` §4（方案①，INV-L6）。
- module 拆分与依赖边：module-map §2 表行 3、§3；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                      # workspace 全树四后端
cd modules/nop-xlang && moon test --target all              # 成员级四后端
```

包级 10 test 块（契约/对拍/指令结构/压力），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

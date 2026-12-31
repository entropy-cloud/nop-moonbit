# nop-eql

`entropy-cloud/nop-eql` 是 nop 平台 MoonBit 移植的 EQL 子集引擎 module：把 EQL 条件表达式编译为 SQL WHERE 片段，供查询模块（如 nop-timeseries-query）消费。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-eql`），单包 7 文件：

- `lexer.mbt`：EQL 词法分析（标识符/字符串/数字/操作符/括号 token 流）。
- `parser.mbt`：递归下降解析为 `Expr` AST。
- `ast.mbt`：`Expr`/`SqlDesc` 定义；值绑定面挂 `@vae.Value`（`entropy-cloud/nop-core/value`）。
- `sqlgen.mbt`：AST → SQL WHERE 片段生成（含参数占位与 `SqlDesc.values` 值收集）。
- `contract.mbt`：对内契约不变量（INV/W-1/W-2/W-4 + 错误与注入防护），含错误与边界断言。
- `semantic.mbt`：orm WI6 语义投影面——九查询语义族 EQL→SQL 形投影（`SqlDialect` 三方言 + `Capability` 能力位 + `EntityModel` 注入闭包，全部离线零 DB）。
- `semantic_contract.mbt`：语义契约证据族（10 test 块，逐语义族 SQL 形向量）。

依赖：`entropy-cloud/nop-core/value`（`@vae`）；JSON 序列化经 value 包传递依赖 `moonbitlang/core/json`，本包不直接使用。

## 迁移注记（首例跨模块抽取先例）

`Driver` trait/`DriverEvent`/`MockDriver`/`MockDriver::new`/`with_tx` 五面已迁出至 `modules/nop-dao`（WI1 nop-data-service，2026-12-29，评审裁决①形态=方案 b 所有权移转）。nop-dao 依赖 nop-eql 复用 `SqlDesc` 且模块依赖无环、trait 无 re-export → 委托 shim 结构不可行，**本 module pub face 移除为文档化破坏性变更**（module map §2 行 2 + §2 注登记）；两 W-3 契约测试随迁（事件序列逐字节等价断言）。

## 契约来源

- 原型 `examples/prototypes/eql_subset/`（INV/W-1..W-4 注释头随文件逐字沿用）。
- module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 2、§3；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                          # workspace 全树四后端
cd modules/nop-eql && moon test --target all    # 成员级四后端
```

包级 20 test 块（contract 7 + parser 3 + semantic 10），四后端绿（迁出前 13：contract 9 + driver 1 + parser 3）。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

## WI6 语义投影面（orm-compat WI6）

九查询语义族逐族落 `semantic.mbt`（上游锚 pin `5b0e96ca2489a6df411fd9bd87d782e1d67149e2`，实名文件见文件头注）：①属性导航自动 LEFT JOIN（未知关系 fail-closed）②JOIN 族 INNER/LEFT/RIGHT/FULL/CROSS/LATERAL ③`FROM (VALUES ...)` 两形（派生表 vs MySQL 8 ROW 构造器）④INTERVAL + CURRENT_* / EXTRACT / SQL-92 函数 ⑤EXISTS/IN/标量子查询 ⑥窗口分析 `OVER (PARTITION BY .. ORDER BY ..)` ⑦NULL 三值谓词（`Triage` 真值表）⑧ROWNUM Oracle 形（单层注入 offset=0、三层包装 offset>0）与 OFFSET..FETCH / LIMIT..OFFSET 三方言互斥投影 ⑨NULLS FIRST/LAST 排序门（原生 vs `IS NOT NULL` 改写键，NullsOrderRewriter 语义）。延期登记唯一登记面 = `docs/issues/ISS-0058-eql-syntax-residual-gap.md`（WI13 OA-5 勘误刷新：原「orm WI7/WI8、dsl WI6 载体」指向已注销/已交付——sql-lib 执行路径已交付、表达式求值已交付，其余 ROLLUP/CUBE/GROUPING 族、upsert/returning、DML 别名归一、FOR UPDATE 变体、可检索加密、AT TIME ZONE、CAST/UUID/collate 拒绝、方言死标志均归 ISS-0058 逐节登记）。

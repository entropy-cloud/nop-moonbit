# tabular/

表格数据面（`entropy-cloud/nop-duckdb/tabular`）。derivation 申报 = roadmap WI3 行
**综合面**（上游 read_csv_auto 为宿主引擎函数，Java 侧零 CSV 解析实现；无上游投影锚）。

- **CSV 解析（RFC4180 完整面）**：引号包裹字段 / `""` 转义引号 / 内嵌逗号·引号·
  换行 / CRLF·LF·CR 记录分隔 / 表头可选（`CsvConfig`）/ 尾随换行不产空记录 /
  空文件 → 零记录；**空白语义钉定 = 字段逐字保留不裁剪**。
  错误路径：`EUnterminatedQuote(row)` / `EColumnCountMismatch(expected, actual, row)` /
  `EInvalidAfterQuote(reason)` / `EUnknown(reason)`。
- **类型推断闭合集**（禁自扩）：`""` → VNull；`true`/`false`（仅小写）→ VBool；
  可选符号纯数字 → VInt(Int64)；含 `.`/`e`/`E` 的十进制数 → VFloat；其余 → VText；
  超 Int64 位宽的合法十进制数 → VFloat。列级：非空值类型全同 → 该类型；
  空列/混合（歧义）→ TText（string）。
- **结果集模型**：`ResultSet`（列 schema + 行批存储）+ 行批访问 `row(i)` + 列批
  访问 `column(j)` + 单元格 `cell(i,j)`（越界 → VNull 空值面）+ `is_null`/`is_present`
  + CSV 写出 `result_set_to_csv`（RFC4180 写出形：含 `,`/`"`/CR/LF 字段引号包裹 +
  翻倍；VNull → 空字段）→ 解析/写出往返。

INV：见 `tabular.mbt` 头注（INV-T1 RFC4180 完整面 / INV-T2 闭合集 /
INV-T3 纯内存零 IO）。测试：RFC4180 向量 + 闭合集边界 + 结果集访问/往返 + 错误路径。

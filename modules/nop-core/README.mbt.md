# nop-core

`entropy-cloud/nop-core` 是 nop 平台 MoonBit 移植的基础值与错误模型 module，被首批其余发布 module 直接依赖。

## 包布局（`source = "src"`）

- `value`（`entropy-cloud/nop-core/value`）：`Value` enum（VNull/VBool/VInt/VDec/VStr/VList/VMap）、`Dec` 十进制定点（unscaled × 10^-scale）与 `dec_parse`/`dec_add`/`dec_sub`/`dec_mul`/`dec_div`/`dec_div_half_even`/`dec_compare`/`dec_to_string`、提升表 `promote` 与 `value_add`/`value_compare`/`value_eq`、JSON repr（`Value::to_json`/`value_from_json`/`json_round_trip`）。仅依赖 stdlib `moonbitlang/core/json`。
- `error`（`entropy-cloud/nop-core/error`）：`ErrCtx` 载荷（code/status/seq/loc/params/not_rollback/bizFatal，params 为 `Map[String, @value.Value]`）、域 suberror（`DaoError`/`EqlError`）、`ErrorKind` 分类与 `classify`、`ErrorCodeRegistry` 注册表、`ErrorCodeMapping` trait 映射层与 `FailureBean` 降级面、`SourceLoc` 源码定位、`should_rollback`。依赖 `entropy-cloud/nop-core/value`（依赖方向 value ← error）。

## 契约来源

- 值/数值与 JSON repr 不变量：WI8 方案（Value enum 单一谱系、Dec 定点表示、双轨 equals、JSON repr 边界）。
- 错误模型不变量：WI6 方案 §5 + WI26 定义项（错误码注册表 + ErrorCodeMapping 映射层、ErrCtx 载荷、域 suberror 分类可判定、Result 边界降级）。
- 包命名与发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md`；module 拆分与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 1、§3。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                 # workspace 全树四后端
cd modules/nop-core && moon test --target all   # 成员级四后端
```

包级：value 10 test、error 7 test（共 17），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

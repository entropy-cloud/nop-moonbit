# doc_meta 原型（WI40）：注释元数据提取器端到端样例

对 `docs/architecture/comment-metadata-extraction.md` 的原型实现（`src/doc_lexer` / `src/doc_ast` / `src/doc_meta` + `cmd/main` 子命令）。

## 用法

```sh
# lenient：诊断只警告，exit 0；写 reflect delta 产物
moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures --out _tmp/docmeta_e2e

# strict：任一收集到的诊断即致命，exit 非零
moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures --strict

# 只喂负例文件（演示 lenient/strict 差异）
moon run cmd/main -- doc-extract examples/prototypes/doc_meta/fixtures/negative_sample.mbt
```

开关：`--strict`（lenient→fatal）、`--out <dir>`（写产物）、`--module <name>`（缺省 `docmeta_fixtures`）。

## 输出面

- stdout：`feature-inventory:`（按 path/decl/id 稳定排序的 `#custom.feature` 清单）+ `diagnostics:`（`file:line:col: kind: message` 结构化诊断面）。
- 产物：`<out>/<module>.docmeta.delta.reflect.yaml` —— `#custom.reflect` 物化生成物，带「GENERATED — DO NOT EDIT」头（禁止手改；键冲突/首 delta 位冲突 fail-fast，见 `doc_meta::render_delta`）。

## fixtures 说明

| 文件 | 内容 |
| --- | --- |
| `fixtures/sample_core.mbt` | 八类声明全集（struct/enum/error/suberror/fn/trait/impl/type 三形态/let/const）+ 陷阱：`////` 普通注释、`///\|` 中性行、`#derive` 属性行穿越、字符串内 `//`、嵌套块注释 |
| `fixtures/sample_service.mbt` | `#custom.feature` 正例、`#custom.reflect` props+access:read 正例、固定叙述标签全集 |
| `fixtures/negative_sample.mbt` | 负例：孤儿 doc（EOrphanDoc）、自造 `@tag`（EUnknownTag）、`@param` 与签名不匹配（ESignatureMismatch）、reflect 指向非 pub 成员（EBadAttr） |

`fixtures/` 无 `moon.pkg`，不参与编译；断言脚本 `tools/check-docmeta-e2e.mjs` 对四个运行变体（lenient/strict × 全量/负例）与 delta yaml schema 做真实断言，失败非零退出。

## 已登记的原型通道决策

- `#custom.reflect` pub-only 校验本期走 DeclAst `is_pub`（`.mbti` 通道对齐 → WI41，见 plan Goals 决策行）。
- js 后端无 core async/fs 文件 I/O：`doc-extract` 需在 native/wasm（默认）目标运行，js 壳打印提示（e2e 门禁在默认目标跑）。

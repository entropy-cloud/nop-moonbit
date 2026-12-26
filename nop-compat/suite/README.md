# nop-compat suite（语言中立语料）

本目录是 `nop-compat` 套件的 canonical 语料区，未来迁移为 `nop-entropy` 的 `nop-compat-suite` 资源模块。当前只有目录骨架；active cases、schema、driver 契约由 roadmap 逐步建立。

规划布局（由 `docs/architecture/nop-compat-suite.md` 定义）：

```text
suite/
├── suite.json
├── schema/
├── drivers/
├── inventories/                # 固定 Nop commit 的内置模型/DSL 全量清单（路径 + SHA-256）
├── cases/<surface>/<feature>/<scenario>/{case.json,input/,expected/,checks/}
└── templates/case/
```

规则摘要：case 元数据用严格 JSON（UTF-8、无注释）；输入/期望文件保持原格式逐字节复用；`id = <surface>:<feature>#<scenario>` 与目录一致且稳定；expected 只由 Nop 参考侧 record 产生并经审核；端口只 verify，不能改 expected；微妙不变量优先声明式断言，最后才用同名 code check。

内置 ORM/模型是数据库层兼容的强制全量语料（见 `docs/architecture/nop-compatibility-scope.md` §4.5）：`inventories/` 必须覆盖固定 Nop 版本全部内置 `*.orm.xml` 及引用模型/资源与其他按支持面的内置 DSL 文件；`cases/dsl/orm/` 为每个模型提供加载/校验场景，`cases/storage/` 为每个声明的数据库方言提供 schema/DDL/迁移语义对照，不能以手写示例替代。

在套件 schema 与首期 cases 落地前，本目录不得被引用为“已兼容”的证据。

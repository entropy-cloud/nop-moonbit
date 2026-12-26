# checks/ — dsl:xdef#extends-basic

无 codeChecks（外部输出文件 + 声明式断言已完整表达本 case 语义，owner §5 优先级 1/2）。

## 语义说明

- **输入**：`input/_vfs/test/xmeta-ext.xdef` 为 Nop 上游真实测试语料（Nop 仓 HEAD 7154bbd9516ac4a4732376c69363006d8057e3b1 的 `_tmp/cg-bench/targets/nop-xlang/src/test/resources/_vfs/test/xmeta-ext.xdef`，逐字节复制，保留 `_vfs/` 相对路径形态）。文件通过 `x:extends="/nop/schema/xmeta.xdef"` 继承内置 base schema，并新增 `forms` 段（`xdef:body-type="list"`、`xdef:key-attr="id"`、`xdef:ref="/nop/schema/xui/form.xdef"`）。
- **base 解析**：`/nop/schema/xmeta.xdef`（及链上 xdef.xdef/obj-schema.xdef/form.xdef 等）由 nop-kernel-cli jar 的内置 classpath VFS 解析，**不随 case 携带副本**——case 输入不遮蔽内置 VFS，这是 cli driver 的固定语义（见 `drivers/dsl/xdef.md` §b）。
- **动作**：`xdef.validate` 经 `nop-kernel-cli validate` 在 Nop checkout 下实际加载并校验该 xdef（ResourceComponentManager 加载链，含 x:extends 继承解析）；expected 是其确定性结构化结果（exitCode / 逐文件 OK 标记 / 汇总行），日志时间戳不入快照。
- **断言**：`/exitCode=0`（命令成功）、`/files` 长度 1、`/files/0/status="OK"`（该文件通过 XDef 校验——继承链完整可解析）、`/files/0/file` 钉住被校验文件的规范相对路径。

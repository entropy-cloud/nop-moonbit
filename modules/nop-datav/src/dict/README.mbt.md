# dict — cli:convert 执行面（dict family，WI9）

上游只读锚（Nop @ cc59fa9ab0）：`dict.register-model.xml`
（`nop-kernel/nop-xlang/.../_vfs/nop/core/registry/`：dict.xml/dict.yaml
xdsl loader，schemaPath `/nop/schema/orm/dict.xdef`）、 saver 链
`AbstractDslResourcePersister` → `DslXmlResourceLoader.saveObjectToResource`
→ `XNode.saveToResource` → `CollectXmlHandler`（prolog / 4 空格缩进 /
一级子元素空行 / null 属性跳过）。冻结字节 oracle：suite v1.1.0
`cases/cli/convert/dict-yaml-to-xml/`（expected sha256 `6237e430…`）。

## 职责（closed face）

- **dict.yaml 解析**（作用域子集）：注释行/空行跳过（真实上游
  `export-status.dict.yaml` 含头部注释与选项间空行）、block map/seq、
  plain/单引号标量、空标量；其余形态 fail-loud `DParse`。
- **dict.xml 产出**：根属性 = 非空模型属性按源序（空 `description` 省
  略），注入属性后置追加（D-15 dict placement：`x:schema=…` +
  `xmlns:x=…` 在模型属性之后）；`<option>` 为一级子元素（空行分隔），
  option 内空属性省略；声明头 + `</dict>` 无尾随换行。
- **已交付边**：`dict.yaml → dict.xml` 单向。反向 `dict.xml →
  dict.yaml` Nop 侧注册可达但无冻结 oracle——不实现、不宣称（D-16）；
  未注册组合 → `DUnsupportedTransformation`（同一字面 FQCN 拒绝行形，
  D-17）。

## 显式排除

- dict 运行时/告警/字典服务语义（src/model 域 + host）；xlsx 与
  db-migration 通道（owner doc §8.1 channel-gap）；统一序列化层下沉
  `nop-serialization` = 登记的重开事件（D-18）。

## 证据等级

- [V]：冻结 `dict-yaml-to-xml` 形内联镜像 bytes-exact +
  双转确定性 + fileType/未注册组合负例（dict_wbtest.mbt）；runner 侧
  sha256/text 经 `json_normalized_excluding` 复用比较。
- [S]：上述 Nop 实名文件锚。

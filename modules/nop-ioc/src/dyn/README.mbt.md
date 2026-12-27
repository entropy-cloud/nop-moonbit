# nop-ioc/dyn

Value 化动态 bean 解释路线最小面（INV-7）：运行期描述符 → 模型对象 → 经 nop-core `Value` 解释存取。

- 上游探针（path@commit）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下 `nop-kernel/nop-xlang/src/main/java/io/nop/xlang/xmeta/IObjMeta.java`（数据驱动模型对照物）。
- `DynDescriptor{type_tag, prop_names, scope, annotations}`：运行期元描述等价物（用户自定义模型不要求编译期生成——INV-7 数据驱动路线）。
- `DynBean::from_descriptor`：描述符 → 模型对象（初始值按属性名白名单校验 fail-loud，未提供属性落 VNull）；`get`/`set` 解释存取；`dyn_value_to_prop`/`dyn_prop_to_value` 与静态侧 PropValue 桥（VStr/VInt 32 位域内映射，越界/不支持显式 `UnsupportedDynValue`）。
- `pub impl @meta.BeanOps for DynBean`：动态模型与静态 bean 同一调用面（端到端协同矩阵在 registry 测试）。
- 降级行：IObjMeta/ISchema 完整面（schema/校验/扩展对象）、XML/JSON 描述解析入口 = nop-xdefs 对接 WI；表达式解释求值 = nop-xlang 协同面（非本期）。

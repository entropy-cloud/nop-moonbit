# nop-ioc/meta

BeanMeta 显式元数据表 + trait-impl-即-元对象属性读写面（INV-4/5/6）。

- 上游探针（path@commit）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下 `nop-kernel/nop-api-core/.../ioc/StaticBeanContainer.java`（getBean 报错基准）、`nop-core/.../reflect/bean/BeanToolImpl.java`（getProperty 分派）、`.../IAnnotationSupport.java`（注解类型查询）、`annotations/ioc/` 注解族。
- 设计输入：`examples/prototypes/porting_verify/no_reflection/`（BeanOps/BeanError/PropValue/PropMeta 形状复用；scratch 原位保留）。
- `BeanMeta{name,type_tag,deps,scope,init_method,destroy_method,annotations}`：注解信息为结构体字段（INV-5），`AnnotationKind` 闭合枚举判定零字符串解析（INV-6）。
- `pub(open) trait BeanOps`（非泛型 + Self 方法——泛型 trait 本工具链 parse error，WI3 偏差①先例/Draft Review 约束④）+ `fn[T : BeanOps]` 泛型自由函数 `read_prop`/`write_prop`/`read_meta`（trait 分派静态落实，INV-4）。跨包 impl 需 trait `pub(open)` + impl `pub impl`（本 WI 实测工具链事实，PB 事实族增补）。
- UserService/OrderService：手写兜底示例（候选 A 保留价值），registry 主代码消费。
- 降级行：注解默认值/嵌套注解/Class 成员 = 结构体字段逐个裁决（R-3）；方法/构造器模型面（getMethods 族）= 对接 WI。

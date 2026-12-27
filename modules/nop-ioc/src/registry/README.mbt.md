# nop-ioc/registry

BeanRegistry（Map[String, BeanRef]）三路查找/装配纯函数/scope-destroy 生命周期 + registry 持有的注解扫描查询（INV-1/2/3/6）。

- 上游探针（path@commit）：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2` 下 `nop-kernel/nop-api-core/.../ioc/IBeanContainer.java`、`StaticBeanContainer.java:54`、`nop-core-framework/nop-ioc/.../IocConstants.java`（scope 两值实态）、`impl/BeanTopologySorter.java`。
- `BeanRef` closed enum `Static(StaticBean)`/`Dyn(@dyn.DynBean)` 两变体（Draft Review advisory 裁决；开放扩展取舍 = Evidence R-2）。`StaticBean` = meta + op 对（有类型 bean 的 `impl BeanOps` match 分派闭包化——INV-4 热路径仍落在有类型 impl，可内联为直接字段访问）。
- INV-1：`get` 缺失显式 `BeanError::UnknownBean`（非 null）；INV-2：`try_get_by_type`/`get_by_type`/`find_autowire_candidate`（NoCandidate/AmbiguousCandidate 显式消歧）；INV-3：`assemble` 纯函数拓扑序 + MissingDependency/CycleDetected；INV-6：`get_beans_with_annotation` = registry meta 表扫描（AnnotationKind 判定）。
- scope/生命周期子集：`scope_of`（IocConstants singleton/prototype）；`destroy_all` 逆序 destroy 钩子。
- 降级行：containsBean/getBeanScope(String)/injectTo/supportInjectTo（见 module README 表）；prototype 逐次新建、task scope、init-method/启动编排 = 对接 WI。
- `build_sample_registry`：scratch `build_registry` 形状的注册表侧复用（Evidence §4/§5；主代码侧异构构造演示）。

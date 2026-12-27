# enhance — `ConfigValueEnhancer` 值增强（占位符 + 平凡转换子集）

`entropy-cloud/nop-config/enhance` 是 nop 平台 MoonBit 移植的配置值增强面（本期最小子集）。

## 上游契约来源（path@commit 钉定，ISS-0045）

- 探针锚：`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2/nop-core-framework/nop-config/src/main/java/io/nop/config/` 逐文件：
- `enhancer/IConfigValueEnhancer.java`（enhance / enhance(+configProvider) 双方法面）
- `enhancer/DefaultConfigValueEnhancer.java`（分支序 @switch: → @sec: → ${} → convertTo；strict=false 构造 ConfigExpressionResolver；cipher 注入构造）
- `expr/ConfigExpressionResolver.java`（EXPR_PATTERN `\$\{name(:default)?\}` + MAX_DEPTH=10 + resolving 集环检测 + 命中递归解析 + 整体重扫 `!resolved.equals(value)` 守卫 + strict 报 ERR_CONFIG_EXPR_UNRESOLVED / 非 strict 保留原文）

## 职责（Draft Review 绑定约束④落点——本期子集）

- **占位符解析（子集①）**：`${prop[:default]}`——命中属性递归解析（嵌套引用）、环检测 `ECircular`、深度护栏 10（超限 `EUnresolved`）、未命中 default 缺省 / strict 报 `EUnresolved` / 非 strict 保留原文（上游实态）、整体重扫守卫。
- **平凡类型转换（子集②）**：`TargetType` TString/TBool/TInt/TDouble → 值域 VStr/VBool/VInt/VDec；Double→VDec 为 nop 平台数值收敛约定（Value 域无 f64）；失败 `EBadConvert`。
- **@switch:（约束④）**：上游 SwitchValue 条件开关模型 = **Deferred**——命中即显式 `ESwitchDeferred`（fail-loud，不静默原样输出）。
- **@sec:（约束④）**：注入 `TextCipher` 契约（上游 ITextCipher 投影）；cipher 缺失显式 `ECipherUnavailable`；真实解密 = 宿主降级。
- **provider face**：`ConfigProviderFace`（上游 IConfigProvider.getConfigValue(name, null) 投影）+ `MapProvider` 最小装配面。
- 双方法面：`enhance`（无 provider、不做表达式解析——上游旧接口 javadoc 钉定）/ `enhance_with`（表达式解析路径）。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| ${prop[:default]} | ConfigExpressionResolver 正则 | 手写扫描同语义（含环/深度/strict） | 保真（正则引擎 = 手写投影） |
| 类型转换 | ConvertHelper.convertTo 全类目 | TString/TBool/TInt/TDouble 四型 | 本期子集（约束④）；其余 = Deferred |
| Double 承载 | double 原生 | VDec（定点） | 值域收敛约定（repo 数值收敛） |
| @switch: | SwitchValue 模型 + normalizeValue | ESwitchDeferred 显式报错 | Deferred（约束④） |
| @sec: | ITextCipher 注入解密 | TextCipher 注入契约 + 缺失 fail-loud | 契约保真；真实解密 = 宿主降级 |
| enhance 静态值包装 | StaticValue.valueOf + IConfigValue<T> | 直接返回 Value | IConfigValue 包装面 = Deferred（无泛型 trait 工具链先例） |
| ConfigVarModel 类型一致性校验 | loadConfigModel/setConfigModel | 不落（模型族对接 WI） | Deferred |

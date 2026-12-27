# tenant — 显式租户前缀（INV-R3）

`entropy-cloud/nop-vfs/tenant` 实现租户隔离的显式化：路径前缀组合，非全局状态。

## 职责

- **tenant_path / tenant_prefix**（INV-R3）：`/tenant:<id><normalizedPath>` 前缀形；tenant_id 非空且不得含 `/`（防伪造嵌套租户段），违规显式 `VfsBadPath`。原型 `tenant_path` 提升。
- **TenantStore wrapper**：把所有 read/exists/list 组合进 `/tenant:<id>` 前缀空间——wrapped store 即 delta+base 组合空间（本计划裁决①：租户前缀包裹 delta+base）。已带 `/tenant:` 前缀的入参幂等透传（不叠前缀）。构造期即校验租户段。

## Java 行号证据与形态迁移

- Java `ResourceTenantManager` **第 70 行**：`ThreadLocal` 承载当前租户（隐式线程局部状态）。
- MoonBit 侧**显式化裁决**（INV-R3 + Evidence「显式租户前缀」）：改为显式路径前缀组合；隐式 ThreadLocal 形态标注为宿主面降级（并发上下文显式参数属 WI9/N3 裁决面）。

## 契约来源

- INV-R3：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2（ResourceTenantManager.java:70）。
- 租户前缀包裹 delta+base 空间：本计划 Draft Review Record 裁决①。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 租户隔离承载 | ThreadLocal 隐式（:70） | 显式 `/tenant:<id>/` 前缀组合 | 形态迁移保真（裁决面）；隐式承载降级声明 |
| 租户上下文传递 | 隐式当前租户 | 每调用显式 tenant_id | 显式化（对齐 WI9/N3 裁决） |

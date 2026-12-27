# path — 纯函数路径归一化（INV-R1）

`entropy-cloud/nop-vfs/path` 是 VFS 路径语义的唯一入口：归一化纯函数 + `VfsError` 域 suberror（全 module 共用错误域）。

## 职责

- **normalize**（INV-R1）：`/` 前缀校验、反斜杠→正斜杠、`.`/`..` 解析、重复分隔符压缩、根归一化；`..` 越出根与无前缀/空串显式 `VfsBadPath`。原型 `normalize_path` 的提升补全（归一化本体语义不变）。
- **resolve/join**：绝对直返 / 相对拼接 / 根拼接的组合归一化纯函数。
- **under_prefix**：段边界前缀判定（`/ab` 不在 `/a` 之下；字符串前缀判定不安全）。
- **VfsError**（裁决②）：裸 suberror `{ VfsBadPath(String) / VfsNotFound(String) / VfsIsMount(String) }`，每个 variant 携带**归一化后**路径；不引入 ErrCtx（差异 = 已裁决宿主降级面，见 module README 保真/降级表）。

## 契约来源

- INV-R1：`docs/moonbit-guide/07-porting-difficulties/nop-platform/07-serialization-and-resources.md` §2（对应 Java `ResourceHelper`/`IResourceLocator` 路径语义）。
- VfsError 裸 suberror 裁决：本计划 Draft Review Record 裁决②。

## 保真 / 降级

| 面 | Java 形态 | 本包形态 | 判定 |
| --- | --- | --- | --- |
| 路径归一化 | `ResourceHelper` 工具面 | `normalize`/`resolve`/`join` 纯函数 | 保真（INV-R1） |
| 错误定位 | Java 异常堆栈 | 路径文本载荷（无 ErrCtx） | 裁决②显式降级 |

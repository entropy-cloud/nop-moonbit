# 打包与发布（mooncakes.io）

> 何时读我：准备把 MoonBit 库发布到 mooncakes.io、打 tag/版本、或写 CI 发布流程时。
> 证据：`moon help {package,publish,deprecate}`（本机工具链 `[V]`）、`~/ai/moonbit/official/moonbit-docs`（`[S]`）。发布流程在本仓库**未实际执行**（需要账号与人工批准），相关结论标 `[U]`。

## 1. 发布前：清单元数据

`moon.mod`：

```moonbit
name = "owner/nop-moonbit"          // 全局唯一，发布后不可改
version = "0.1.0"                    // 语义化版本
readme = "README.mbt.md"
repository = "https://github.com/owner/nop-moonbit"
license = "Apache-2.0"               // 许可证是人的决定
keywords = ["dsl", "parser"]
description = "一句话说明"
// private = true                   // 需要受限访问时
```

- 每个版本一旦发布就不可变；升版本再发。
- `private = true` 请求受限可见性（由注册表检查权限）`[S]`。
- `README.mbt.md` 会随包展示，`mbt check` 代码块还会被测试。

## 2. 打包内容

```bash
moon package --list     # 查看会打包哪些文件
moon package            # 生成包
```

- 确认没有把 `_build/`、`.mooncakes/`、`_tmp/`、密钥、测试产物打进去。
- 打包内容默认遵循 `.gitignore` 规则；同一目录若有 `.moonignore`，则由 `.moonignore` 替代该目录的 `.gitignore`（不合并）。`_build/`（module 根）永远排除；默认排除以 `.` 开头的文件/目录。`moon package --list` 是查看最终清单的入口。

## 3. 账号与发布

```bash
moon register                  # 首次注册（交互）
moon login                     # 登录，凭据保存在本机
moon whoami                    # 当前身份

moon publish --dry-run         # 先验证，不创建 release
moon publish                   # 真正发布
```

- `--dry-run`：校验发布而不创建 release `[S]`。
- 发布前确保 `moon check --deny-warn`、`moon test --target all`、`moon fmt --check` 全绿。
- 依赖必须在 `moon.mod` 里声明并通过 `moon add` 解析。

## 4. 发布后

```bash
moon view owner/nop-moonbit --versions     # 查看已发布版本
moon search nop-moonbit                   # 搜索
moon deprecate owner/nop-moonbit --reason "use owner/new-name"   # 弃用所有版本
moon deprecate owner/nop-moonbit --undo    # 恢复
```

- 弃用不影响版本解析，但依赖方会看到警告 `[S]`。
- 已发布版本不能删除/改写（不要尝试）；用新版本修复。

## 5. 消费方

```bash
moon add owner/nop-moonbit@0.1.0
```

然后在 `moon.pkg` 里 `import { "owner/nop-moonbit" }`。

## 6. CI 发布

- 只在主分支 tag 时发布；凭据放 CI secret。
- 先 `moon publish --dry-run`，再 `moon publish`。
- 版本号从 tag 或 `moon.mod` 读取，二者必须一致。
- 本仓库的 `.github/workflows/check.yml` 目前只做检查，不含发布。

## 7. 检查清单

- [ ] `moon check --deny-warn` 通过
- [ ] `moon test --target all` 通过（记录 unsupported）
- [ ] `moon fmt --check` 通过
- [ ] `moon package --list` 内容干净
- [ ] `version` 已升、`name` 唯一
- [ ] README/LICENSE/描述齐全
- [ ] `moon publish --dry-run` 通过
- [ ] 人工批准后 `moon publish`

## 8. AI 常见错误

| 不要 | 要 |
| --- | --- |
| 改已发布版本的内容 | 升版本重发 |
| 没 `--dry-run` 直接发 | 先 dry-run |
| 手动编辑依赖版本 | `moon add` |
| 把构建产物打进包 | `moon package --list` 检查 |
| AI 自行决定许可证 | 留给人类 |
| 忘记 tag 与版本一致 | CI 校验 |

# 包、模块与构建

> 何时读我：新建 MoonBit 项目/包、改 `moon.mod`/`moon.pkg`、加依赖、选择后端、把 Maven/pnpm 工程映射过来，或遇到 `unused_package`、`package not imported` 一类错误时。
> 证据：`~/ai/moonbit/official/moonbit-docs/next/language/packages.md`、`~/ai/moonbit/official/moonbit-agent-guide/moonbit-agent-guide/SKILL.md`、`moon help`、本仓库实跑。`[V]` 实测、`[S]` 官方文档。

## 1. 三层模型

```
module   = 有 moon.mod 的目录（通常一个仓库）
package  = 有 moon.pkg 的目录（编译单元，像 Go package）
file     = .mbt/.mbt.md 源文件（只是包内的一段代码）
```

- **文件名不是命名空间**：包内任意文件可以互相引用，声明可以在文件间自由移动（G1）。
- **包名** = `moon.mod` 的 `name` + 相对路径。例如 `name = "entropy-cloud/nop-moonbit"` 下 `src/lib` 的包名是 `entropy-cloud/nop-moonbit/src/lib`。
- **没有 `moon.pkg` 的目录不是包**（G2）。
- 所有 `moon` 命令都在 module 根目录执行（或 `moon -C <dir>`）。

## 2. `moon.mod`（module 清单）

本仓库实际内容：

```moonbit
name = "entropy-cloud/nop-moonbit"
version = "0.1.0"
readme = "README.mbt.md"
repository = ""
keywords = []
preferred_target = "wasm"
description = "..."
```

常用字段 `[S]`：

| 字段 | 作用 |
| --- | --- |
| `name` | `owner/project`，决定所有包名前缀 |
| `version` | 语义化版本（发布用） |
| `preferred_target` | 默认后端：`wasm` / `wasm-gc` / `js` / `native` |
| `source` | 可选，源码根目录（默认 `.`） |
| `import { "owner/pkg@1.2.3", }` | 依赖块；用 `moon add`/`moon remove` 维护，不要手抄版本（G21） |
| `readme` / `repository` / `license` / `keywords` / `description` | 发布元数据 |

**嵌套 module**：子目录里再放 `moon.mod` 就是独立 module，父 module 的 `moon` 命令会跳过它。本仓库的 `examples/registry/` 就是这样隔离注册表依赖的 `[V]`。

## 3. `moon.pkg`（package 清单）

最小形式：至少一行注释（零字节空文件会使 `moon fmt` 的 format 基线 diff 失败）。

带导入与类型：

```moonbit
import {
  "entropy-cloud/nop-moonbit/src/lib",
  "moonbitlang/x/encoding" @enc,
}

import {
  "moonbitlang/core/quickcheck",
} for "test"

import {
  "moonbitlang/core/string",
} for "wbtest"

pkgtype(kind: "executable")
supported_targets = "native"
```

规则 `[S]`：

- `import { "module/pkg" }`：默认别名是路径最后一段；`@alias` 可覆盖。
- `for "test"`：只对 `_test.mbt` 生效；`for "wbtest"`：只对 `_wbtest.mbt` 生效。**`for` 写在 import 块的 `}` 之后**，不是写在包名后面（写错是解析错误）`[V]`。
- 内联 `test` 块属于包自身，看不到 `for "test"` 的导入 `[V]`。
- `pkgtype(kind: "library" | "executable" | "foreign_library")`：默认 library；可执行入口用 executable。
- `supported_targets = "native"`：整个包只在指定后端构建。
- `options(...)`：链接参数（`"link"`）、C stub（`"native-stub"`）、实验包（`"allow-experimental-packages"`）等。`allow-experimental-packages` 在当前工具链导入 `moonbitlang/core/async` 时并非必需（不写该选项直接可用）`[V]`；它只在依赖声明的实验包被拒时才需要。

## 4. 标准库

`moonbitlang/core` 随工具链分发，不需要写进依赖，但普通 core 包仍要在 `moon.pkg` 里 import 才能用别名 `[S]`：

```moonbit
import {
  "moonbitlang/core/json",
  "moonbitlang/core/encoding/utf8" @utf8,
}
```

查可用包：`moon ide doc "@json"`、`moon ide doc ""`；本地核心源码在 `~/.moon/lib/core`。

## 5. 依赖管理

```bash
moon update                    # 刷新注册表索引
moon add moonbitlang/x@0.5.10   # 添加依赖（写入 moon.mod）
moon remove moonbitlang/x      # 删除
moon tree                      # 依赖树
moon search json --limit 5      # 搜索包
moon view moonbitlang/async --versions
moon fetch moonbitlang/async@0.18.1   # 只读源码到 .repos/（不加入依赖）
```

- 依赖下载到 `.mooncakes/`（gitignore）。
- `moon fetch` 的 `.repos/` 也要 gitignore。

### 5.1 workspace 与嵌套 workspace（本仓实测）

- `moon.work` 的 `members` 列出同仓多个 module；工作区命令在仓库根运行，成员间依赖忽略 `@version`、按本地源码解析。
- **嵌套 workspace**：未发布且不入根 workspace 的独立嵌套 module（自含 `moon.mod`，根级命令跳过它）要消费同仓未发布兄弟 module 时，在该嵌套 module 目录自建 `moon.work`，members 用 **up-tree 相对路径**（如 `../../modules/nop-core`）——工作区支持 up-tree member 路径。反向路径不通：把未发布嵌套 module 写进根 module `import` 会使 registry 解析显式失败（`.mooncakes` 手工置放同样不行，仍查 registry index）。先例：`examples/nop-kernel/moon.work`。脆性：member 改名/移动使 up-tree 路径断链且根 CI 不跑嵌套 workspace——改名必须同步嵌套 members 表并成员级复跑。
- **moon.pkg 引用形态**：`"pkg" @alias` 后缀别名（以 `@alias` 限定访问）；`import { ... } for "test"` 测试限定块不触发主代码 unused liveness。测试文件内调用同包顶层函数仍须 `@包名.` 限定（`test_unqualified_package` 在 deny-warn 下报错）。
- **moon.pkg 空文件**（零字节）会使 `moon fmt` 对 format 基线 diff 失败——占位 moon.pkg 至少放一行注释，不要交付零字节文件。

## 6. 后端与目标

- 四个后端：`wasm`、`wasm-gc`、`js`、`native`；`moon build --target <t>`，`moon test --target all` `[V]`。
- 默认后端由 `preferred_target` 决定。
- 后端能力不同：宿主 I/O、async、panic 测试、C stub 都有后端限制；跨后端代码必须 `--target all` 验证（G18）。
- `#cfg(target="native")` 可按后端裁剪代码 `[S]`。

## 7. 构建产物与忽略

`.gitignore` 需要：

```
_build/
.mooncakes/
.moonagent/
target/
*.mbti          # 本仓库选择忽略 .mbti
.repos/
```

- `moon check`/`moon info` 生成 `pkg.generated.mbti`（公共接口摘要），不要手改 `[S]`。
- 构建产物在 `_build/<target>/<mode>/`。

## 8. 常见错误

| 错误 | 原因 | 修法 |
| --- | --- | --- |
| `unused_package` | `moon.pkg` 导入了没用的包或别名 | 删除 import 或真正使用 |
| `Cannot use @x: package x is not imported` | 用了别名但没在 `moon.pkg` 导入 | 加 import；注意 `for "test"` 不作用于内联测试 |
| `test_unqualified_package` | 黑盒测试没写 `@pkg.` | 限定公共符号（G3） |
| `Parsing error: unexpected token for` | `for "test"` 写进了 import 块内部 | 移到 `}` 之后 |
| `paths must name exactly changed...` | 构建/交付路径不一致 | 见对应工具说明 |
| `moon test -p contract` 计数/验证与预期不符 | `-p` 是前缀匹配：裸短名命中任意路径以它结尾/开头的包（如 `nop-cache/contract`） | 包级计数与验证一律用全限定名 `moon test -p <owner>/<module>/<pkg>`（`-p entropy-cloud/nop-ai/contract`） |
| 旧项目 `moon.mod.json` | legacy JSON 清单 | `moon fmt` 迁移到 `moon.mod`/`moon.pkg` |

## 9. Maven / pnpm 对照

| 原生态 | MoonBit |
| --- | --- |
| `pom.xml` / `build.gradle` | `moon.mod`（module）+ `moon.pkg`（package） |
| Maven module / npm workspace package | 子目录 package（各自 `moon.pkg`） |
| Maven Central / npm registry | mooncakes.io |
| `mvn dependency:tree` | `moon tree` |
| profiles / optional deps | `for "test"`、`supported_targets`、`#cfg` |
| `target/` | `_build/` |
| `node_modules/` | `.mooncakes/` |
| CI matrix | `moon test --target all` |

## 10. 决策清单

- 新代码放哪个包？→ 相关的已有包；没有就新建目录 + `moon.pkg`。
- 需要第三方库？→ `moon search`/`moon view` 后 `moon add`。
- 只在测试里用？→ `for "test"` / `for "wbtest"`（且只对对应测试文件生效）。
- 只在某个后端用？→ `supported_targets` 或 `#cfg`。
- 要隔离一个子工程？→ 子目录放自己的 `moon.mod`。
- 公共 API 变了？→ `moon info` 看 `.mbti` diff。

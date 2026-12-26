# nop-mqtt-codec

`entropy-cloud/nop-mqtt-codec` 是 nop 平台 MoonBit 移植的 MQTT v3.1.1 帧编解码 module：varint/fixed header 与帧编解码、PUBLISH 负载校验、topic 合法性/匹配/订阅 ACL 检查。

## 包布局（`source = "src"`）

根包即 `src/`（包 id `entropy-cloud/nop-mqtt-codec`），单包 5 文件：

- `contract.mbt`：帧编解码契约面与测试。
- `errors.mbt`：codec 错误模型。
- `frame.mbt`：varint/fixed header 解析与帧编码。
- `payload.mbt`：PUBLISH 负载校验。
- `topic.mbt`：topic 合法性/匹配与订阅 ACL。

依赖：零 nop 依赖；仅 MoonBit 标准库 `moonbitlang/core/json` 与 `moonbitlang/core/encoding/utf8`（写在 `src/moon.pkg` import 块，`moon.mod` 无 `import` 块），四后端可用。

## 契约来源

- 原型 `examples/prototypes/mqtt_codec/`（INV/WI31 契约注释随文件逐字沿用）。
- module 定位与依赖边：`docs/architecture/nop-moonbit-module-map.md` §2 行 7；发布要件：`docs/architecture/nop-moonbit-naming-and-packaging.md` §4/§6。

## 测试入口

```sh
export PATH="$HOME/.moon/bin:$PATH"
moon test --target all                                # workspace 全树四后端
cd modules/nop-mqtt-codec && moon test --target all   # 成员级四后端
```

包级 10 个 test 块（全在 `contract.mbt`），四后端绿。`moon check --deny-warn` 与 `moon fmt --check` 随 workspace 门禁执行。

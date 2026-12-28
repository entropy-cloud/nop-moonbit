# ISS-0053: MoonBit `Array::sort`/`sort_by` 疑似确定性误排序（wasm 后端）

- 发现：2026-12-28，nop-stream WI15 执行窗口（nef15-executor，冷启动独立复现）。
- 现象：黑盒上下文中 4 元素 String 数组 `Array::sort`/`sort_by` 排序不生效（确定性复现，
  非并发/时序噪声）；另 Int32 移位计数静默取模 32（`>> (56-i*8)` i≥4 错位）。
- 规避：src/model 携带包内 `insertion_sort`（指纹 canonical 序是字节稳定合同，必须不依
  赖平台 sort 行为）；移位处显式守卫。SHA-256 第三向量以 sha256sum 实测钉定。
- 待办：最小复现用例沉淀 + 上游 moonbit-compiler issue 链接后升级；在此之前**指纹/
  canonical 排序合同面一律用包内排序，禁用平台 sort**（先例面：nop-stream/src/model）。

# nop-auth/pathauth

HTTP 路径认证判定纯逻辑单包：`AuthFilterConfig`（上游 `io.nop.auth.core.filter.AuthFilterConfig` 可移植最小投影：publicPaths/authPaths/loginUrl/defaultPublic；cookie/redirect/service 编排面=宿主）+ `is_public_path`（上游 `isPublicPath` L167-192 判定序逐序同构：publicPaths→loginUrl `?query` 剥离精确相等→authPaths 反判→defaultPublic）+ `match_simple_pattern`（上游 `StringHelper.matchSimplePattern` L2150 五形态：exact/`xxx*` 前缀/`*xxx` 后缀/`*xxx*` 跨 `/` 子串/裸 `*`|`**` 全匹配，非正则）。12 test 钉死判定序矩阵与通配向量。纯函数不取 ctx（裁决⑥）。

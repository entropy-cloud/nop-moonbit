// cert

证书描述模型与校验规则包（上游 `io.nop.security.rsa.CertInfo` 探针证实纯描述：
commonName/organizationUnit/organization/locality/state/country/beginDate/endDate
+ toX500Name 字符串装配，无 DER 依赖）。DER/PEM 解析 = 宿主 FFI（教义红线），
CertInfo 由注入 loader 供给。

- `CertInfo`：上游八字段全保真（LocalDate → ISO `yyyy-MM-dd` 字符串承载）+
  **beyond-fidelity labeled 增列** `key_alg_name`/`serial`（上游无此二字段；为
  支撑白名单规则免 DER 解析而加，复审判定以此为据）。
- `to_x500_name`：`CN=…, OU=…, O=…, L=…, ST=…, C=…` 纯字符串装配（上游保真）。
- `iso_date_lex_cmp`：码点字典序（本工具链 String 内建序长度优先，显式实现——
  nop-vfs lex_cmp 同款先例）。
- `cert_expired`/`cert_not_yet_valid`：注入时钟（`now~ : String`）判定；
  endDate 当日仍有效（严格小于——上游 notAfter 边界的日期粒度投影）。
- `cert_alg_allowed`：算法名白名单（消费 labeled `key_alg_name`）。
- `CertLoader` trait（`pub(open)`）+ `InMemoryCertLoader` stub：注入供给面，
  真实解析 = 宿主 FFI 降级。
- 链序骨架校验 = beyond-fidelity 增列候选，本期不落（Draft Review 标注，宿主/Deferred）。

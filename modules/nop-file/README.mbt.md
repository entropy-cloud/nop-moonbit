# nop-file

`entropy-cloud/nop-file` 是 nop 平台 MoonBit 移植的文件元数据/去重哈希纯逻辑
core module（NopFileRecord 17 字段闭面 + SHA-256 完整性摘要 + originFileId
引用共享去重键投影 + PendingDedupCleanup 引用计数复验纯决策 + 纯校验面 +
FileErrors 7 码错误面）：上游 `nop-file/`（8 maven 子模块 api/app/codegen/
dao/meta/service/web + deploy/pom，main java 15，不含测试）可移植面为闭裁决
圈定的纯元数据/纯键面/纯校验面
（`docs/plans/nop-engines-formats/2026-12-28-4100-wi17-nop-file-plan.md`
Closed Adjudication (a)-(e)），其余为宿主面。

**探针锚（path@commit，ISS-0045 形）**：
`/Volumes/data2/app/nop-entropy-wt/nop-entropy-master/nop-file@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`
（40 位真值，为上游 HEAD `c2f1d097` 祖先，本执行亲验；另共享面
`nop-service-framework/nop-biz-file-core/`）。逐文件探针钉定：

| 探针文件 | 圈定面 |
| --- | --- |
| `nop-file/nop-file-dao/src/main/java/io/nop/file/dao/entity/_gen/_NopFileRecord.java` | 17 字段闭面 PROP_ID 1-17（(a)） |
| `nop-file/nop-file-dao/src/main/java/io/nop/file/dao/store/DaoResourceFileStore.java` | newPath 日期目录投影 L405-425 + 守卫 L400-406、checkMaxSize L254-258、SHA-256 摘要 L226-243 L262-270、PendingDedupCleanup L282-380、mime/TEMP 缺省 L200-207（(b)(c)） |
| `nop-service-framework/nop-biz-file-core/src/main/java/io/nop/file/core/FileErrors.java` | 7 码错误面 L32-55（(c)） |
| `nop-service-framework/nop-biz-file-core/src/main/java/io/nop/file/core/FileConstants.java` | PATH_UPLOAD/PATH_DOWNLOAD/BUCKET_PREFIX/TEMP_BIZ_OBJ_ID 常量（(c)） |
| `nop-file/nop-file-dao/src/test/java/io/nop/file/dao/store/TestDaoResourceFileStoreFileHash.java` | 哈希契约语义（同内容同 hash、变内容变 hash、`[0-9a-f]{64}` L46-48） |

**关键发现（闭裁决逐项）**：

- **fileHash 是完整性元数据，不是去重查找键**（(b)）：上游无 hash→fileId
  索引——saveFile 单写遍经 `DigestInputStream(newSha256Digest())` 计算
  SHA-256 写入 `fileHash`（PROP_ID 11）仅作落库完整性摘要（plan 2282
  [G9-04-01] 注释「persist the content SHA-256 digest into FILE_HASH」）；
  上游测试亦只锁定「摘要落库可查询，不涉及任何去重复用语义」。
- **去重键面 = originFileId 引用共享**（(b)）：save 时
  `setOriginFileId(fileId)`（首条记录即 origin），copy 共享同一
  originFileId/filePath；本面 `share_origin`/`shares_physical_file` 承载该
  投影（字节内容不重复）。
- **延迟清理纯决策**（(b)）：`PendingDedupCleanup`（grace
  `DEDUP_CLEANUP_GRACE_MILLIS=600_000`，重试上限
  `DEDUP_CLEANUP_MAX_ATTEMPTS=3`，同 filePath 重复登记幂等）——
  `refcount_reverify` 复验四态：refs>0 → Cancelled（并发 copy 已提交或删除
  事务回滚）、删成功 → Deleted、删失败 attempts++<3 → Retry、attempts≥3 →
  GiveUp（上游结构化 give-up 日志为宿主面）；调度器/ormTemplate 复验会话/
  物理删除 = 宿主。
- **日期目录投影注入日期**（(a)）：上游 `newPath` L405-425 用
  `DateHelper.currentDate()` 取宿主时钟——MoonBit 侧 `date_dir_path` 以
  year/month/day 注入参数保持纯函数；格式
  `/{bizObjName}/{yyyy}/{MM}/{dd}/{fileId}[.{ext}]`（keepFileExt 缺省 true）。

**降级/宿主面**：

| 面 | 处置 |
| --- | --- |
| 上传/下载 IO（saveFile InputStream/DigestInputStream/LimitedInputStream 写遍、getFileResource） | 宿主（闭裁决 (e)） |
| 文件存储（resourceStore.saveResource/temp 资源/物理删除与清理调度 executor） | 宿主 |
| 流式分块哈希（chunked/streaming digest） | 宿主或后续——本面为全量字节注入 `compute_file_hash` |
| fileHash→fileId 去重索引 | 上游不存在——本面不建模（宿主或后续如需自行承载） |
| web/dao 持久化（daoProvider/QueryBean）/app/codegen | 宿主（nop-file-web main java=0，app 仅 NopFileApplication 启动类） |
| DynamicOrmEntity/PROP_ID_TO_NAME 机制面 | 宿主 ORM（仅取 17 字段闭面） |
| bucket 路由（getBucketName/BUCKET_PREFIX 拼接） | 宿主配置（上游基实现返回 null；常量已钉） |
| ErrorCode .param() 参数机制 | 消息文本载荷折叠（README/错误注释载逐变体映射） |
| ERR_FILE_INVALID_FILE_EXT（store 本地码）与 ERR_FILE_NOT_ALLOW_FILE_EXT（FileErrors 码） | 折叠到 ENotAllowedFileExt 单变体（7 码闭面优先，注释载双码来源） |
| ERR_FILE_DIGEST_NOT_AVAILABLE（L82-83 算法缺失防御码） | 手写 SHA-256 无算法缺失面——自然消失 |
| date-dir 上游同函数内 DateHelper.currentDate() | 注入日期参数（纯函数化，非降级） |
| WI5 DELTA 残留：内容字节存取/VFS | 本 WI 增 NopFileRecord 元数据生命周期 + originFileId 去重键面块（model_wbtest） | 宿主 |

**零 import（闭裁决 (d)）**：moon.mod 按 owner 行（module map §6.5）声明
nop-core，包级实测零消费——WI11「声明未消费」口径登记（先例
WI12/WI13/WI14/WI15/WI16）。SHA-256 为包内手写移植（nop-stream
`src/model/sha256.mbt` 先例 @ WI15，FIPS 180-4 向量测试在案），零 @crypto。

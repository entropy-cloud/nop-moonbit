# src/model — 17 字段闭面 + 去重哈希/键投影 + 纯校验面 + 错误面

上游只读探针锚：`nop-file/nop-file-dao/.../dao/entity/_gen/_NopFileRecord.java`
+ `nop-file/nop-file-dao/.../dao/store/DaoResourceFileStore.java` +
`nop-service-framework/nop-biz-file-core/.../core/{FileErrors,FileConstants}.java`
@5b0e96ca。

- 记录闭面（INV-F1）：FileRecord 17 字段逐一镜像 `_NopFileRecord.java`
  PROP_ID 1-17（fileId PK … remark）；`prop_name_of_id` 闭链 +
  `PROP_ID_*` 常量；DynamicOrmEntity 机制面 = 宿主。
- 哈希面（INV-F2）：`compute_file_hash(bytes)` 手写 SHA-256（FIPS 180-4，
  nop-stream 先例移植）→ 小写 64 hex——**完整性元数据写 fileHash 字段
  （PROP_ID 11），非去重查找键**（上游无 hash→fileId 索引）；流式分块 = 宿主。
- 去重键面（INV-F3）：`share_origin`（save originFileId=fileId / copy 共享
  originFileId·filePath·fileHash，copy-of-copy 不改链）+
  `shares_physical_file`（originFileId 相等即同物理文件）。
- 复验决策（INV-F4）：`PendingDedupCleanup`（grace 600_000ms、重试上限 3
  常量）+ `grace_expired` + `refcount_reverify` 四态纯决策
  （Cancelled/Deleted/Retry/GiveUp，attempts 递增语义同上游
  retryOrGiveUpDedupCleanup）；调度/复验会话/物理删除 = 宿主。
- 日期目录投影（INV-F5）：`date_dir_path(..., year, month, day)` 纯函数
  （注入日期替代上游 DateHelper.currentDate()），格式
  `/{bizObjName}/{yyyy}/{MM}/{dd}/{fileId}[.{ext}]`，守卫显式失败。
- 纯校验面（INV-F6）：`check_max_size`（max>0 && length>max 显式抛）、
  `is_simple_var_name`（字母/`_` 起始标识符形）、`is_valid_file_ext`
  （`[A-Za-z0-9]+`，空 ext 合法）、`default_mime_type`（空 →
  application/octet-stream）、`effective_biz_obj_id`（空 →
  TEMP_BIZ_OBJ_ID="__TEMP__"）、`is_hex_hash_64`（64 小写 hex 形）。
- 错误/常量面（INV-F7）：FileError 7 变体 suberror 镜像 FileErrors L32-55
  （参数折叠注释载）+ FileConstants 子集常量。
- 零 import（INV-F8，闭裁决 (d)）：moon.mod 声明 nop-core 按 owner 行，
  包级实测零消费（WI11「声明未消费」登记）；SHA-256 包内手写零 @crypto。

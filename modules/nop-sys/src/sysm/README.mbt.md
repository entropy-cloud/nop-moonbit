# sysm 包

系统支撑模型投影包：数据字典 / i18n / Maker-Checker / 分布式锁。契约来源：
`nop-sys-dao/src/main/java/io/nop/sys/dao/` 下 entity/_gen 五实体 +
dict/SysDictLoader + i18n/SysI18nMessageLoader + lock/ 两文件
（探针 `.../nop-entropy-master@5b0e96ca2489a6df411fd9bd87d782e1d67149e2`）。

- `Dict`/`DictOption`（INV-D1~D3）：扁平两层无层级；`validate_dict`
  重复 value/空名显式拒绝；`effective_options` deprecated 过滤投影。
- `I18nEntry`/`I18nBuckets`（INV-I1~I3）：(i18nKey,i18nLocale,value) 三元组
  locale 分桶注册；缺 locale 默认回退 = 宿主 I18nMessageManager，不臆造。
- `MakerCheckerRecord`（INV-M1~M5）：23-prop 闭面；**状态集
  PENDING→APPROVED/REJECTED 与 SoD maker≠checker 守卫为本裁决投影**——
  上游 status 为裸 int（无 enum），checker 批复侧上游未实现；REJECTED
  携带 cancelAction/cbErrCode/ceErrMsg 回调投影。
- `LockRecord`（INV-L1~L6）：lease=holderId+expireAt；fencing=version 单调
  + holderId 条件续约/释放（C2-001/C2-002）；resourceId=group+"/"+name；
  锁获取/释放线程 = 宿主。

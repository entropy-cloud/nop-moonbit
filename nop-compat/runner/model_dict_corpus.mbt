/// inventory `dict` family 全量语料（311 items = src 156 +
/// 构建副本 155（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct DictCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 dict_text_0
let dict_text_0 : String = "locale: zh-CN\n" +
  "options:\n" +
  "  - value: generic-type\n" +
  "    label: Java泛型类型\n" +
  ""

///|
///文本常量 dict_text_1
let dict_text_1 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 压缩类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 全量\n" +
  "    value: 10\n" +
  "    description: 全量压缩\n" +
  "  \n" +
  "  - label: 增量\n" +
  "    value: 20\n" +
  "    description: 增量压缩\n" +
  "  "

///|
///文本常量 dict_text_2
let dict_text_2 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 配置类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 文本\n" +
  "    value: 001\n" +
  "    description: 字符串类型配置\n" +
  "  \n" +
  "  - label: 数值\n" +
  "    value: 002\n" +
  "    description: 数字类型配置\n" +
  "  \n" +
  "  - label: 布尔\n" +
  "    value: 003\n" +
  "    description: 真假值配置\n" +
  "  "

///|
///文本常量 dict_text_3
let dict_text_3 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 事件类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 创建\n" +
  "    value: 10\n" +
  "    description: 会话创建事件\n" +
  "  \n" +
  "  - label: 启动\n" +
  "    value: 20\n" +
  "    description: 会话启动事件\n" +
  "  \n" +
  "  - label: 结束\n" +
  "    value: 30\n" +
  "    description: 会话结束事件\n" +
  "  \n" +
  "  - label: 失败\n" +
  "    value: 40\n" +
  "    description: 会话失败事件\n" +
  "  \n" +
  "  - label: 压缩\n" +
  "    value: 50\n" +
  "    description: 上下文压缩事件\n" +
  "  \n" +
  "  - label: 归档\n" +
  "    value: 60\n" +
  "    description: 会话归档事件\n" +
  "  "

///|
///文本常量 dict_text_4
let dict_text_4 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 文件格式\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 纯文本\n" +
  "    value: 001\n" +
  "    description: 无格式文本\n" +
  "  \n" +
  "  - label: Markdown\n" +
  "    value: 002\n" +
  "    description: Markdown格式\n" +
  "  "

///|
///文本常量 dict_text_5
let dict_text_5 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 输入投递方式\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 立即投递\n" +
  "    value: 10\n" +
  "    description: 立即投递\n" +
  "  \n" +
  "  - label: 排队\n" +
  "    value: 20\n" +
  "    description: 排队投递\n" +
  "  "

///|
///文本常量 dict_text_6
let dict_text_6 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 消息类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 用户\n" +
  "    value: 10\n" +
  "    description: 用户输入消息\n" +
  "  \n" +
  "  - label: 助手\n" +
  "    value: 20\n" +
  "    description: AI回复消息\n" +
  "  \n" +
  "  - label: 压缩\n" +
  "    value: 30\n" +
  "    description: 上下文压缩摘要\n" +
  "  \n" +
  "  - label: Shell\n" +
  "    value: 40\n" +
  "    description: Shell命令执行结果\n" +
  "  \n" +
  "  - label: 合成\n" +
  "    value: 50\n" +
  "    description: 系统合成的中间消息\n" +
  "  \n" +
  "  - label: 系统\n" +
  "    value: 60\n" +
  "    description: 系统级消息\n" +
  "  \n" +
  "  - label: Agent切换\n" +
  "    value: 70\n" +
  "    description: Agent切换消息\n" +
  "  \n" +
  "  - label: 模型切换\n" +
  "    value: 80\n" +
  "    description: 模型切换消息\n" +
  "  "

///|
///文本常量 dict_text_7
let dict_text_7 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: AI供应商\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: OpenAI\n" +
  "    value: 001\n" +
  "    description: OpenAI服务\n" +
  "  \n" +
  "  - label: Claude\n" +
  "    value: 002\n" +
  "    description: Claude服务\n" +
  "  \n" +
  "  - label: 本地模型\n" +
  "    value: 003\n" +
  "    description: 本地部署模型\n" +
  "  "

///|
///文本常量 dict_text_8
let dict_text_8 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 模块类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: ORM模块\n" +
  "    value: 001\n" +
  "    description: 数据库模型\n" +
  "  \n" +
  "  - label: API模块\n" +
  "    value: 002\n" +
  "    description: 服务接口\n" +
  "  \n" +
  "  - label: UI模块\n" +
  "    value: 003\n" +
  "    description: 页面定义\n" +
  "  "

///|
///文本常量 dict_text_9
let dict_text_9 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 项目语言\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: Java\n" +
  "    value: 001\n" +
  "    description: Java语言项目\n" +
  "  \n" +
  "  - label: Python\n" +
  "    value: 002\n" +
  "    description: Python语言项目\n" +
  "  \n" +
  "  - label: JavaScript\n" +
  "    value: 003\n" +
  "    description: JavaScript/TypeScript项目\n" +
  "  \n" +
  "  - label: Go\n" +
  "    value: 004\n" +
  "    description: Go语言项目\n" +
  "  \n" +
  "  - label: C#\n" +
  "    value: 005\n" +
  "    description: C#语言项目\n" +
  "  \n" +
  "  - label: C++\n" +
  "    value: 006\n" +
  "    description: C++语言项目\n" +
  "  \n" +
  "  - label: 其他语言\n" +
  "    value: 007\n" +
  "    description: 其他编程语言\n" +
  "  "

///|
///文本常量 dict_text_10
let dict_text_10 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 需求类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 总览\n" +
  "    value: 001\n" +
  "    description: 需求概览\n" +
  "  \n" +
  "  - label: 模块\n" +
  "    value: 002\n" +
  "    description: 功能模块需求\n" +
  "  \n" +
  "  - label: 用例\n" +
  "    value: 003\n" +
  "    description: 测试用例需求\n" +
  "  "

///|
///文本常量 dict_text_11
let dict_text_11 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 规则类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 编码规范\n" +
  "    value: 001\n" +
  "    description: 代码格式和命名规则\n" +
  "  \n" +
  "  - label: 安全规则\n" +
  "    value: 002\n" +
  "    description: 安全检测和防护规则\n" +
  "  \n" +
  "  - label: 性能规则\n" +
  "    value: 003\n" +
  "    description: 性能优化规则\n" +
  "  \n" +
  "  - label: 架构规则\n" +
  "    value: 004\n" +
  "    description: 系统架构约束\n" +
  "  \n" +
  "  - label: 自定义规则\n" +
  "    value: 005\n" +
  "    description: 用户自定义规则\n" +
  "  "

///|
///文本常量 dict_text_12
let dict_text_12 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 会话状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 10\n" +
  "    description: 会话已创建\n" +
  "  \n" +
  "  - label: 运行中\n" +
  "    value: 20\n" +
  "    description: 会话运行中\n" +
  "  \n" +
  "  - label: 空闲\n" +
  "    value: 30\n" +
  "    description: 会话空闲\n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 40\n" +
  "    description: 会话已完成\n" +
  "  \n" +
  "  - label: 失败\n" +
  "    value: 50\n" +
  "    description: 会话失败\n" +
  "  \n" +
  "  - label: 已停止\n" +
  "    value: 60\n" +
  "    description: 会话已停止\n" +
  "  "

///|
///文本常量 dict_text_13
let dict_text_13 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 状态类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 草稿\n" +
  "    value: 001\n" +
  "    description: 可编辑状态\n" +
  "  \n" +
  "  - label: 初步定稿\n" +
  "    value: 002\n" +
  "    description: 需人工确认\n" +
  "  \n" +
  "  - label: 最终定稿\n" +
  "    value: 003\n" +
  "    description: 不可修改状态\n" +
  "  "

///|
///文本常量 dict_text_14
let dict_text_14 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 待办优先级\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 高\n" +
  "    value: 10\n" +
  "    description: 高优先级\n" +
  "  \n" +
  "  - label: 中\n" +
  "    value: 20\n" +
  "    description: 中优先级\n" +
  "  \n" +
  "  - label: 低\n" +
  "    value: 30\n" +
  "    description: 低优先级\n" +
  "  "

///|
///文本常量 dict_text_15
let dict_text_15 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 待办状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 待处理\n" +
  "    value: 10\n" +
  "    description: 待处理\n" +
  "  \n" +
  "  - label: 进行中\n" +
  "    value: 20\n" +
  "    description: 进行中\n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 30\n" +
  "    description: 已完成\n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 40\n" +
  "    description: 已取消\n" +
  "  "

///|
///文本常量 dict_text_16
let dict_text_16 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 批处理任务状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 10\n" +
  "    description: 正在执行\n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 20\n" +
  "    description: 临时挂起\n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 30\n" +
  "    description: 正常结束\n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 40\n" +
  "    description: 异常结束\n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 50\n" +
  "    description: 取消执行\n" +
  "  \n" +
  "  - label: 已终止\n" +
  "    value: 60\n" +
  "    description: 强制终止\n" +
  "  "

///|
///文本常量 dict_text_17
let dict_text_17 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 访问修饰符\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 符号的访问级别\n" +
  "options:\n" +
  "\n" +
  "  - label: 公开\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 受保护\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 私有\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 包私有\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 内部\n" +
  "    value: 41\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 无修饰符\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_18
let dict_text_18 : String = "label: 调用链方向\n" +
  "name: code/call_direction\n" +
  "valueType: string\n" +
  "options:\n" +
  "  - code: callers\n" +
  "    label: 调用者\n" +
  "    value: \"10\"\n" +
  "  - code: callees\n" +
  "    label: 被调用者\n" +
  "    value: \"20\"\n" +
  "  - code: both\n" +
  "    label: 双向\n" +
  "    value: \"30\"\n" +
  ""

///|
///文本常量 dict_text_19
let dict_text_19 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 调用类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 方法调用类型。CONSTRUCTOR 为构造函数调用，其余值为被调用方法的返回类型描述（如 void、String 等），属自由文本\n" +
  "options:\n" +
  "\n" +
  "  - label: 构造函数调用\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_20
let dict_text_20 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据流类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 过程内数据流边类型\n" +
  "options:\n" +
  "\n" +
  "  - label: 赋值\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 参数传递\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 返回\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 字段访问\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_21
let dict_text_21 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 定义点类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 数据流定义点类别\n" +
  "options:\n" +
  "\n" +
  "  - label: 字面量\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 参数\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 字段\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 局部变量\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_22
let dict_text_22 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 资源依赖边类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 资源级依赖边的类型（NopResourceDependency.edgeType）。delta-override: Delta 层覆盖 Base 模型；x-extends: x:extends 差量继承（含 x:gen-extends 编译期继承链）；include: XPL c:include 引用；import: xlib 等导入引用；biz-ref: view/flux 调用 @BizQuery/@BizMethod；orm-ref: xbiz/@BizLoader 触达 orm 实体/字段；loader-ref: 模型加载期显式加载的路径依赖；module-depends: app.module.yaml dependsOn\n" +
  "options:\n" +
  "\n" +
  "  - label: Delta覆盖\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 差量继承\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 包含引用\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 导入引用\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 业务引用\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: ORM字段引用\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 加载依赖\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 模块依赖\n" +
  "    value: 80\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 过程流\n" +
  "    value: 90\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_23
let dict_text_23 : String = "label: 继承方向\n" +
  "name: code/hierarchy_direction\n" +
  "valueType: string\n" +
  "options:\n" +
  "  - code: super\n" +
  "    label: 父类型\n" +
  "    value: \"10\"\n" +
  "  - code: sub\n" +
  "    label: 子类型\n" +
  "    value: \"20\"\n" +
  "  - code: both\n" +
  "    label: 双向\n" +
  "    value: \"30\"\n" +
  ""

///|
///文本常量 dict_text_24
let dict_text_24 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 索引状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 索引状态\n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 索引中\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 就绪\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 错误\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已检测\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_25
let dict_text_25 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 编程语言\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 编程语言类型\n" +
  "options:\n" +
  "\n" +
  "  - label: Java\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Python\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: TypeScript\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: JavaScript\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Go\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Rust\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: C#\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_26
let dict_text_26 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 图度量类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 全局图算法物化结果的度量类型\n" +
  "options:\n" +
  "\n" +
  "  - label: 社区归属\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 介数中心性\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: PageRank\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 入口点评分\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 枢纽度数\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 社区信息\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 图汇总\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_27
let dict_text_27 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 边来源\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 关系边的数据来源方式\n" +
  "options:\n" +
  "\n" +
  "  - value: AST_EXTRACTION\n" +
  "    label: AST提取\n" +
  "    description: 通过AST解析直接提取的关系\n" +
  "\n" +
  "  - value: SYMBOL_SOLVER\n" +
  "    label: 符号解析\n" +
  "    description: 通过符号解析器（Symbol Solver）推断的关系\n" +
  "\n" +
  "  - value: HEURISTIC\n" +
  "    label: 启发式推断\n" +
  "    description: 通过启发式规则（如接口实现、事件监听）推断的关系\n" +
  "\n" +
  "  - value: FRAMEWORK_INFERENCE\n" +
  "    label: 框架推断\n" +
  "    description: 通过框架约定（如Spring注解模式）推断的关系\n" +
  "\n" +
  "  - value: MANUAL\n" +
  "    label: 手动标记\n" +
  "    description: 由用户手动添加的关系\n" +
  ""

///|
///文本常量 dict_text_28
let dict_text_28 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 引用类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 符号引用的类型\n" +
  "options:\n" +
  "\n" +
  "  - label: \"读取（档位见 metadata.usage:v1.readDegree）\"\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: \"写入（原因见 metadata.usage:v1.writeReason）\"\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 调用\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 类型引用\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 继承\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实现\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 注解\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 导入\n" +
  "    value: 80\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 重写\n" +
  "    value: 90\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 变量类型\n" +
  "    value: 100\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实例化\n" +
  "    value: 110\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 被测试\n" +
  "    value: 120\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 引用\n" +
  "    value: 130\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 返回类型\n" +
  "    value: 140\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 路由跳转\n" +
  "    value: 150\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_29
let dict_text_29 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 继承关系类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 类型继承关系\n" +
  "options:\n" +
  "\n" +
  "  - label: 继承\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实现\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 混入\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_30
let dict_text_30 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 语义关系类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 符号间语义关系类型\n" +
  "options:\n" +
  "\n" +
  "  - label: 语义相似\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 概念相关\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 解决同一问题\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实现模式\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 替代方案\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 被文档记录\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 原因说明\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 跨语言对等\n" +
  "    value: 80\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 属性引用\n" +
  "    value: 90\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_31
let dict_text_31 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 符号类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 代码符号类型枚举\n" +
  "options:\n" +
  "\n" +
  "  - label: 类\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 接口\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 枚举\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 注解类型\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 类型别名\n" +
  "    value: 45\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Mixin\n" +
  "    value: 46\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 装饰器\n" +
  "    value: 47\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 方法\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 函数\n" +
  "    value: 55\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 构造器\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 字段\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 常量\n" +
  "    value: 80\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 命名空间\n" +
  "    value: 90\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 参数\n" +
  "    value: 95\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 局部变量\n" +
  "    value: 96\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 类型参数\n" +
  "    value: 97\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 导入\n" +
  "    value: 98\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 路由\n" +
  "    value: 100\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 资源\n" +
  "    value: 101\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 页面模型\n" +
  "    value: 102\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 业务模型\n" +
  "    value: 103\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实体元模型\n" +
  "    value: 104\n" +
  "    description: \n" +
  "  \n" +
  "  - label: ORM实体\n" +
  "    value: 105\n" +
  "    description: \n" +
  "  \n" +
  "  - label: ORM字段\n" +
  "    value: 106\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Flux页面\n" +
  "    value: 107\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 标签库标签\n" +
  "    value: 108\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 业务方法\n" +
  "    value: 109\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 外部节点\n" +
  "    value: 110\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 逻辑属性\n" +
  "    value: 111\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 配置变量\n" +
  "    value: 112\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_32
let dict_text_32 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 未解析引用状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 未解析引用的重解析状态\n" +
  "options:\n" +
  "\n" +
  "  - label: 待重解析\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已解析\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已放弃\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_33
let dict_text_33 : String = "label: 凭证归属\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 系统级\n" +
  "    value: system\n" +
  "  - label: 用户级\n" +
  "    value: user\n" +
  ""

///|
///文本常量 dict_text_34
let dict_text_34 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 告警聚合方式\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 无\n" +
  "    value: none\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 首行\n" +
  "    value: first\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 求和\n" +
  "    value: sum\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 平均\n" +
  "    value: avg\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 最小\n" +
  "    value: min\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 最大\n" +
  "    value: max\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 计数\n" +
  "    value: count\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_35
let dict_text_35 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 告警操作符\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 大于\n" +
  "    value: gt\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 大于等于\n" +
  "    value: gte\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 小于\n" +
  "    value: lt\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 小于等于\n" +
  "    value: lte\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 等于\n" +
  "    value: eq\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 不等于\n" +
  "    value: neq\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 介于\n" +
  "    value: between\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_36
let dict_text_36 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 告警状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 正常\n" +
  "    value: OK\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已触发\n" +
  "    value: TRIGGERED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_37
let dict_text_37 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 会话消息角色\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 用户\n" +
  "    value: user\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 助手\n" +
  "    value: assistant\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_38
let dict_text_38 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 看板类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 看板\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 报表\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_39
let dict_text_39 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 报告交付状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 待执行\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 成功\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 失败\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已跳过\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_40
let dict_text_40 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 导出格式\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: CSV\n" +
  "    value: csv\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Excel\n" +
  "    value: xlsx\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_41
let dict_text_41 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 导出来源\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 面板\n" +
  "    value: panel\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 看板\n" +
  "    value: dashboard\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_42
let dict_text_42 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 导出任务状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 待执行\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 成功\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 失败\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_43
let dict_text_43 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 通知渠道\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 邮件\n" +
  "    value: email\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 即时消息\n" +
  "    value: im\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_44
let dict_text_44 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 面板类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 图表\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 表格\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 指标\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 文本\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 容器\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 透视表\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 地图\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 内嵌页面\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_45
let dict_text_45 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 发布状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 草稿\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已发布\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_46
let dict_text_46 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 报告任务状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已禁用\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已启用\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_47
let dict_text_47 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 报告触发来源\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 定时触发\n" +
  "    value: schedule\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 手动触发\n" +
  "    value: manual\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_48
let dict_text_48 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 大屏适配模式\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 高度优先\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 整体铺满\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 保持原始\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_49
let dict_text_49 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 路由状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未路由\n" +
  "    value: NOT_ROUTED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已路由\n" +
  "    value: ROUTED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 错误路由\n" +
  "    value: MISROUTED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_50
let dict_text_50 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 运输状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未接收\n" +
  "    value: NOT_RECEIVED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已到港\n" +
  "    value: IN_PORT\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已装货\n" +
  "    value: ONBOARD_CARRIER\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已认领\n" +
  "    value: CLAIMED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 未知\n" +
  "    value: UNKNOWN\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_51
let dict_text_51 : String = "options:\n" +
  "  - value: node\n" +
  "    label: Normal Node\n" +
  "  - value: leaf\n" +
  "    label: Leaf Node\n" +
  ""

///|
///文本常量 dict_text_52
let dict_text_52 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 应用状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未发布\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已发布\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_53
let dict_text_53 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 实体存储类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 虚拟表\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实体表\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_54
let dict_text_54 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 函数类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 查询\n" +
  "    value: query\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 修改\n" +
  "    value: mutation\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 订阅\n" +
  "    value: subscription\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 加载器\n" +
  "    value: loader\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_55
let dict_text_55 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 模块状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未发布\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已发布\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_56
let dict_text_56 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 页面类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 百度AMIS\n" +
  "    value: AMIS\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 华为OpenTiny\n" +
  "    value: OpenTiny\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 阿里Formily\n" +
  "    value: Formily\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_57
let dict_text_57 : String = "label: 脚本语言\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description:\n" +
  "options:\n" +
  "\n" +
  "  - label: XPL\n" +
  "    value: xpl\n" +
  "    description:\n" +
  "\n" +
  "  - label: Java\n" +
  "    value: java\n" +
  "    description:\n" +
  ""

///|
///文本常量 dict_text_58
let dict_text_58 : String = "label: 编码器\n" +
  "locale: zh-CN\n" +
  "description: 解析和生成Record所使用的编解码器, 在FieldCodecRegistry中注册\n" +
  "static: true\n" +
  "options:\n" +
  "  - label: 固定长度字符串，右填充\n" +
  "    value: FLS\n" +
  "  - label: 固定长度字符串，左填充\n" +
  "    value: FLS-LP\n" +
  "  - label: 固定长度数字字符串，左补0\n" +
  "    value: FLA-INT-L0\n" +
  "  - label: 固定长度日期字符串，左补0\n" +
  "    value: FLA-DATE\n" +
  "  - label: 字节\n" +
  "    value: u1\n" +
  "  - label: 有符号短整型，大端\n" +
  "    value: s2be\n" +
  "  - label: 无符号短整型，大端\n" +
  "    value: u2be\n" +
  "  - label: 有符号整型，大端\n" +
  "    value: s4be\n" +
  "  - label: 无符号整型，大端\n" +
  "    value: u4be\n" +
  "  - label: 无符号长整型，大端\n" +
  "    value: u8be\n" +
  "  - label: 有符号长整型，大端\n" +
  "    value: s8be\n" +
  "  - label: 单精度浮点数，大端\n" +
  "    value: f4be\n" +
  "  - label: 双精度浮点数，大端\n" +
  "    value: f8be\n" +
  "  - label: 有符号短整型，小端\n" +
  "    value: s2le\n" +
  "  - label: 无符号短整型，小端\n" +
  "    value: u2le\n" +
  "  - label: 有符号整型，小端\n" +
  "    value: s4le\n" +
  "  - label: 无符号整型，小端\n" +
  "    value: u4le\n" +
  "  - label: 有符号长整型，小端\n" +
  "    value: s8le\n" +
  "  - label: 无符号长整型，小端\n" +
  "    value: u8le\n" +
  "  - label: 单精度浮点数，小端\n" +
  "    value: f4le\n" +
  "  - label: 双精度浮点数，小端\n" +
  "    value: f8le"

///|
///文本常量 dict_text_59
let dict_text_59 : String = "label: 页面类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 百度AMIS\n" +
  "    value: AMIS\n" +
  "  - label: 阿里Formily\n" +
  "    value: Formily\n" +
  "  - label: 华为OpenTiny\n" +
  "    value: OpenTiny"

///|
///文本常量 dict_text_60
let dict_text_60 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 阻塞策略\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 丢弃\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 覆盖\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 并行\n" +
  "    value: 3\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 恢复\n" +
  "    value: 4\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_61
let dict_text_61 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 派发模式\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 单任务\n" +
  "    value: single\n" +
  "    description: 默认模式，单 task 竞争认领（DefaultJobTaskBuilder），不参与 executorKind 路由（plan 339：dispatchMode 为 coordinator 侧唯一路由键）\n" +
  "\n" +
  "  - label: 分片\n" +
  "    value: partition\n" +
  "    description: 按 worker weight 切分 hash range，每个 worker 一个 task\n" +
  "\n" +
  "  - label: 广播\n" +
  "    value: broadcast\n" +
  "    description: 每个 healthy 实例一个 task（1:1 广播）\n" +
  "\n" +
  "  - label: 最优匹配\n" +
  "    value: bestFit\n" +
  "    description: dispatcher 侧负载感知派发，显式指定 worker（least-loaded/spread 策略：选最闲 worker，详见 LeastLoadedStrategy）\n" +
  "\n" +
  ""

///|
///文本常量 dict_text_62
let dict_text_62 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 执行器类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 测试执行器\n" +
  "    value: test\n" +
  "    description: 仅用于测试/调试的本地执行器\n" +
  "  \n" +
  "  - label: RPC执行器\n" +
  "    value: rpc\n" +
  "    description: 将 fire 投递给 worker 侧 RPC 执行器（nopJobInvoker_rpc）\n" +
  "  \n" +
  "  - label: 远程轮询执行器\n" +
  "    value: rpcPoll\n" +
  "    description: 三段式远程执行（start/poll/cancel，nopJobInvoker_rpcPoll），适用于长任务（longTask），worker 零 DB 依赖\n" +
  "  "

///|
///文本常量 dict_text_63
let dict_text_63 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 触发批次状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 等待分发\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 分发中\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行成功\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行失败\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行超时\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_64
let dict_text_64 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 日志级别\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: 执行日志级别（与 SLF4J/logback 级别语义对齐）\n" +
  "options:\n" +
  "\n" +
  "  - label: TRACE\n" +
  "    value: 10\n" +
  "    description: 跟踪级\n" +
  "\n" +
  "  - label: DEBUG\n" +
  "    value: 20\n" +
  "    description: 调试级\n" +
  "\n" +
  "  - label: INFO\n" +
  "    value: 30\n" +
  "    description: 信息级\n" +
  "\n" +
  "  - label: WARN\n" +
  "    value: 40\n" +
  "    description: 警告级\n" +
  "\n" +
  "  - label: ERROR\n" +
  "    value: 50\n" +
  "    description: 错误级\n" +
  ""

///|
///文本常量 dict_text_65
let dict_text_65 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 锚点周期单位\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 天\n" +
  "    value: day\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 周\n" +
  "    value: week\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_66
let dict_text_66 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 调度状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已禁用\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已启用\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已归档\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_67
let dict_text_67 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 执行任务状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 等待执行\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已认领\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 可疑\n" +
  "    value: 15\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行成功\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行失败\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行超时\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_68
let dict_text_68 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 触发来源\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 定时触发\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 手工触发\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 恢复触发\n" +
  "    value: 3\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_69
let dict_text_69 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 触发器类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: CRON\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 固定频率\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 固定延时\n" +
  "    value: 3\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 单次执行\n" +
  "    value: 4\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_70
let dict_text_70 : String = "label: 状态\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 启用\n" +
  "    value: 1\n" +
  "  - label: 停用\n" +
  "    value: 0"

///|
///文本常量 dict_text_71
let dict_text_71 : String = "label: 是否\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 否\n" +
  "    value: 0\n" +
  "  - label: 是\n" +
  "    value: 1"

///|
///文本常量 dict_text_72
let dict_text_72 : String = "label: 可选语言\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 中文\n" +
  "    value: zh-CN\n" +
  "  - label: 英文\n" +
  "    value: en"

///|
///文本常量 dict_text_73
let dict_text_73 : String = "label: 实体关系类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 一对多\n" +
  "    value: to-many\n" +
  "  - label: 多对一或一对一\n" +
  "    value: to-one"

///|
///文本常量 dict_text_74
let dict_text_74 : String = "label: 比较操作符\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 等于\n" +
  "    value: eq\n" +
  "  - label: 不等于\n" +
  "    value: ne\n" +
  "  - label: 大于\n" +
  "    value: gt\n" +
  "  - label: 大于等于\n" +
  "    value: ge\n" +
  "  - label: 小于等于\n" +
  "    value: le\n" +
  "  - label: 包含\n" +
  "    value: contains\n" +
  "  - label: 以...开始\n" +
  "    value: startsWith\n" +
  "  - label: 以...结束\n" +
  "    value: endsWith\n" +
  "  - label: 正则匹配\n" +
  "    value: regex\n" +
  "  - label: 包含任意元素\n" +
  "    value: containsAny\n" +
  "  - label: 包含全部元素\n" +
  "    value: containsAll\n" +
  "  - label: 在集合中\n" +
  "    value: in\n" +
  "  - label: 不在集合中\n" +
  "    value: notIn\n" +
  "  - label: 长度等于\n" +
  "    value: length\n" +
  "  - label: 为空\n" +
  "    value: isEmpty\n" +
  "  - label: 非空\n" +
  "    value: notEmpty\n" +
  "  - label: 空白\n" +
  "    value: isBlank\n" +
  "  - label: 非空白\n" +
  "    value: notBlank\n" +
  "  - label: 永远为真\n" +
  "    value: alwaysTrue\n" +
  "  - label: 永远为假\n" +
  "    value: alwaysFalse\n" +
  "\n" +
  ""

///|
///文本常量 dict_text_75
let dict_text_75 : String = "label: 日志级别\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "options:\n" +
  "  - label: TRACE\n" +
  "    value: 1\n" +
  "  - label: DEBUG\n" +
  "    value: 2\n" +
  "  - label: INFO\n" +
  "    value: 3\n" +
  "  - label: WARN\n" +
  "    value: 4\n" +
  "  - label: ERROR\n" +
  "    value: 5\n" +
  ""

///|
///文本常量 dict_text_76
let dict_text_76 : String = "label: 逻辑关系\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 并且\n" +
  "    value: and\n" +
  "  - label: 或者\n" +
  "    value: or\n" +
  "  - label: 取反\n" +
  "    value: not"

///|
///文本常量 dict_text_77
let dict_text_77 : String = "label: 简单数据类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 字符串\n" +
  "    value: string\n" +
  "  - label: 整数\n" +
  "    value: int\n" +
  "  - label: 长整数\n" +
  "    value: long\n" +
  "  - label: 浮点型\n" +
  "    value: decimal\n" +
  "  - label: 日期\n" +
  "    value: date\n" +
  "  - label: 日期时间\n" +
  "    value: datetime\n" +
  "  - label: 时间戳\n" +
  "    value: timestamp\n" +
  "  - label: 时间区间\n" +
  "    value: duration"

///|
///文本常量 dict_text_78
let dict_text_78 : String = "x:extends: super\n" +
  "\n" +
  "options:\n" +
  "  - label: 繁体中文\n" +
  "    value: zh-TW"

///|
///文本常量 dict_text_79
let dict_text_79 : String = "label: 测试字典\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 条目1\n" +
  "    value: 1\n" +
  "  - label: 条目2\n" +
  "    value: 2  w"

///|
///文本常量 dict_text_80
let dict_text_80 : String = "label: 测试状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: record-mapping 回归测试用字典\n" +
  "options:\n" +
  "\n" +
  "  - label: 启用\n" +
  "    value: \"1\"\n" +
  "\n" +
  "  - label: 禁用\n" +
  "    value: \"2\""

///|
///文本常量 dict_text_81
let dict_text_81 : String = "label: 变量定义\n" +
  "locale: zh-CN\n" +
  "description: 数据权限配置中可以使用的变量，它们会被自动转换为对应的表达式\n" +
  "static: true\n" +
  "options:\n" +
  "  - label: 用户ID\n" +
  "    value: \"@biz:userId\"\n" +
  "    code: userContext.userId\n" +
  "  - label: 部门ID\n" +
  "    value: \"@biz:deptId\"\n" +
  "    code: userContext.deptId\n" +
  "  - label: 主角色ID\n" +
  "    value: \"@biz:primaryRole\"\n" +
  "    code: userContext.primaryRole\n" +
  "  - label: 用户角色\n" +
  "    value: \"@biz:roles\"\n" +
  "    code: userContext.roles\n" +
  "  - label: 租户ID\n" +
  "    value: \"@biz:tenantId\"\n" +
  "    code: userContext.tenantId\n" +
  "  - label: 用户语言\n" +
  "    value: \"@biz:locale\"\n" +
  "    code: userContext.locale\n" +
  "  - label: 用户时区\n" +
  "    value: \"@biz:timezone\"\n" +
  "    code: userContext.timezone"

///|
///文本常量 dict_text_82
let dict_text_82 : String = "label: 类型\n" +
  "locale: zh-CN\n" +
  "description: 区分变量是否是对象结构还是列表结构\n" +
  "options:\n" +
  "  - label: 字符串\n" +
  "    value: String\n" +
  "  - label: 布尔型\n" +
  "    value: Boolean\n" +
  "  - label: 整型\n" +
  "    value: Integer\n" +
  "  - label: 长整型\n" +
  "    value: Long\n" +
  "  - label: 浮点型\n" +
  "    value: Double\n" +
  "  - label: 单字符\n" +
  "    value: Character\n" +
  "  - label: 单字节\n" +
  "    value: Byte\n" +
  "  - label: 日期\n" +
  "    value: LocalDate\n" +
  "  - label: 日期时间\n" +
  "    value: LocalDateTime\n" +
  "  - label: 时间间隔\n" +
  "    value: Duration\n" +
  "  - label: 对象\n" +
  "    value: Object\n" +
  "  - label: 列表\n" +
  "    value: List"

///|
///文本常量 dict_text_83
let dict_text_83 : String = "label: 标准数据类型\n" +
  "locale: zh-CN\n" +
  "description: 区分变量是否是对象结构还是列表结构\n" +
  "options:\n" +
  "  - label: 字符型\n" +
  "    value: string\n" +
  "  - label: 布尔型\n" +
  "    value: boolean\n" +
  "  - label: 字符\n" +
  "    value: char\n" +
  "  - label: 字节\n" +
  "    value: byte\n" +
  "  - label: 短整型\n" +
  "    value: short\n" +
  "  - label: 整型\n" +
  "    value: int\n" +
  "  - label: 长整型\n" +
  "    value: long\n" +
  "  - label: 单精度浮点型\n" +
  "    value: float\n" +
  "  - label: 双精度浮点型\n" +
  "    value: double\n" +
  "  - label: BigDecimal\n" +
  "    value: decimal\n" +
  "  - label: BigInteger\n" +
  "    value: bigint\n" +
  "  - label: 日期型\n" +
  "    value: date\n" +
  "  - label: 日期时间\n" +
  "    value: datetime\n" +
  "  - label: 时间戳\n" +
  "    value: timestamp\n" +
  "  - label: 时间型\n" +
  "    value: time\n" +
  "  - label: 时间间隔\n" +
  "    value: duration\n" +
  "  - label: Map\n" +
  "    value: map\n" +
  "  - label: 列表\n" +
  "    value: list\n" +
  "  - label: 文件附件\n" +
  "    value: file\n" +
  "  - label: GIS类型\n" +
  "    value: geometry\n" +
  "  - label: 字节数组\n" +
  "    value: bytes\n" +
  "  - label: 无类型\n" +
  "    value: void\n" +
  "  - label: 对象类型\n" +
  "    value: any"

///|
///文本常量 dict_text_84
let dict_text_84 : String = "locale: zh-CN\n" +
  "options:\n" +
  "  - value: string\n" +
  "    label: 字符串类型\n" +
  "\n" +
  "  - value: int\n" +
  "    label: 整数类型\n" +
  "\n" +
  "  - value: double\n" +
  "    label: 双精度浮点数\n" +
  "\n" +
  "  - value: long\n" +
  "    label: 长整数\n" +
  "\n" +
  "  - value: float\n" +
  "    label: 浮点数\n" +
  "\n" +
  "  - value: number\n" +
  "    label: Number类型\n" +
  "\n" +
  "  - value: bytes\n" +
  "    label: 二进制字节数组\n" +
  "    description: 二进制字节数组类型。作为字符串存储时使用base64编码\n" +
  "\n" +
  "  - value: decimal\n" +
  "    label: BigDecimal类型\n" +
  "\n" +
  "  - value: any\n" +
  "    label: 任意对象类型\n" +
  "\n" +
  "  - value: boolean\n" +
  "    label: 布尔值类型\n" +
  "\n" +
  "  - value: char\n" +
  "    label: 字符类型\n" +
  "\n" +
  "  - value: byte\n" +
  "    label: 字节类型\n" +
  "\n" +
  "  - value: date\n" +
  "    label: 日期类型\n" +
  "    description: 格式为yyyy-MM-dd\n" +
  "\n" +
  "  - value: datetime\n" +
  "    label: 日期时间类型\n" +
  "    description: 格式为yyyy-MM-dd HH:mm:ss\n" +
  "\n" +
  "  - value: timestamp\n" +
  "    label: 时间戳类型\n" +
  "    description: 格式为yyyy-MM-dd HH:mm:ss.zzz\n" +
  "\n" +
  "  - value: time\n" +
  "    label: 时间类型\n" +
  "    description: 格式为HH:mm:ss\n" +
  "\n" +
  "  - value: duration\n" +
  "    label: 时间间隔\n" +
  "    description: |\n" +
  "      时间区间类型，格式为ISO-8601标准，例如PT8H6M12.345S。\n" +
  "      \"20.345 seconds\"                 -- \"PT20.345S\n" +
  "      \"15 minutes\" (15 * 60 seconds)   -- \"PT15M\"\n" +
  "      \"10 hours\" (10 * 3600 seconds)   -- \"PT10H\"\n" +
  "      \"2 days\" (2 * 86400 seconds)     -- \"PT48H\"\n" +
  "\n" +
  "  - value: generic-type\n" +
  "    label: Java泛型类型\n" +
  "    description: Java泛型类型，解析得到IGenericType类型。例如List<String>, Map<String,io.nop.auth.entity.NopAuthUser>等。\n" +
  "      除了Java内置的String/Object/List/Map等类型之外，其他类名都需要使用全类名引用。\n" +
  "\n" +
  "  - value: class-name\n" +
  "    label: Java类名\n" +
  "    description: Java类名，由.号分隔，不包含除\u{24}之外的特殊字符\n" +
  "\n" +
  "  - value: java-name\n" +
  "    label: Java标识\n" +
  "    description: Java Identifier类型，一般为中英文字母和数字、下划线组成，与var-name不同，java-name允许包含字符\u{24}。\n" +
  "\n" +
  "  - value: var-name\n" +
  "    label: Java变量名\n" +
  "    description: Java变量名，一般为中英文字母和数字、下划线组成，不包含字符.和\u{24}\n" +
  "\n" +
  "  - value: prop-name\n" +
  "    label: Java属性名\n" +
  "    description: Java属性名，一般为中英文字母和数字、下划线组成，不包含字符.和\u{24}\n" +
  "\n" +
  "  - value: prop-path\n" +
  "    label: Java复合属性名\n" +
  "    description: Java复合属性名，可以由一个或者多个prop-name构成，通过字符.来分隔\n" +
  "\n" +
  "  - value: package-name\n" +
  "    label: Java包名\n" +
  "    description: Java包名，由.号分隔，不包含除\u{24}之外的特殊字符。按照Java规范一般应为全小写字符。\n" +
  "\n" +
  "  - value: conf-name\n" +
  "    label: 配置变量名\n" +
  "    description: 配置变量名，由英文字母、数字、下划线、字符-和.构成，不包含\u{24}等特殊字符\n" +
  "\n" +
  "  - value: url\n" +
  "    label: 网页URL\n" +
  "    description: 网页链接格式，应该满足URI规范要求\n" +
  "\n" +
  "  - value: v-path\n" +
  "    label: 虚拟文件路径\n" +
  "    description: 虚拟文件路径。解析时会自动转换为绝对路径，可以由VirtualFileSystem识别。\n" +
  "\n" +
  "  - value: xpath\n" +
  "    label: XML路径\n" +
  "    description: NOP平台内部自定义的XML路径定义\n" +
  "\n" +
  "  - value: csv-set\n" +
  "    label: 逗号分隔的字符串集合\n" +
  "    description: 逗号分隔的字符串集合，返回Set<String>类型\n" +
  "\n" +
  "  - value: csv-list\n" +
  "    label: 逗号分隔的字符串列表\n" +
  "    description: 逗号分隔的字符串列表，返回List<String>类型\n" +
  "\n" +
  "  - value: json\n" +
  "    label: JSON格式\n" +
  "    description: JSON格式，通过JSON.parse函数来解析得到相应数据\n" +
  "\n" +
  "  - value: xml\n" +
  "    label: XML格式\n" +
  "    description: XML格式，通过XNodeParser解析得到XNode对象\n" +
  "\n" +
  "  - value: expr\n" +
  "    label: EL表达式\n" +
  "\n" +
  "  - value: s-expr\n" +
  "    label: 简单表达式\n" +
  "    description: 只允许形式为\u{24}{expr}的表达式，不支持简单字符串形式，即允许x=\"\u{24}{'a'}\"这种形式，但是不允许x=\"a\"这种形式\n" +
  "\n" +
  "  - value: tpl-expr\n" +
  "    label: 模板表达式\n" +
  "    description: 字符串和\u{24}{expr}形式混合的模板表达式\n" +
  "\n" +
  "  - value: xpl\n" +
  "    label: XPL模板\n" +
  "    description: XPL模板语言，outputMode为none，不允许副作用输出。编译成IEvalAction类型\n" +
  "\n" +
  "  - value: xpl-predicate\n" +
  "    label: XPL判断条件\n" +
  "    description: XPL模板语言，outputMode为none。返回值被转型为boolean。编译成IEvalPredicate类型\n" +
  "\n" +
  "  - value: xpl-text\n" +
  "    label: 输出文本的XPL片段\n" +
  "    description: XPL模板语言，outputMode为text，允许执行的过程中输出文本。编译成ITextTemplateOutput类型\n" +
  "\n" +
  "  - value: xpl-node\n" +
  "    label: 输出XNode的XPL片段\n" +
  "    description: XPL模板语言，outputMode为node，执行的过程中会输出XNode节点。编译成IXNodeGenerator类型\n" +
  "\n" +
  "  - value: xpl-xml\n" +
  "    label: 输出XML的XPL片段\n" +
  "    description: XPL模板语言，outputMode为xml，执行的过程中会输出XML格式的文本。编译成ITextTemplateOutput类型\n" +
  "\n" +
  "  - value: xpl-html\n" +
  "    label: 输出HTML的XPL片段\n" +
  "    description: XPL模板语言，outputMode为html，执行的过程中会输出HTML格式的文本。编译成ITextTemplateOutput类型\n" +
  "\n" +
  "  - value: xpl-sql\n" +
  "    label: 输出SQL的XPL片段\n" +
  "    description: |\n" +
  "      XPL模板语言，outputMode为sql，执行过程中的输出数据被收集为MutableString对象。编译成ISqlGenerator类型\n" +
  "      通过\u{24}{expr}形式输出的表达式将会被作为param参数保存，而不是作为文本拼接到MutableString中。\n" +
  "      这种输出模式用于SQL动态生成，可以避免SQL注入攻击。如果确实希望拼接文本，可以使用\u{24}{raw(text)}，\n" +
  "      用raw函数包装的字符串将会被直接输出到文本流中。\n" +
  "\n" +
  "\n" +
  "\n" +
  ""

///|
///文本常量 dict_text_85
let dict_text_85 : String = "label: 查询方法\n" +
  "locale: zh-CN\n" +
  "description: CRUD服务所支持的标准查询方法\n" +
  "options:\n" +
  "  - value: findCount\n" +
  "    label: 返回符合条件的条目总数，返回类型为Long\n" +
  "  - value: findFirst\n" +
  "    label: 返回符合条件的第一条记录，返回类型为对象类型\n" +
  "  - value: findList\n" +
  "    label: 返回符合条件的所有记录，返回类型为对象列表\n" +
  "  - value: findPage\n" +
  "    label: 返回符合条件的分页查询记录，返回类型为PageBean\n" +
  "  - value: findConnection\n" +
  "    label: 返回符合条件的分页查询记录，返回类型为GraphQLConnection\n" +
  ""

///|
///文本常量 dict_text_86
let dict_text_86 : String = "label: 标准SQL数据类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 布尔型\n" +
  "    value: BOOLEAN\n" +
  "  - label: 小整数\n" +
  "    value: SMALLINT\n" +
  "  - label: 大整数\n" +
  "    value: BIGINT\n" +
  "  - label: 单精度浮点数\n" +
  "    value: FLOAT\n" +
  "  - label: 双精度浮点数\n" +
  "    value: DOUBLE\n" +
  "  - label: 高精度浮点数\n" +
  "    value: NUMERIC\n" +
  "  - label: 日期型\n" +
  "    value: DATE\n" +
  "  - label: 时间型\n" +
  "    value: TIME\n" +
  "  - label: 日期时间型\n" +
  "    value: DATETIME\n" +
  "  - label: 时间戳\n" +
  "    value: TIMESTAMP\n" +
  "  - label: 定长字符\n" +
  "    value: CHAR\n" +
  "  - label: 变长字符\n" +
  "    value: VARCHAR\n" +
  "  - label: 变长二进制\n" +
  "    value: VARBINARY\n" +
  "  - label: JSON类型\n" +
  "    value: JSON\n" +
  "  - label: GIS类型\n" +
  "    value: GEOMETRY\n" +
  "  - label: 其他\n" +
  "    value: OTHER"

///|
///文本常量 dict_text_87
let dict_text_87 : String = "x:extends: super\n" +
  "\n" +
  "options:\n" +
  "  - label: 繁体中文\n" +
  "    value: zh-TW"

///|
///文本常量 dict_text_88
let dict_text_88 : String = "label: 测试字典\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 条目1\n" +
  "    value: 1\n" +
  "  - label: 条目2\n" +
  "    value: 2  w"

///|
///文本常量 dict_text_89
let dict_text_89 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 聚合函数\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 求和\n" +
  "    value: sum\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 计数\n" +
  "    value: count\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 平均\n" +
  "    value: avg\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 最小值\n" +
  "    value: min\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 最大值\n" +
  "    value: max\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 去重计数\n" +
  "    value: count_distinct\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_90
let dict_text_90 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 审批状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未提交\n" +
  "    value: UNSUBMITTED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 待审批\n" +
  "    value: SUBMITTED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已通过\n" +
  "    value: APPROVED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已驳回\n" +
  "    value: REJECTED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_91
let dict_text_91 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 业务域类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 源对齐\n" +
  "    value: SourceAligned\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 消费对齐\n" +
  "    value: ConsumerAligned\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 聚合域\n" +
  "    value: Aggregate\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_92
let dict_text_92 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 元数据变更事件类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 实体创建\n" +
  "    value: ENTITY_CREATED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实体更新\n" +
  "    value: ENTITY_UPDATED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实体删除\n" +
  "    value: ENTITY_DELETED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_93
let dict_text_93 : String = "#dict label=变更来源\n" +
  "#dicti18n i18n-en:displayName=Change Source\n" +
  "\n" +
  "IMPORT: 导入\n" +
  "UI: 界面操作\n" +
  "API: API调用\n" +
  "SYNC: 同步"

///|
///文本常量 dict_text_94
let dict_text_94 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 检查点动作类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 存储结果\n" +
  "    value: store\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Webhook投递\n" +
  "    value: webhook\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 消息通知\n" +
  "    value: notify\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_95
let dict_text_95 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 检查点状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 启用\n" +
  "    value: ACTIVE\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 暂停\n" +
  "    value: PAUSED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已禁用\n" +
  "    value: DISABLED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_96
let dict_text_96 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据契约状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 草稿\n" +
  "    value: DRAFT\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 生效\n" +
  "    value: ACTIVE\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已废弃\n" +
  "    value: DEPRECATED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已退役\n" +
  "    value: RETIRED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_97
let dict_text_97 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据产品生命周期\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 构思\n" +
  "    value: IDEATION\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 设计\n" +
  "    value: DESIGN\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 开发\n" +
  "    value: DEVELOPMENT\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 测试\n" +
  "    value: TESTING\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 生产\n" +
  "    value: PRODUCTION\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已废弃\n" +
  "    value: DEPRECATED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已退役\n" +
  "    value: RETIRED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_98
let dict_text_98 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据产品优先级\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 关键\n" +
  "    value: CRITICAL\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 高\n" +
  "    value: HIGH\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 中\n" +
  "    value: MEDIUM\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 低\n" +
  "    value: LOW\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_99
let dict_text_99 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据产品类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 原始数据\n" +
  "    value: RAW_DATA\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 派生数据\n" +
  "    value: DERIVED_DATA\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 数据集\n" +
  "    value: DATASET\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 报告\n" +
  "    value: REPORTS\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 分析视图\n" +
  "    value: ANALYTIC_VIEW\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 算法\n" +
  "    value: ALGORITHM\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_100
let dict_text_100 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据产品可见性\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 私有\n" +
  "    value: PRIVATE\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 邀请\n" +
  "    value: INVITATION\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 组织\n" +
  "    value: ORGANISATION\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 数据空间\n" +
  "    value: DATASPACE\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 公开\n" +
  "    value: PUBLIC\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_101
let dict_text_101 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据源状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已禁用\n" +
  "    value: DISABLED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 启用\n" +
  "    value: ACTIVE\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_102
let dict_text_102 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 数据源类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: JDBC数据库\n" +
  "    value: jdbc\n" +
  "    description: \n" +
  "  \n" +
  "  - label: HTTP接口\n" +
  "    value: http\n" +
  "    description: \n" +
  "  \n" +
  "  - label: REST接口\n" +
  "    value: rest\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 文件\n" +
  "    value: file\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_103
let dict_text_103 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 维度类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 分类\n" +
  "    value: categorical\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 时间\n" +
  "    value: temporal\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 地理\n" +
  "    value: geographical\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_104
let dict_text_104 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 实体类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 物理表\n" +
  "    value: PHYSICAL\n" +
  "    description: \n" +
  "  \n" +
  "  - label: SQL视图\n" +
  "    value: SQL_VIEW\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 外部表\n" +
  "    value: EXTERNAL\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_105
let dict_text_105 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 实体标签\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description:\n" +
  "options:\n" +
  "\n" +
  "  - label: 标准CRUD\n" +
  "    value: std-crud\n" +
  "    description: 平台标准CRUD已由该实体的bizObj提供（仅PHYSICAL）\n" +
  "\n" +
  "  - label: 标准只读CRUD\n" +
  "    value: std-crud-ro\n" +
  "    description: 目录合成只读查询入口（仅SQL_VIEW/EXTERNAL）\n" +
  ""

///|
///文本常量 dict_text_106
let dict_text_106 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 字段类别\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description:\n" +
  "options:\n" +
  "\n" +
  "  - label: 存储字段\n" +
  "    value: storage\n" +
  "    description: 物理列（缺省）\n" +
  "\n" +
  "  - label: 计算列\n" +
  "    value: computed\n" +
  "    description: XLang表达式计算列，查询输出投影时行上求值\n" +
  "\n" +
  "  - label: 别名\n" +
  "    value: alias\n" +
  "    description: 同实体存储字段别名\n" +
  ""

///|
///文本常量 dict_text_107
let dict_text_107 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 侧别\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 左\n" +
  "    value: left\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 右\n" +
  "    value: right\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_108
let dict_text_108 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 关联类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 内连接\n" +
  "    value: inner\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 左连接\n" +
  "    value: left\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 右连接\n" +
  "    value: right\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_109
let dict_text_109 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 血缘来源\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 手工录入\n" +
  "    value: manual\n" +
  "    description: \n" +
  "  \n" +
  "  - label: SQL解析\n" +
  "    value: sql_parse\n" +
  "    description: \n" +
  "  \n" +
  "  - label: OpenLineage\n" +
  "    value: open_lineage\n" +
  "    description: \n" +
  "  \n" +
  "  - label: Hook采集\n" +
  "    value: hook\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 指标表达式解析\n" +
  "    value: measure_parse\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_110
let dict_text_110 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 血缘转换类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 直接映射\n" +
  "    value: direct\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 派生\n" +
  "    value: derived\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 聚合\n" +
  "    value: aggregated\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_111
let dict_text_111 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 匹配策略\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 精确匹配\n" +
  "    value: exact\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 模糊匹配\n" +
  "    value: fuzzy\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_112
let dict_text_112 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 方法实现类别\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description:\n" +
  "options:\n" +
  "\n" +
  "  - label: 参数化SQL\n" +
  "    value: sql\n" +
  "    description: 带?占位符的单条只读SELECT语句（首版唯一实现类别）\n" +
  ""

///|
///文本常量 dict_text_113
let dict_text_113 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 方法类别\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description:\n" +
  "options:\n" +
  "\n" +
  "  - label: 静态查询\n" +
  "    value: static-query\n" +
  "    description: 顶层只读入口\n" +
  "\n" +
  "  - label: 静态变更入口\n" +
  "    value: static-mutation\n" +
  "    description: 顶层入口，业务副作用由外部过程承担，实现体仍为只读SELECT\n" +
  "\n" +
  "  - label: 实体级函数\n" +
  "    value: loader\n" +
  "    description: 实体级带参字段\n" +
  ""

///|
///文本常量 dict_text_114
let dict_text_114 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 方法来源\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description:\n" +
  "options:\n" +
  "\n" +
  "  - label: 快照导入\n" +
  "    value: imported\n" +
  "    description: 快照导入通道独占写入，目录侧手写被守卫拒绝\n" +
  "\n" +
  "  - label: 目录自定义\n" +
  "    value: custom\n" +
  "    description: 目录侧手工登记（缺省）\n" +
  ""

///|
///文本常量 dict_text_115
let dict_text_115 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 模块状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 编辑中\n" +
  "    value: DRAFTING\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已发布\n" +
  "    value: RELEASED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已废弃\n" +
  "    value: DEPRECATED\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_116
let dict_text_116 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 管道类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: ETL\n" +
  "    value: etl\n" +
  "    description: \n" +
  "  \n" +
  "  - label: SQL处理\n" +
  "    value: sql\n" +
  "    description: \n" +
  "  \n" +
  "  - label: API拉取\n" +
  "    value: api\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 手工\n" +
  "    value: manual\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_117
let dict_text_117 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 质量对象类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 字段\n" +
  "    value: field\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 实体\n" +
  "    value: entity\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 数据库\n" +
  "    value: database\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_118
let dict_text_118 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 质量结果状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 通过\n" +
  "    value: PASS\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 失败\n" +
  "    value: FAIL\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行异常\n" +
  "    value: ERROR\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 跳过\n" +
  "    value: SKIP\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_119
let dict_text_119 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 质量规则类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 非空检查\n" +
  "    value: not_null\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 唯一性检查\n" +
  "    value: unique\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 范围检查\n" +
  "    value: range\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 正则匹配\n" +
  "    value: regex\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 自定义SQL\n" +
  "    value: custom_sql\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 新鲜度检查\n" +
  "    value: freshness\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 行数检查\n" +
  "    value: volume\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_120
let dict_text_120 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 质量严重级别\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 提示\n" +
  "    value: INFO\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 警告\n" +
  "    value: WARNING\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 错误\n" +
  "    value: ERROR\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_121
let dict_text_121 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 质量评分趋势方向\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 改善\n" +
  "    value: improving\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 稳定\n" +
  "    value: stable\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 恶化\n" +
  "    value: degrading\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_122
let dict_text_122 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 对账状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已匹配\n" +
  "    value: MATCHED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 未匹配\n" +
  "    value: UNMATCHED\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 多候选\n" +
  "    value: MULTIPLE\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 人工确认\n" +
  "    value: MANUAL\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_123
let dict_text_123 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 关系类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 一对一/多对一\n" +
  "    value: to-one\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 一对多\n" +
  "    value: to-many\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_124
let dict_text_124 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 标签标注来源\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 分类标签\n" +
  "    value: Classification\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 业务术语\n" +
  "    value: Glossary\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 血缘传播\n" +
  "    value: lineage-propagation\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 自动分类\n" +
  "    value: auto-classify\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_125
let dict_text_125 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 标签标注状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 建议\n" +
  "    value: Suggested\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已确认\n" +
  "    value: Confirmed\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_126
let dict_text_126 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 标签标注类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 手动标注\n" +
  "    value: Manual\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 血缘传播\n" +
  "    value: Propagated\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 自动识别\n" +
  "    value: Automated\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 派生标注\n" +
  "    value: Derived\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 系统生成\n" +
  "    value: Generated\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_127
let dict_text_127 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 标签提供者\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 系统内置\n" +
  "    value: system\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 用户自定义\n" +
  "    value: user\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_128
let dict_text_128 : String = "label: SQL类型\n" +
  "locale: zh-CN\n" +
  "description: sql-lib中管理的SQL语句的类型\n" +
  "static: true\n" +
  "options:\n" +
  "  - label: EQL查询\n" +
  "    value: eql\n" +
  "  - label: 原生SQL\n" +
  "    value: sql\n" +
  "  - label: DQL查询\n" +
  "    value: query"

///|
///文本常量 dict_text_129
let dict_text_129 : String = "label: 显示模式\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 卡片\n" +
  "    value: card\n" +
  "  - label: 表格\n" +
  "    value: table"

///|
///文本常量 dict_text_130
let dict_text_130 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 退避策略\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 固定间隔\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 指数退避\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_131
let dict_text_131 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 阻塞策略\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 丢弃\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 覆盖\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_132
let dict_text_132 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 回调触发类型\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 成功时触发\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 失败时触发\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 总是触发\n" +
  "    value: 3\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_133
let dict_text_133 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 重试尝试状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 等待中\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 成功\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 失败\n" +
  "    value: 3\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已停止\n" +
  "    value: 4\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 5\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_134
let dict_text_134 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 重试记录状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 待调度\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 重试中\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 2\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 4\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_135
let dict_text_135 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 规则类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 决策树\n" +
  "    value: TREE\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 决策矩阵\n" +
  "    value: MATX\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_136
let dict_text_136 : String = "label: 性别\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 男\n" +
  "    value: 1\n" +
  "  - label: 女\n" +
  "    value: 2\n" +
  ""

///|
///文本常量 dict_text_137
let dict_text_137 : String = "label: 登录状态\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 在线\n" +
  "    value: 1\n" +
  "  - label: 退出\n" +
  "    value: 2\n" +
  ""

///|
///文本常量 dict_text_138
let dict_text_138 : String = "label: 登录类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 密码登录\n" +
  "    value: 1\n" +
  "  - label: 邮箱密码登录\n" +
  "    value: 2\n" +
  "  - label: 手机密码登录\n" +
  "    value: 3\n" +
  "  - label: 单点登录\n" +
  "    value: 4\n" +
  "  - label: 短信验证码登录\n" +
  "    value: 5\n" +
  "  - label: 飞书\n" +
  "    value: 20\n" +
  "  - label: 钉钉\n" +
  "    value: 21\n" +
  "  - label: 企微\n" +
  "    value: 22\n" +
  "  - label: Webhook\n" +
  "    value: 23\n" +
  ""

///|
///文本常量 dict_text_139
let dict_text_139 : String = "label: 登录类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 登录中\n" +
  "    value: 0\n" +
  "  - label: 正常退出\n" +
  "    value: 1\n" +
  "  - label: 超时退出\n" +
  "    value: 2\n" +
  "  - label: 强制退出\n" +
  "    value: 3\n" +
  "  - label: 重新登录\n" +
  "    value: 4\n" +
  "  - label: 单点回调\n" +
  "    value: 5\n" +
  "\n" +
  ""

///|
///文本常量 dict_text_140
let dict_text_140 : String = "label: MFA类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: TOTP动态口令\n" +
  "    value: totp\n" +
  "  - label: 短信验证码\n" +
  "    value: sms\n" +
  "  - label: WebAuthn硬件凭证\n" +
  "    value: webauthn\n" +
  "  - label: 邮件验证码\n" +
  "    value: email\n" +
  ""

///|
///文本常量 dict_text_141
let dict_text_141 : String = "label: 权限资源类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 一级菜单\n" +
  "    value: TOPM\n" +
  "  - label: 子菜单\n" +
  "    value: SUBM\n" +
  "  - label: 功能点\n" +
  "    value: FNPT\n" +
  ""

///|
///文本常量 dict_text_142
let dict_text_142 : String = "label: 租户状态\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 正常\n" +
  "    value: 1\n" +
  "  - label: 禁用\n" +
  "    value: 0\n" +
  "  - label: 废弃\n" +
  "    value: -1\n" +
  ""

///|
///文本常量 dict_text_143
let dict_text_143 : String = "label: 用户状态\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 停用\n" +
  "    value: 0\n" +
  "  - label: 正常\n" +
  "    value: 1\n" +
  "  - label: 废弃\n" +
  "    value: 2\n" +
  ""

///|
///文本常量 dict_text_144
let dict_text_144 : String = "label: 用户类型\n" +
  "locale: zh-CN\n" +
  "options:\n" +
  "  - label: 普通用户\n" +
  "    value: 1\n" +
  "  - label: 外部用户\n" +
  "    value: 100\n" +
  ""

///|
///文本常量 dict_text_145
let dict_text_145 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 事件状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 待处理\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已处理\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已过期\n" +
  "    value: 20\n" +
  "    description: 已超时\n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 30\n" +
  "    description: 经过多次尝试后仍然处理失败\n" +
  "  "

///|
///文本常量 dict_text_146
let dict_text_146 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 事件状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 待处理\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已处理\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已过期\n" +
  "    value: 20\n" +
  "    description: 已超时\n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 30\n" +
  "    description: 经过多次尝试后仍然处理失败\n" +
  "  "

///|
///文本常量 dict_text_147
let dict_text_147 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 逻辑流定义状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未发布\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已发布\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已过时\n" +
  "    value: 2\n" +
  "    description: 过时的流程不推荐使用\n" +
  "  \n" +
  "  - label: 已归档\n" +
  "    value: 3\n" +
  "    description: 已归档的流程不能新建实例\n" +
  "  "

///|
///文本常量 dict_text_148
let dict_text_148 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 逻辑流\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 等待中\n" +
  "    value: 20\n" +
  "    description: 等待调度\n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已超时\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已中止\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_149
let dict_text_149 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 步骤状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 等待中\n" +
  "    value: 20\n" +
  "    description: join步骤在等待上游步骤完成的过程中或者flow步骤在等待子流程完成的过程中处于此状态\n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 30\n" +
  "    description: 步骤处于激活状态，一般此时在界面上才显示操作按钮\n" +
  "  \n" +
  "  - label: 已执行\n" +
  "    value: 35\n" +
  "    description: 步骤工作已经完成，等待执行步骤迁移\n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 40\n" +
  "    description: 步骤正常结束\n" +
  "  \n" +
  "  - label: 已超时\n" +
  "    value: 50\n" +
  "    description: 已超时\n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 60\n" +
  "    description: 步骤异常结束\n" +
  "  \n" +
  "  - label: 已中止\n" +
  "    value: 70\n" +
  "    description: 主动中止\n" +
  "  "

///|
///文本常量 dict_text_150
let dict_text_150 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 审批状态\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: 业务实体审批状态四态\n" +
  "options:\n" +
  "\n" +
  "  - label: 未提交\n" +
  "    value: UNSUBMITTED\n" +
  "    description:\n" +
  "\n" +
  "  - label: 待审批\n" +
  "    value: SUBMITTED\n" +
  "    description:\n" +
  "\n" +
  "  - label: 已通过\n" +
  "    value: APPROVED\n" +
  "    description:\n" +
  "\n" +
  "  - label: 已驳回\n" +
  "    value: REJECTED\n" +
  "    description:\n" +
  ""

///|
///文本常量 dict_text_151
let dict_text_151 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 工作流定义状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未发布\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已发布\n" +
  "    value: 1\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已归档\n" +
  "    value: 2\n" +
  "    description: 已归档的流程不能新建实例\n" +
  "  "

///|
///文本常量 dict_text_152
let dict_text_152 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 工作流\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 等待中\n" +
  "    value: 20\n" +
  "    description: 等待调度\n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 30\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 40\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已超时\n" +
  "    value: 50\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 60\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已中止\n" +
  "    value: 70\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_153
let dict_text_153 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 步骤状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 已创建\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已暂停\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 等待中\n" +
  "    value: 20\n" +
  "    description: join步骤在等待上游步骤完成的过程中或者flow步骤在等待子流程完成的过程中处于此状态\n" +
  "  \n" +
  "  - label: 执行中\n" +
  "    value: 30\n" +
  "    description: 步骤处于激活状态，一般此时在界面上才显示操作按钮\n" +
  "  \n" +
  "  - label: 已执行\n" +
  "    value: 35\n" +
  "    description: 步骤工作已经完成，等待执行步骤迁移\n" +
  "  \n" +
  "  - label: 已完成\n" +
  "    value: 40\n" +
  "    description: 步骤正常结束\n" +
  "  \n" +
  "  - label: 已超时\n" +
  "    value: 50\n" +
  "    description: 已超时\n" +
  "  \n" +
  "  - label: 已失败\n" +
  "    value: 60\n" +
  "    description: 步骤异常结束\n" +
  "  \n" +
  "  - label: 已终止\n" +
  "    value: 70\n" +
  "    description: 强制终止\n" +
  "  \n" +
  "  - label: 已跳过\n" +
  "    value: 80\n" +
  "    description: 跳过本步骤执行\n" +
  "  \n" +
  "  - label: 已退回\n" +
  "    value: 90\n" +
  "    description: 退回当前步骤时，当前步骤的状态标记为REJECTED，便于和正常的历史状态区分开来\n" +
  "  \n" +
  "  - label: 已撤销\n" +
  "    value: 100\n" +
  "    description: 发送到下一步骤之后，在下一步骤的状态转变为历史状态之前，可以执行撤回操作，被撤回的下一步骤状态变为WITHDRAWN。\n" +
  "  \n" +
  "  - label: 已取消\n" +
  "    value: 110\n" +
  "    description: 取消执行\n" +
  "  \n" +
  "  - label: 已转交\n" +
  "    value: 120\n" +
  "    description: 转交给其他人执行\n" +
  "  "

///|
///文本常量 dict_text_154
let dict_text_154 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 步骤类型\n" +
  "locale: zh-CN\n" +
  "valueType: string\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 普通步骤\n" +
  "    value: step\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 汇聚步骤\n" +
  "    value: join\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 子流程\n" +
  "    value: subflow\n" +
  "    description: \n" +
  "  "

///|
///文本常量 dict_text_155
let dict_text_155 : String = "# __XGEN_FORCE_OVERRIDE__\n" +
  "label: 工作状态\n" +
  "locale: zh-CN\n" +
  "valueType: int\n" +
  "description: \n" +
  "options:\n" +
  "\n" +
  "  - label: 未处理\n" +
  "    value: 0\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已读\n" +
  "    value: 10\n" +
  "    description: \n" +
  "  \n" +
  "  - label: 已处理\n" +
  "    value: 20\n" +
  "    description: \n" +
  "  "

///|
/// `dict` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn dict_corpus_items() -> Array[DictCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/dict/ai/ai-std-domain.dict.yaml",
      rel_path: "dict/ai/ai-std-domain.dict.yaml",
      sha256: "bf8560d66998ac731dd744289ccfac4f798d9dbab5978caac3b6316633b96d34",
      text: dict_text_0,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/compaction-type.dict.yaml",
      rel_path: "dict/ai/compaction-type.dict.yaml",
      sha256: "dcd60aec97da33514cd63540df0a3db7ff5627b8ab2a7b5e38de6b12dd51e60e",
      text: dict_text_1,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/config-type.dict.yaml",
      rel_path: "dict/ai/config-type.dict.yaml",
      sha256: "d06d6c6aa5bb7b8e9501c2afa9ec9a7c1c1fbe9f7e5e1c4a3be9e5ac129428d5",
      text: dict_text_2,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/event-type.dict.yaml",
      rel_path: "dict/ai/event-type.dict.yaml",
      sha256: "c645c2b79613e6fe3eee583b78b75a5bf742efc69e0027a4534a34cf1dad3e7e",
      text: dict_text_3,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/file-format.dict.yaml",
      rel_path: "dict/ai/file-format.dict.yaml",
      sha256: "8c86c3f1f93ce4f60f245b8a6ee6386e1d7fa97ff4f05a75a4dbd5792cf7abfa",
      text: dict_text_4,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/input-delivery.dict.yaml",
      rel_path: "dict/ai/input-delivery.dict.yaml",
      sha256: "dec4a83f4b1f7443a341b8f152d470167fc92e71a327b8ba9081e37b87911002",
      text: dict_text_5,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/message-type.dict.yaml",
      rel_path: "dict/ai/message-type.dict.yaml",
      sha256: "6b8ff4cd82c43d640a24b9476b1e4f33c57508b507ac6c0fa52cae9c0179c46e",
      text: dict_text_6,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/model-provider.dict.yaml",
      rel_path: "dict/ai/model-provider.dict.yaml",
      sha256: "5700dc6029f1cc5e6ceb7060c438d08b7aaccf7ca57ad63dce2de1e798925f73",
      text: dict_text_7,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/module-type.dict.yaml",
      rel_path: "dict/ai/module-type.dict.yaml",
      sha256: "8edd5a10b369b30fa3f3e95f34b5ebb0e74181d2040adb0930718d5b77f323e2",
      text: dict_text_8,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/project-language.dict.yaml",
      rel_path: "dict/ai/project-language.dict.yaml",
      sha256: "77d300f7545450afbc51996bb8517f51795aba88ad24514e06694e7f46db027e",
      text: dict_text_9,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/requirement-type.dict.yaml",
      rel_path: "dict/ai/requirement-type.dict.yaml",
      sha256: "b0e5c37945261eee4347107da8c1bd3c3a477cde3570e76e1e7469d8ad3a30f4",
      text: dict_text_10,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/rule-type.dict.yaml",
      rel_path: "dict/ai/rule-type.dict.yaml",
      sha256: "5905e50374f6aa682cf4571dc38eff4641930332862d16fcdbaabf7a96e3c41b",
      text: dict_text_11,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/session-status.dict.yaml",
      rel_path: "dict/ai/session-status.dict.yaml",
      sha256: "c297ae2773dd7b873e30e1e6f679dbbd53f92a68783109baff04b0e38a79f010",
      text: dict_text_12,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/status-type.dict.yaml",
      rel_path: "dict/ai/status-type.dict.yaml",
      sha256: "504394fd2fed26af25af6629153af8026f643c6d24dcccafb6208f2c6d4b135a",
      text: dict_text_13,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/todo-priority.dict.yaml",
      rel_path: "dict/ai/todo-priority.dict.yaml",
      sha256: "68db33a5628ac2865795b692c614d3a7b4ca9e4ac8897a78cc09a82a0db5147b",
      text: dict_text_14,
    },
    {
      path: "nop-ai/nop-ai-meta/src/main/resources/_vfs/dict/ai/todo-status.dict.yaml",
      rel_path: "dict/ai/todo-status.dict.yaml",
      sha256: "2db336ee1c92abf0bb945f0e52fb64c945345e0f63d67480fa86ca85f59404b6",
      text: dict_text_15,
    },
    {
      path: "nop-batch/nop-batch-meta/src/main/resources/_vfs/dict/batch/task-status.dict.yaml",
      rel_path: "dict/batch/task-status.dict.yaml",
      sha256: "c14083a619026293b8dbb5fb00bb4d60c8d923ce93a8a97c3567a08455ca6fdf",
      text: dict_text_16,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/access_modifier.dict.yaml",
      rel_path: "dict/code/access_modifier.dict.yaml",
      sha256: "d505f05380428f6965ebd75e66345da063d68fb5d7d1c658269d9594c959fc1f",
      text: dict_text_17,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/call_direction.dict.yaml",
      rel_path: "dict/code/call_direction.dict.yaml",
      sha256: "0228fa106e63761bcbaa8719e3d755091e9794bb7b3c0a06a31b353bafa10d8b",
      text: dict_text_18,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/call_type.dict.yaml",
      rel_path: "dict/code/call_type.dict.yaml",
      sha256: "30d661de30e410c680ab6b01c6c1551fc5d1b9d70f4bca9c5ad54da9c7ea9362",
      text: dict_text_19,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/dataflow_kind.dict.yaml",
      rel_path: "dict/code/dataflow_kind.dict.yaml",
      sha256: "eb55017a3ec8f9689f82233547e03e0863d2d99e072aa0a312d5220e1a9e0af6",
      text: dict_text_20,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/def_site_kind.dict.yaml",
      rel_path: "dict/code/def_site_kind.dict.yaml",
      sha256: "503de2493aed9249d2c610c32bf80526dd205ed5b5ecbb898041a8b6c6209435",
      text: dict_text_21,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/edge-type.dict.yaml",
      rel_path: "dict/code/edge-type.dict.yaml",
      sha256: "be2faf2c4cb335ebe4ed94f83f7d8a3f28aed1bda71f080fd056714cae4faad3",
      text: dict_text_22,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/hierarchy_direction.dict.yaml",
      rel_path: "dict/code/hierarchy_direction.dict.yaml",
      sha256: "1c3ccd9716b67d5058b6944507862946003228125ef60bfd9d519ecf1763aaee",
      text: dict_text_23,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/index_status.dict.yaml",
      rel_path: "dict/code/index_status.dict.yaml",
      sha256: "4aaee3940631e9cd79de9c968a95cf96eb8a793004ecf09beb61dae169333462",
      text: dict_text_24,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/language.dict.yaml",
      rel_path: "dict/code/language.dict.yaml",
      sha256: "9a302dcc37e9ae7a0849ebd47d726b9934cefc565a608695805ccba7fc4b9319",
      text: dict_text_25,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/metric_type.dict.yaml",
      rel_path: "dict/code/metric_type.dict.yaml",
      sha256: "bf01dda9194a94ae94aba444058d66afb453e9b9db2c38e59ba92750d9cf5eb2",
      text: dict_text_26,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/provenance.dict.yaml",
      rel_path: "dict/code/provenance.dict.yaml",
      sha256: "61eaff703875eaeebd5668339f247001ff93dd0fcbc8b8919bd886fbe9b9d971",
      text: dict_text_27,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/reference_kind.dict.yaml",
      rel_path: "dict/code/reference_kind.dict.yaml",
      sha256: "873d7d070d8391b99ee9b99e7a7bb4d7e71580db29024874d63fb2bf4decbd4c",
      text: dict_text_28,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/relation_type.dict.yaml",
      rel_path: "dict/code/relation_type.dict.yaml",
      sha256: "a49d961e1bc96360b43fadd808b9397ab8456e0d2a7a3caadce6e5824c3a5f1b",
      text: dict_text_29,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/semantic_relation_type.dict.yaml",
      rel_path: "dict/code/semantic_relation_type.dict.yaml",
      sha256: "af2e32484d41ba865071fb171bce17a85f2ccfc9f2c58d92616ed8934d01765f",
      text: dict_text_30,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/symbol_kind.dict.yaml",
      rel_path: "dict/code/symbol_kind.dict.yaml",
      sha256: "04dfdd18df4a4dfe0177372fa8e7eef8cb5d003530cc4013ed7441a7e124d414",
      text: dict_text_31,
    },
    {
      path: "nop-code/nop-code-meta/src/main/resources/_vfs/dict/code/unresolved_ref_status.dict.yaml",
      rel_path: "dict/code/unresolved_ref_status.dict.yaml",
      sha256: "3f86d5899427c578c668a6cbb9e12eda415e27b76c50528ddf578ae7dafd4eee",
      text: dict_text_32,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/dict/credential/scope.dict.yaml",
      rel_path: "dict/credential/scope.dict.yaml",
      sha256: "71c4860279fce6f1948e73af44dbaac48bd5ec9d95565e2936a1ba055891de4f",
      text: dict_text_33,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/alert-aggregation.dict.yaml",
      rel_path: "dict/datav/alert-aggregation.dict.yaml",
      sha256: "c3aaffe14cabad55ff00f9f0d1a99edd109b7579c4d31a8e6fcc73a351568b80",
      text: dict_text_34,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/alert-operator.dict.yaml",
      rel_path: "dict/datav/alert-operator.dict.yaml",
      sha256: "28527c9d015af68e1ccbd842b49f3eec5debfdf2391d74c53aa578bca079a88f",
      text: dict_text_35,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/alert-state.dict.yaml",
      rel_path: "dict/datav/alert-state.dict.yaml",
      sha256: "230062022cdb916ac3bbde002036546998e1420fb3be174001c8d4aac369a390",
      text: dict_text_36,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/chat-msg-role.dict.yaml",
      rel_path: "dict/datav/chat-msg-role.dict.yaml",
      sha256: "c73dc7952e9bce8574a641270f25b72ce5eb9e766d03340e01e1cd5925ca8f73",
      text: dict_text_37,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/dashboard-type.dict.yaml",
      rel_path: "dict/datav/dashboard-type.dict.yaml",
      sha256: "a758fbca39a01b951b11ee4368b11b7c741130e6fedb9feee07c51e6591deb75",
      text: dict_text_38,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/delivery-status.dict.yaml",
      rel_path: "dict/datav/delivery-status.dict.yaml",
      sha256: "93d168c369d1f7adaee0ee312c2730bcfea4f40abe2415222d681a2b953c5be6",
      text: dict_text_39,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/export-format.dict.yaml",
      rel_path: "dict/datav/export-format.dict.yaml",
      sha256: "f84da65d255131ecfaae416ea00ce03806106ffada37ec522783e2da7e207583",
      text: dict_text_40,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/export-source.dict.yaml",
      rel_path: "dict/datav/export-source.dict.yaml",
      sha256: "82078f3801f5c352ea6cd9fe98910880b6732ca4820152005f7bad80671029ab",
      text: dict_text_41,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/export-status.dict.yaml",
      rel_path: "dict/datav/export-status.dict.yaml",
      sha256: "239821886fdbec8457b2f29b406dbbcf2e54de16a02d11fa7f20d3d37e4fd5f8",
      text: dict_text_42,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/notify-channel.dict.yaml",
      rel_path: "dict/datav/notify-channel.dict.yaml",
      sha256: "45d52295a3b799f18eee8ea4c75adc9f056e74cf9bf0f16ba5ee188faf2d8c88",
      text: dict_text_43,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/panel-type.dict.yaml",
      rel_path: "dict/datav/panel-type.dict.yaml",
      sha256: "f27594363f66d74d580cdb12945a852b872ef89c77c37e23f1fca34d7cb1fd3b",
      text: dict_text_44,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/publish-status.dict.yaml",
      rel_path: "dict/datav/publish-status.dict.yaml",
      sha256: "37f258121f3c7d38151168ffb0b21d04243bae7beb501fa388b4f9a16b35d9cb",
      text: dict_text_45,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/report-task-status.dict.yaml",
      rel_path: "dict/datav/report-task-status.dict.yaml",
      sha256: "ed55ea4445edb8b21ec2726fff23da70bebf17ed0fce683d2581734b49630a06",
      text: dict_text_46,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/report-trigger-source.dict.yaml",
      rel_path: "dict/datav/report-trigger-source.dict.yaml",
      sha256: "114cfde2bba3271d631321e1ef0efbabff00892ac8852473c4e0d94db2ad7012",
      text: dict_text_47,
    },
    {
      path: "nop-datav/nop-datav-meta/src/main/resources/_vfs/dict/datav/screen-adaptor.dict.yaml",
      rel_path: "dict/datav/screen-adaptor.dict.yaml",
      sha256: "f3ae9f469c09069cdf627eef478f073f056081022c444e528f1e066c3797c3ff",
      text: dict_text_48,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/dict/ddd/routing-status.dict.yaml",
      rel_path: "dict/ddd/routing-status.dict.yaml",
      sha256: "156645821de60dbb5fb75b090fe5a12fddb0c2cb9d442250b2a60b8007d143f6",
      text: dict_text_49,
    },
    {
      path: "nop-demo/nop-ddd-demo/demo-ddd-meta/src/main/resources/_vfs/dict/ddd/transport-status.dict.yaml",
      rel_path: "dict/ddd/transport-status.dict.yaml",
      sha256: "7a1baee3af39b5e0611f280de3ac0719df5d158a2816e72a9d2069c4d391e5f0",
      text: dict_text_50,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/dict/test/doc/child-type.dict.yaml",
      rel_path: "dict/test/doc/child-type.dict.yaml",
      sha256: "7be927e38a26bc5d4419a7b73c9ad292d1fa2b8264093806fb327aa42c0a2874",
      text: dict_text_51,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/dict/dyn/app-status.dict.yaml",
      rel_path: "dict/dyn/app-status.dict.yaml",
      sha256: "1a38a62bdd9c97be3a413e027cbd3a0efa52f2d5865174a9fa161f0dd54b7adf",
      text: dict_text_52,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/dict/dyn/entity-store-type.dict.yaml",
      rel_path: "dict/dyn/entity-store-type.dict.yaml",
      sha256: "53dec40c8c337839ddeb54d67b2d235e0076ee0a96c8e9f0daa734d04575718b",
      text: dict_text_53,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/dict/dyn/function-type.dict.yaml",
      rel_path: "dict/dyn/function-type.dict.yaml",
      sha256: "cdd10d4be60b3ec5bb94e23340b6c906ba1b813f44d9f2a709ff465c1c050892",
      text: dict_text_54,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/dict/dyn/module-status.dict.yaml",
      rel_path: "dict/dyn/module-status.dict.yaml",
      sha256: "9e1dcbfa50faa8af5486c3ed4c47875f5e06e732779e5fdf44d7ddf201f3732b",
      text: dict_text_55,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/dict/dyn/page-schema-type.dict.yaml",
      rel_path: "dict/dyn/page-schema-type.dict.yaml",
      sha256: "52f4f4e1fbda94c0adebf44475c82bf42a86a8f9c0e79b74922ac9f2668f5dce",
      text: dict_text_56,
    },
    {
      path: "nop-dyn/nop-dyn-meta/src/main/resources/_vfs/dict/dyn/script-lang.dict.yaml",
      rel_path: "dict/dyn/script-lang.dict.yaml",
      sha256: "3a9d1fbef53cb12214723ccb81d026397a6d85c3b0b2ec80b0602a2c9d0cbb51",
      text: dict_text_57,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/dict/record/codec.dict.yaml",
      rel_path: "nop/dict/record/codec.dict.yaml",
      sha256: "03f15daa804c766960bfd0f218e7eff709666cd9780608b230fcc129ff19031c",
      text: dict_text_58,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/dict/web/page-schema-type.dict.yaml",
      rel_path: "dict/web/page-schema-type.dict.yaml",
      sha256: "870ce042bc7a9051b0ccef55178f5ec715e08287751c2b9a629c8985886df990",
      text: dict_text_59,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/block-strategy.dict.yaml",
      rel_path: "dict/job/block-strategy.dict.yaml",
      sha256: "8531cec578c1be10dc9f1f5d415a90f11dda2a22f7c45e934472922edbcc56da",
      text: dict_text_60,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/dispatch-mode.dict.yaml",
      rel_path: "dict/job/dispatch-mode.dict.yaml",
      sha256: "27966747b77d04e0ddbdc090009b06068356635e5078b1ffb1589d863f43e87a",
      text: dict_text_61,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/executor-kind.dict.yaml",
      rel_path: "dict/job/executor-kind.dict.yaml",
      sha256: "1c783b9ff0a0a16ab3a24e18bfd6353c8433a1f3a9890fa35dacf1da9990922a",
      text: dict_text_62,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/fire-status.dict.yaml",
      rel_path: "dict/job/fire-status.dict.yaml",
      sha256: "55b4bf08631a4abf12c4cb95c02255f80d22d3b089e01e476fca401118c6dfa1",
      text: dict_text_63,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/log-level.dict.yaml",
      rel_path: "dict/job/log-level.dict.yaml",
      sha256: "b8a6345c55ba3c97dc11f8450220f62891a1e1e570b599f22255f53caa668cc4",
      text: dict_text_64,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/repeat-anchor-unit.dict.yaml",
      rel_path: "dict/job/repeat-anchor-unit.dict.yaml",
      sha256: "7936e0ef786afab630ac2597a4578a9ba36843880830182c9f718961e44b9760",
      text: dict_text_65,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/schedule-status.dict.yaml",
      rel_path: "dict/job/schedule-status.dict.yaml",
      sha256: "cfcbd40b829201d5ec5d52624bba3a1c7b27d1e3cdb92654f6beeecc18de8010",
      text: dict_text_66,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/task-status.dict.yaml",
      rel_path: "dict/job/task-status.dict.yaml",
      sha256: "9996181697d3ab771da1ad28b2bad06302ad26ff03f0f0bc665ee8b602a5a0d9",
      text: dict_text_67,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/trigger-source.dict.yaml",
      rel_path: "dict/job/trigger-source.dict.yaml",
      sha256: "ba192a052f051abab52a449cc61b5a3fafe2a2a399628e01e7c3ba01a13d1be2",
      text: dict_text_68,
    },
    {
      path: "nop-job/nop-job-meta/src/main/resources/_vfs/dict/job/trigger-type.dict.yaml",
      rel_path: "dict/job/trigger-type.dict.yaml",
      sha256: "5d32407660ee3a2686facf5a1801a7a1e64671891987c5ec63767a521123147f",
      text: dict_text_69,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/active-status.dict.yaml",
      rel_path: "dict/core/active-status.dict.yaml",
      sha256: "ac5136555f9fa1673a560d44fe6d5ce840bdab73bddb8e0bce23a8adeb1761b0",
      text: dict_text_70,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/bool-flag.dict.yaml",
      rel_path: "dict/core/bool-flag.dict.yaml",
      sha256: "42f62b13d0ff548fffac9dbfd0c77cba21445fbf0bdd0b6d5f17d64ab232a239",
      text: dict_text_71,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/enabled-locale.dict.yaml",
      rel_path: "dict/core/enabled-locale.dict.yaml",
      sha256: "bf07719979007cbaaffe458c0a7cbeaa488dbfd7639eeac790d3478176dc70d5",
      text: dict_text_72,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/entity-relation-type.dict.yaml",
      rel_path: "dict/core/entity-relation-type.dict.yaml",
      sha256: "8372d5882d97ff302c49e6d9c758e1becc060a26c920f4b9a0d22f8a14e3324a",
      text: dict_text_73,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/filter-op.dict.yaml",
      rel_path: "dict/core/filter-op.dict.yaml",
      sha256: "13707d2abc990f290af2db89100fce099218f69fab462656caa62ea60f3364fa",
      text: dict_text_74,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/log-level.dict.yaml",
      rel_path: "dict/core/log-level.dict.yaml",
      sha256: "5e56d945b654fb6bdc985badbf03929205c671ff39b172b107d11dc288afef7e",
      text: dict_text_75,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/logic-operator.dict.yaml",
      rel_path: "dict/core/logic-operator.dict.yaml",
      sha256: "852ec2696befaeff514ba2755c8aa6b5d2b84503fca267fd1a8c8ed15f25cea8",
      text: dict_text_76,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/dict/core/simple-data-type.dict.yaml",
      rel_path: "dict/core/simple-data-type.dict.yaml",
      sha256: "60be1bc6d1893056e85b6c9c915be377985691ecd7f9ea3e4025a9cd0f687ca2",
      text: dict_text_77,
    },
    {
      path: "nop-kernel/nop-core/src/test/resources/_vfs/_delta/default/dict/core/enabled-locale.dict.yaml",
      rel_path: "_delta/default/dict/core/enabled-locale.dict.yaml",
      sha256: "23c6099512b402e0bc7cf89733cac7af4651e1e046c6865e873ba29d19c556ed",
      text: dict_text_78,
    },
    {
      path: "nop-kernel/nop-core/src/test/resources/_vfs/dict/test/my.dict.yaml",
      rel_path: "dict/test/my.dict.yaml",
      sha256: "ddffee162fa9dbab095b0783f7ff4307cbb8966ab7c6b354a622c8019f61c3f2",
      text: dict_text_79,
    },
    {
      path: "nop-kernel/nop-record-mapping/src/test/resources/_vfs/dict/test-status.dict.yaml",
      rel_path: "dict/test-status.dict.yaml",
      sha256: "e537fd6305b4fd4a887bba2f1322617b3f7160bf1a1a853b88210af87bc733d7",
      text: dict_text_80,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/dict/core/biz-var.dict.yaml",
      rel_path: "dict/core/biz-var.dict.yaml",
      sha256: "e2b1091c785071121f2f2678d0e286ad134cdc0a03ba2b06f3d598929ad2899e",
      text: dict_text_81,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/dict/core/java-type.dict.yaml",
      rel_path: "dict/core/java-type.dict.yaml",
      sha256: "283a4c3f9f0f9a9bd0836a44222221e79845bce0568416c405854047b3d798d1",
      text: dict_text_82,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/dict/core/std-data-type.dict.yaml",
      rel_path: "dict/core/std-data-type.dict.yaml",
      sha256: "6b0e72166a11fd5d4cbb697510c03a7620be9e06d747d2e8d2cbf737d23277fe",
      text: dict_text_83,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/dict/core/std-domain.dict.yaml",
      rel_path: "dict/core/std-domain.dict.yaml",
      sha256: "64d63d5fcf16073a003fb67f3cf688e7f88c7f7a347a96311db533632d8e60a5",
      text: dict_text_84,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/dict/core/std-query-method.dict.yaml",
      rel_path: "dict/core/std-query-method.dict.yaml",
      sha256: "3d5e1c40845353235f0bc5487570e60df0226d4cae56178b065067a01a7c44b4",
      text: dict_text_85,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/dict/core/std-sql-type.dict.yaml",
      rel_path: "dict/core/std-sql-type.dict.yaml",
      sha256: "f6820a8384e0afb8a40d74f637a39f9b0a1547144d9402f3ce8f58ed034ee939",
      text: dict_text_86,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/_delta/default/dict/core/enabled-locale.dict.yaml",
      rel_path: "_delta/default/dict/core/enabled-locale.dict.yaml",
      sha256: "23c6099512b402e0bc7cf89733cac7af4651e1e046c6865e873ba29d19c556ed",
      text: dict_text_87,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/dict/test/my.dict.yaml",
      rel_path: "dict/test/my.dict.yaml",
      sha256: "ddffee162fa9dbab095b0783f7ff4307cbb8966ab7c6b354a622c8019f61c3f2",
      text: dict_text_88,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/agg-func.dict.yaml",
      rel_path: "dict/meta/agg-func.dict.yaml",
      sha256: "f0592e91c8e5b28b5e0048943dfb6f0e5f47b72820b93f0a9fc8121f3548d4ef",
      text: dict_text_89,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/approve-status.dict.yaml",
      rel_path: "dict/meta/approve-status.dict.yaml",
      sha256: "37d77571c1b1d6f2264c867f80a0d2d423c722378d65309fe901dbcd867253a0",
      text: dict_text_90,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/business-domain-type.dict.yaml",
      rel_path: "dict/meta/business-domain-type.dict.yaml",
      sha256: "df8886d7af40b87599198c456ea27f7935a9b2b8f8ec4be99afef18dac5e4bd8",
      text: dict_text_91,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/change-event-type.dict.yaml",
      rel_path: "dict/meta/change-event-type.dict.yaml",
      sha256: "f9e0de69157a68ef05b3517f7d28de28abd7a0f8787cd04a12c47a8b060ad90f",
      text: dict_text_92,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/change-source.dict.yaml",
      rel_path: "dict/meta/change-source.dict.yaml",
      sha256: "9cba24c58e53e5daf2499be34100480ef546707f9163f2d4a1b9a25a9e970b44",
      text: dict_text_93,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/checkpoint-action-type.dict.yaml",
      rel_path: "dict/meta/checkpoint-action-type.dict.yaml",
      sha256: "813c3e5d1f3e3232a516b25d7c0da5b299d6acf36ab0235f1374531d41eca94c",
      text: dict_text_94,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/checkpoint-status.dict.yaml",
      rel_path: "dict/meta/checkpoint-status.dict.yaml",
      sha256: "2b41cb51002ddcb1ea132c3c094feb61cf4ffd70e485ef889f0853e04b5fc61d",
      text: dict_text_95,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/contract-status.dict.yaml",
      rel_path: "dict/meta/contract-status.dict.yaml",
      sha256: "a6a1b211f3a615e6c8ed9b865d93a25bbc6c3720c68266f18f8a8eb3d66e55e2",
      text: dict_text_96,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/data-product-lifecycle.dict.yaml",
      rel_path: "dict/meta/data-product-lifecycle.dict.yaml",
      sha256: "8745a5b91e00a513709834313c8634e66acd45589c3c202f3342a10b6694320f",
      text: dict_text_97,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/data-product-priority.dict.yaml",
      rel_path: "dict/meta/data-product-priority.dict.yaml",
      sha256: "2dc5f5703e6d83911945baa1c72446b5699ab415fb76297c7a7cdbb99d675e87",
      text: dict_text_98,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/data-product-type.dict.yaml",
      rel_path: "dict/meta/data-product-type.dict.yaml",
      sha256: "ccb44aeb09b8ae197600fbe3574c974c40d721a8988329547276d0a5fbfa74e9",
      text: dict_text_99,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/data-product-visibility.dict.yaml",
      rel_path: "dict/meta/data-product-visibility.dict.yaml",
      sha256: "7c81e7db699fb7060d53e882d583b1148c409aa3a5b8af64907f65d93ded4157",
      text: dict_text_100,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/datasource-status.dict.yaml",
      rel_path: "dict/meta/datasource-status.dict.yaml",
      sha256: "d9b80d376d3d17f4d6795d3f08918ea115615b67b35f13373c61495313a67118",
      text: dict_text_101,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/datasource-type.dict.yaml",
      rel_path: "dict/meta/datasource-type.dict.yaml",
      sha256: "7d7ad1e5339b652cde95ae47d2ac97b466ec154f85c7b622c12f95bf35ca1ac1",
      text: dict_text_102,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/dimension-type.dict.yaml",
      rel_path: "dict/meta/dimension-type.dict.yaml",
      sha256: "be5f9525b51f9f4c430617c84926461536494c6235243ec3183ae349fcb09f39",
      text: dict_text_103,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/entity-kind.dict.yaml",
      rel_path: "dict/meta/entity-kind.dict.yaml",
      sha256: "afe310053473a34f42b1f55a4f67aff32a94292f865f44140c0bdb10473e87e6",
      text: dict_text_104,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/entity-tag.dict.yaml",
      rel_path: "dict/meta/entity-tag.dict.yaml",
      sha256: "dc0e6c655bef3f4b3d8672392f1a2efde2db2f3475d09c2a39b2a3ff7bd45ae2",
      text: dict_text_105,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/field-kind.dict.yaml",
      rel_path: "dict/meta/field-kind.dict.yaml",
      sha256: "a4ba1f5d93c15d5907a16265c248cc4e55ec5934c8063bfa310c7335f5938068",
      text: dict_text_106,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/join-side.dict.yaml",
      rel_path: "dict/meta/join-side.dict.yaml",
      sha256: "ff7c93998d6fdf47628a663d3d49383bed3189d483513b78d0d4b3ffd923a065",
      text: dict_text_107,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/join-type.dict.yaml",
      rel_path: "dict/meta/join-type.dict.yaml",
      sha256: "f3a8e6d8ed0391deb06736c6e0fbf7aaa99e8ceaac96edef67dd087c9c39067d",
      text: dict_text_108,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/lineage-source.dict.yaml",
      rel_path: "dict/meta/lineage-source.dict.yaml",
      sha256: "391dda0fc98ac8d9e552a9a6eb744dd70ed31523a3f82e986d5ec2f143cc9814",
      text: dict_text_109,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/lineage-transform.dict.yaml",
      rel_path: "dict/meta/lineage-transform.dict.yaml",
      sha256: "c854db5830a03b3c6353fcc2b10807824011b6eab3fe6d9e6c42ef6ce59d4bce",
      text: dict_text_110,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/match-strategy.dict.yaml",
      rel_path: "dict/meta/match-strategy.dict.yaml",
      sha256: "7f2f698c0595f1e6ddac5ed96b9952d04746115c36514ddd812642d3784b72d8",
      text: dict_text_111,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/method-impl-kind.dict.yaml",
      rel_path: "dict/meta/method-impl-kind.dict.yaml",
      sha256: "a8b2247c96c4f7f80cb5f41eb90df74c4c0b979121372cb84f6f49548a95bade",
      text: dict_text_112,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/method-kind.dict.yaml",
      rel_path: "dict/meta/method-kind.dict.yaml",
      sha256: "ccf110c7855c19c516a38fb0a38dc498b198e77ff62a6c66ad1fed7eabc75dd2",
      text: dict_text_113,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/method-source.dict.yaml",
      rel_path: "dict/meta/method-source.dict.yaml",
      sha256: "767d1a8fc21c96838849c0e6f2b77d0c0182111520c91fded74227dfcab28557",
      text: dict_text_114,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/module-status.dict.yaml",
      rel_path: "dict/meta/module-status.dict.yaml",
      sha256: "ac1f4bfe3a9aa6f8ebc421bdbcd4ec17de75e02fb8129d677a9254b419a6c731",
      text: dict_text_115,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/pipeline-type.dict.yaml",
      rel_path: "dict/meta/pipeline-type.dict.yaml",
      sha256: "da27faa1a68da5252ab24dff60108d731120e31f1d451e966fbc54c95d15117a",
      text: dict_text_116,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/quality-entity-type.dict.yaml",
      rel_path: "dict/meta/quality-entity-type.dict.yaml",
      sha256: "02bde864e383e81acbc86e5bbe94cdc958d6e548b4cb451af26edc2badf9fd12",
      text: dict_text_117,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/quality-result-status.dict.yaml",
      rel_path: "dict/meta/quality-result-status.dict.yaml",
      sha256: "bbb00079661e6c99d87d47bf2a26368af047b16d301550da495beb5e21a62417",
      text: dict_text_118,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/quality-rule-type.dict.yaml",
      rel_path: "dict/meta/quality-rule-type.dict.yaml",
      sha256: "f07f78c8accfd295bbaa91a2f7aa191de42937a13b56347edce9738e53b89433",
      text: dict_text_119,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/quality-severity.dict.yaml",
      rel_path: "dict/meta/quality-severity.dict.yaml",
      sha256: "615b1c032d35d0d42f980aebbdb673d4e16fe26d2453d79246b9244613fb263e",
      text: dict_text_120,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/quality-trend-direction.dict.yaml",
      rel_path: "dict/meta/quality-trend-direction.dict.yaml",
      sha256: "0b3139fed77594a5aaf3a08f11a7f11b03fd71c01af9063fccf3226e7d6cb99d",
      text: dict_text_121,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/reconciliation-status.dict.yaml",
      rel_path: "dict/meta/reconciliation-status.dict.yaml",
      sha256: "96daa6c7c56d9d7f0600470ceadd3899d1aaa64fe4b85891601676bbd077b8e3",
      text: dict_text_122,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/relation-type.dict.yaml",
      rel_path: "dict/meta/relation-type.dict.yaml",
      sha256: "5f2e49f961de2dee499bf2e4e6663052d24d37f72a8079380363a0453dd8d863",
      text: dict_text_123,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/tag-label-source.dict.yaml",
      rel_path: "dict/meta/tag-label-source.dict.yaml",
      sha256: "1d36d9aca9c34a265c0269dce382fd60965c3fc0dcfb4d27ba5eb6ce8497be42",
      text: dict_text_124,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/tag-label-state.dict.yaml",
      rel_path: "dict/meta/tag-label-state.dict.yaml",
      sha256: "a7c14bf2dc7190788b3c6cad7969d033b84bd087dfe2d868cc50874caff6a289",
      text: dict_text_125,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/tag-label-type.dict.yaml",
      rel_path: "dict/meta/tag-label-type.dict.yaml",
      sha256: "e3d07c4d2b063d9902c9869d4e46712cc4476cb7abec8dc89c0bf854b17398d9",
      text: dict_text_126,
    },
    {
      path: "nop-metadata/nop-metadata-meta/src/main/resources/_vfs/dict/meta/tag-provider.dict.yaml",
      rel_path: "dict/meta/tag-provider.dict.yaml",
      sha256: "e9124b94921eb48bc0a07fc81f4569bd8d017d320735f0b3e0b22ae5f74adf58",
      text: dict_text_127,
    },
    {
      path: "nop-persistence/nop-orm-model/src/main/resources/_vfs/dict/orm/sql-kind.dict.yaml",
      rel_path: "dict/orm/sql-kind.dict.yaml",
      sha256: "aa3f32cb5907d7b9b7dc3568115b38731788963029d8dcb68143ad50f21818a2",
      text: dict_text_128,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/dict/rpt/data-display-mode.dict.yaml",
      rel_path: "dict/rpt/data-display-mode.dict.yaml",
      sha256: "d59226ab3dedca99c9cdbb3f52034bd7689c72a008f8b84c599773e6b569d000",
      text: dict_text_129,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/dict/retry/backoff-strategy.dict.yaml",
      rel_path: "dict/retry/backoff-strategy.dict.yaml",
      sha256: "ae2f81c1dac7f2562ea12642f8e3b1bb27e307772c3973cae867de4d05295959",
      text: dict_text_130,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/dict/retry/block-strategy.dict.yaml",
      rel_path: "dict/retry/block-strategy.dict.yaml",
      sha256: "37ede498ac2182f3dd7f04a14a6b97c6c044113755aa70fe9c3c9b5cb35e759e",
      text: dict_text_131,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/dict/retry/callback-trigger-type.dict.yaml",
      rel_path: "dict/retry/callback-trigger-type.dict.yaml",
      sha256: "bbcbba1d66e2f35f287709b6fbee55456de6a59e2d93b8e8ab6880fbebc050dd",
      text: dict_text_132,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/dict/retry/retry-attempt-status.dict.yaml",
      rel_path: "dict/retry/retry-attempt-status.dict.yaml",
      sha256: "0b07757c5027f9c29749aa4216a096828adb822e83b7d931f98bfd9492583b64",
      text: dict_text_133,
    },
    {
      path: "nop-retry/nop-retry-meta/src/main/resources/_vfs/dict/retry/retry-record-status.dict.yaml",
      rel_path: "dict/retry/retry-record-status.dict.yaml",
      sha256: "95a81958be0930079e7b9cfb1b99251eaba72eaf0ed28b3fbc50a724ac960931",
      text: dict_text_134,
    },
    {
      path: "nop-rule/nop-rule-meta/src/main/resources/_vfs/dict/rule/rule-type.dict.yaml",
      rel_path: "dict/rule/rule-type.dict.yaml",
      sha256: "2c1322f26907919c0bc9042e6641154e87e9a7a568e025c9c2ea889f51177ef9",
      text: dict_text_135,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/gender.dict.yaml",
      rel_path: "dict/auth/gender.dict.yaml",
      sha256: "298a48bdfc5d7dbc40e7ca88fec3585abaff54d9625d2fd59eaa41a71220ca7d",
      text: dict_text_136,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/login-status.dict.yaml",
      rel_path: "dict/auth/login-status.dict.yaml",
      sha256: "df9bb50db89277c87a706d323bff3ed13532243ade25871ca7c882f562341bcd",
      text: dict_text_137,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/login-type.dict.yaml",
      rel_path: "dict/auth/login-type.dict.yaml",
      sha256: "0be80584c2149bfe4f743644f5415bd40fe68a2b6e5d8c422b99f319bc54e07c",
      text: dict_text_138,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/logout-type.dict.yaml",
      rel_path: "dict/auth/logout-type.dict.yaml",
      sha256: "9eebac54f5fc3309d7ab02d9c47ca46c1c86a94322d952ab2355fec364d74d92",
      text: dict_text_139,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/mfa-type.dict.yaml",
      rel_path: "dict/auth/mfa-type.dict.yaml",
      sha256: "fa7c471e9ad12541bf654a128fe5e2babe705ca10393adb799ce25a119b8dee4",
      text: dict_text_140,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/resource-type.dict.yaml",
      rel_path: "dict/auth/resource-type.dict.yaml",
      sha256: "e6d91a68b88cbd51a60732851c9659955ec12ffd2a6b9b5c4669673c5e7a12d6",
      text: dict_text_141,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/tenant-status.dict.yaml",
      rel_path: "dict/auth/tenant-status.dict.yaml",
      sha256: "35b9bc1448f8672f3b9541943ae78fe855ab969ec63066145aa14a9d5da910ca",
      text: dict_text_142,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/user-status.dict.yaml",
      rel_path: "dict/auth/user-status.dict.yaml",
      sha256: "4b5775a600fa4f201d7ceefad50f3ed36db458e844bb00f68a5030b8f6c3612e",
      text: dict_text_143,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/dict/auth/user-type.dict.yaml",
      rel_path: "dict/auth/user-type.dict.yaml",
      sha256: "cf3a991fcd5a26fc3c81c19a885143d609520324f7bb2bea078d3019af3e770e",
      text: dict_text_144,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/dict/core/sys-event-status.dict.yaml",
      rel_path: "dict/core/sys-event-status.dict.yaml",
      sha256: "784af51eee5062d06b572b23b3c4622dd574bd12f938b3d456f8ae0ae4e30ff4",
      text: dict_text_145,
    },
    {
      path: "nop-sys/nop-sys-meta/src/main/resources/_vfs/dict/sys/sys-event-status.dict.yaml",
      rel_path: "dict/sys/sys-event-status.dict.yaml",
      sha256: "784af51eee5062d06b572b23b3c4622dd574bd12f938b3d456f8ae0ae4e30ff4",
      text: dict_text_146,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/dict/task/task-def-status.dict.yaml",
      rel_path: "dict/task/task-def-status.dict.yaml",
      sha256: "f05bbe2dbd9d87515d68ff3edcdd377bdb9f9a7a518af7cbce6f1914345382b9",
      text: dict_text_147,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/dict/task/task-status.dict.yaml",
      rel_path: "dict/task/task-status.dict.yaml",
      sha256: "79ef1e3151374485a6e2990f7aa7c648fee036a404eb1543860a582329e186a6",
      text: dict_text_148,
    },
    {
      path: "nop-task/nop-task-meta/src/main/resources/_vfs/dict/task/task-step-status.dict.yaml",
      rel_path: "dict/task/task-step-status.dict.yaml",
      sha256: "cb521437ecc03eeec3dc81a3606ef4d6dcbce7fd545965f32c37a7d4f81f8692",
      text: dict_text_149,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/dict/wf/approve-status.dict.yaml",
      rel_path: "dict/wf/approve-status.dict.yaml",
      sha256: "cff6b51a4b14f151336a91418ff25a20f9fed01f76c281f8265a4e063c024cbc",
      text: dict_text_150,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/dict/wf/wf-def-status.dict.yaml",
      rel_path: "dict/wf/wf-def-status.dict.yaml",
      sha256: "d45b7d043669be771b9e9901e2a038be6c66bdab47c0175026659fcf8377b949",
      text: dict_text_151,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/dict/wf/wf-status.dict.yaml",
      rel_path: "dict/wf/wf-status.dict.yaml",
      sha256: "6c5605fb0eda92985f77226b55d221d8463f3b7ac7846b8eaef240963a59c2aa",
      text: dict_text_152,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/dict/wf/wf-step-status.dict.yaml",
      rel_path: "dict/wf/wf-step-status.dict.yaml",
      sha256: "51b53b0ec98926c59ecc6d213f717f91639cf190283bcb1976c55755b3c14e0c",
      text: dict_text_153,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/dict/wf/wf-step-type.dict.yaml",
      rel_path: "dict/wf/wf-step-type.dict.yaml",
      sha256: "079b121d3e4c507af4df785eb3701267adea776b79f0e36488fa4dbbf6ecd869",
      text: dict_text_154,
    },
    {
      path: "nop-wf/nop-wf-meta/src/main/resources/_vfs/dict/wf/work-status.dict.yaml",
      rel_path: "dict/wf/work-status.dict.yaml",
      sha256: "30fcc8dab2cc7dd6c8730d51ba42030458de89fcde12c5747d7c8a54b4947f22",
      text: dict_text_155,
    },
  ]
}

///|
/// inventory `dict` family 全量 item 数（total = src + build）。
pub const EXPECTED_DICT_COUNT : Int32 = 311

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_DICT_SRC_COUNT : Int32 = 156

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_DICT_BUILD_COUNT : Int32 = 155

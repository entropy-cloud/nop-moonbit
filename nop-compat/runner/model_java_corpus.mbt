/// inventory `asset-java` family 全量语料（394 items = src 200 +
/// 构建副本 194（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-asset-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；src 文本项从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_asset_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// 二进制项（NUL 字节在位：xlsx 全族 src；other 族 ttf/png/docx 项）不经
/// 字符串字面量承载（无法无损 round-trip）→ 登记向量面 sha256 + byte_len
/// + magic4（前 4 字节 hex 锚），字节保真由 sha256 向量 + live-disk 守卫
/// 双闸承载（WI17 OQ3/OQ4 执行期裁定）。MoonBit 测试面无文件系统：
/// live-load 由生成器读取（本工具链无块字符串语法，逐行转义拼接承载）。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim；
/// 文本项 text=verbatim 嵌入）。
#derive(Eq, Debug)
pub(all) struct JavaCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 java_text_0
let java_text_0 : String = "package io.nop.xlang.xdef;\n" +
  "\n" +
  "public interface IStdDomainHandler {\n" +
  "\n" +
  "    String getName();\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_1
let java_text_1 : String = "package io.nop.xui.initialize;\n" +
  "\n" +
  "import io.nop.xlang.xdef.XDefConstants;\n" +
  "\n" +
  "public class VueNodeStdDomainHandler implements IStdDomainHandler {\n" +
  "\n" +
  "    @Override\n" +
  "    public String getName() {\n" +
  "        return XDefConstants.STD_DOMAIN_VUE_NODE;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_2
let java_text_2 : String = "package io.nop.xlang.xdef;\n" +
  "\n" +
  "import java.util.HashMap;\n" +
  "import java.util.Map;\n" +
  "\n" +
  "import io.nop.api.core.annotations.core.Description;\n" +
  "import io.nop.api.core.annotations.core.Locale;\n" +
  "import io.nop.api.core.annotations.core.StaticFactoryMethod;\n" +
  "\n" +
  "@Locale(\"zh-CN\")\n" +
  "public enum XDefBodyType {\n" +
  "    @Description(\"解析为列表，如果指定了xdef:key-attr，则按照key检查唯一性\") list,\n" +
  "\n" +
  "    @Description(\"最多只允许一个子节点\") union,\n" +
  "\n" +
  "    @Description(\"解析为Map，子节点名作为key\") map;\n" +
  "\n" +
  "    private static final Map<String, XDefBodyType> textMap = new HashMap<>();\n" +
  "\n" +
  "    static {\n" +
  "        for (XDefBodyType value : XDefBodyType.values()) {\n" +
  "            textMap.put(value.name(), value);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    @StaticFactoryMethod\n" +
  "    public static XDefBodyType fromText(String text) {\n" +
  "        return textMap.get(text);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_3
let java_text_3 : String = "package io.nop.xlang.xdef;\n" +
  "\n" +
  "public interface XDefConstants {\n" +
  "    String STD_DOMAIN_VUE_NODE = \"vue-node\";\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_4
let java_text_4 : String = "package io.nop.xlang.xdef;\n" +
  "\n" +
  "import java.util.HashMap;\n" +
  "import java.util.Map;\n" +
  "\n" +
  "import io.nop.api.core.annotations.core.Description;\n" +
  "import io.nop.api.core.annotations.core.Locale;\n" +
  "import io.nop.api.core.annotations.core.Option;\n" +
  "import io.nop.api.core.annotations.core.StaticFactoryMethod;\n" +
  "\n" +
  "@Locale(\"zh-CN\")\n" +
  "public enum XDefOverride {\n" +
  "    @Option(\"remove\") @Description(\"删除基类中的节点\") REMOVE(\"remove\"),\n" +
  "\n" +
  "    @Option(\"replace\") @Description(\"完全覆盖原有节点\") REPLACE(\"replace\"),\n" +
  "\n" +
  "    @Option(\"prepend\") @Description(\"合并属性，并前插子节点\") PREPEND(\"prepend\"),\n" +
  "\n" +
  "    @Option(\"append\") @Description(\"合并属性，并后插子节点\") APPEND(\"append\"),\n" +
  "\n" +
  "    @Option(\"merge\") @Description(\"合并属性，并按照标签名合并子节点\") MERGE(\"merge\"),\n" +
  "\n" +
  "    @Option(\"merge-replace\") @Description(\n" +
  "            \"合并属性，并覆盖子节点。可以通过设置属性为空字符串或者null来达到删除属性的效果\") MERGE_REPLACE(\n" +
  "            \"merge-replace\"),\n" +
  "\n" +
  "    @Option(\"bounded-merge\") @Description(\"只保留派生节点中定义过的子节点\") BOUNDED_MERGE(\"bounded-merge\"),\n" +
  "\n" +
  "    @Option(\"merge-super\") @Description(\"合并属性，嵌入super\") MERGE_SUPER(\"merge-super\");\n" +
  "\n" +
  "    private String text;\n" +
  "\n" +
  "    XDefOverride(String text) {\n" +
  "        this.text = text;\n" +
  "    }\n" +
  "\n" +
  "    public String getText() {\n" +
  "        return text;\n" +
  "    }\n" +
  "\n" +
  "    public String toString() {\n" +
  "        return text;\n" +
  "    }\n" +
  "\n" +
  "    private static final Map<String, XDefOverride> textMap = new HashMap<String, XDefOverride>();\n" +
  "\n" +
  "    static {\n" +
  "        for (XDefOverride value : XDefOverride.values()) {\n" +
  "            textMap.put(value.getText(), value);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    @StaticFactoryMethod\n" +
  "    public static XDefOverride fromText(String text) {\n" +
  "        return textMap.get(text);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_5
let java_text_5 : String = "package io.nop.xlang.xdef.domain;\n" +
  "\n" +
  "import io.nop.xlang.xdef.IStdDomainHandler;\n" +
  "\n" +
  "public class XJsonDomainHandler implements IStdDomainHandler {\n" +
  "    public static final XJsonDomainHandler INSTANCE = new XJsonDomainHandler();\n" +
  "\n" +
  "    @Override\n" +
  "    public String getName() {\n" +
  "        return \"xjson\";\n" +
  "    }\n" +
  "\n" +
  "    public XJsonDomainHandler instance() {\n" +
  "        return INSTANCE;\n" +
  "    }\n" +
  "\n" +
  "    public static class Sub {\n" +
  "        private String name;\n" +
  "        public final String age;\n" +
  "\n" +
  "        public String getName() {\n" +
  "            return this.name;\n" +
  "        }\n" +
  "\n" +
  "        public static class Sub {\n" +
  "            private String name;\n" +
  "\n" +
  "            public String getName() {\n" +
  "                return this.name;\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_6
let java_text_6 : String = "package demo.broken;\n" +
  "\n" +
  "class Hit {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_7
let java_text_7 : String = "package demo.broken;\n" +
  "\n" +
  "class Shifted {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_8
let java_text_8 : String = "package demo.broken;\n" +
  "\n" +
  "class Hit {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_9
let java_text_9 : String = "package demo.broken;\n" +
  "\n" +
  "class Hit {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_10
let java_text_10 : String = "package demo.broken;\n" +
  "\n" +
  "class Hit {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_11
let java_text_11 : String = "package demo.broken;\n" +
  "\n" +
  "class Clean {\n" +
  "\n" +
  "    int ok(int x) {\n" +
  "        return x * 3;\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_12
let java_text_12 : String = "package demo.broken;\n" +
  "\n" +
  "class Hit {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_13
let java_text_13 : String = "package demo.broken;\n" +
  "\n" +
  "class Clean {\n" +
  "\n" +
  "    int ok(int x) {\n" +
  "        return x * 4;\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_14
let java_text_14 : String = "package demo.broken;\n" +
  "\n" +
  "class Dirty {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_15
let java_text_15 : String = "class Warn {\n" +
  "    void x() {\n" +
  "        System.out.println(\"w\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_16
let java_text_16 : String = "class Clean {\n" +
  "    void x() {\n" +
  "        log.info(\"ok\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_17
let java_text_17 : String = "class Warn {\n" +
  "    void x() {\n" +
  "        System.out.println(\"w\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_18
let java_text_18 : String = "class Demo {\n" +
  "    void run(java.sql.Connection conn) {\n" +
  "        conn.close();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_19
let java_text_19 : String = "class Demo {\n" +
  "    void run(java.sql.Connection a, java.sql.Connection b) {\n" +
  "        a.close();\n" +
  "        b.close();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_20
let java_text_20 : String = "class Demo {\n" +
  "    void run(java.sql.Connection conn) {\n" +
  "        IoHelper.safeClose(conn.close());\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_21
let java_text_21 : String = "class Demo {\n" +
  "    void run(java.sql.Connection conn) {\n" +
  "        IoHelper.safeClose(conn);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_22
let java_text_22 : String = "public class Basic {\n" +
  "    boolean diff(int x, int y) {\n" +
  "        return x == y;\n" +
  "    }\n" +
  "\n" +
  "    boolean diffOther(String a, String b) {\n" +
  "        return a == b;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_23
let java_text_23 : String = "public class Clean {\n" +
  "    boolean same(int x) {\n" +
  "        return x == x;\n" +
  "    }\n" +
  "\n" +
  "    boolean sameExpr(int y) {\n" +
  "        return y + 1 == y + 1;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_24
let java_text_24 : String = "public class Basic {\n" +
  "    void run() {\n" +
  "        mode(get);\n" +
  "        mode(post);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_25
let java_text_25 : String = "public class Clean {\n" +
  "    void run() {\n" +
  "        mode(patch);\n" +
  "        mode(head);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_26
let java_text_26 : String = "public class Basic {\n" +
  "    int first(boolean x) {\n" +
  "        if (x) return 1;\n" +
  "        return 0;\n" +
  "    }\n" +
  "\n" +
  "    int second(boolean y) {\n" +
  "        if (y) return 2;\n" +
  "        return 9;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_27
let java_text_27 : String = "public class Clean {\n" +
  "    Object guarded(boolean c) {\n" +
  "        if (c) return null;\n" +
  "        return null;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_28
let java_text_28 : String = "public class Basic {\n" +
  "    void run() {\n" +
  "        int value = 1;\n" +
  "        int code = 2;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_29
let java_text_29 : String = "public class Clean {\n" +
  "    void run() {\n" +
  "        int Value = 3;\n" +
  "        int count2 = 4;\n" +
  "        int MAX = 5;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_30
let java_text_30 : String = "public class Basic {\n" +
  "    boolean same(int x) {\n" +
  "        return x == x;\n" +
  "    }\n" +
  "\n" +
  "    boolean sameExpr(int y) {\n" +
  "        return y + 1 == y + 1;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_31
let java_text_31 : String = "public class Clean {\n" +
  "    boolean diff(int x, int y) {\n" +
  "        return x == y;\n" +
  "    }\n" +
  "\n" +
  "    boolean diffConst(int n) {\n" +
  "        return n == 0;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_32
let java_text_32 : String = "public class Clean {\n" +
  "    String greet(String name) {\n" +
  "        return name.foo();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_33
let java_text_33 : String = "public class Basic {\n" +
  "    int simple(int x) {\n" +
  "        return x;\n" +
  "    }\n" +
  "\n" +
  "    int direct(int y) {\n" +
  "        return y;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_34
let java_text_34 : String = "public class Clean {\n" +
  "    int deep(int a) {\n" +
  "        return a.b().c();\n" +
  "    }\n" +
  "\n" +
  "    int deeper(int a) {\n" +
  "        return a.b().c().d();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_35
let java_text_35 : String = "package demo;\n" +
  "\n" +
  "class Basic {\n" +
  "\n" +
  "    void log(String msg) {\n" +
  "        System.out.println(msg);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_36
let java_text_36 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "\n" +
  "    int twice(int x) {\n" +
  "        return x * 2;\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_37
let java_text_37 : String = "package demo;\n" +
  "\n" +
  "class MultiLine {\n" +
  "\n" +
  "    Object late() {\n" +
  "        return foo.invoke(\n" +
  "                \"x\");\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_38
let java_text_38 : String = "package demo;\n" +
  "\n" +
  "class CleanDispatch {\n" +
  "\n" +
  "    Object direct() {\n" +
  "        return foo.bar();\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_39
let java_text_39 : String = "class Constant {\n" +
  "    int retries() {\n" +
  "        int retries = 3;\n" +
  "        return retries;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_40
let java_text_40 : String = "class Computed {\n" +
  "    int retries(int base) {\n" +
  "        int computed = base * 2;\n" +
  "        return computed;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_41
let java_text_41 : String = "class Self {\n" +
  "    int run(int input) {\n" +
  "        int x = input;\n" +
  "        x = x;\n" +
  "        return x;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_42
let java_text_42 : String = "class Clean {\n" +
  "    int run(int input) {\n" +
  "        int x = input;\n" +
  "        x = input + 1;\n" +
  "        return x;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_43
let java_text_43 : String = "class Dead {\n" +
  "    int run(int input) {\n" +
  "        int unused = input + 1;\n" +
  "        int keep = 2;\n" +
  "        return keep;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_44
let java_text_44 : String = "class Clean {\n" +
  "    int run(int input) {\n" +
  "        int used = input + 1;\n" +
  "        int doubled = used * 2;\n" +
  "        return doubled;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_45
let java_text_45 : String = "class Complex {\n" +
  "    int score(int a, int b) {\n" +
  "        int total = 0;\n" +
  "        if (a > 0) {\n" +
  "            total += 1;\n" +
  "        }\n" +
  "        for (int i = 0; i < b; i++) {\n" +
  "            total += i;\n" +
  "        }\n" +
  "        while (total > 100) {\n" +
  "            total -= 100;\n" +
  "        }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_46
let java_text_46 : String = "class Simple {\n" +
  "    int answer() {\n" +
  "        return 42;\n" +
  "    }\n" +
  "\n" +
  "    int negate(int x) {\n" +
  "        if (x > 0) {\n" +
  "            return -x;\n" +
  "        }\n" +
  "        return x;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_47
let java_text_47 : String = "class Deep {\n" +
  "    int drill(int a, int b, int c, int d, int e, int f) {\n" +
  "        int total = 0;\n" +
  "        if (a > 0) {\n" +
  "            if (b > 0) {\n" +
  "                if (c > 0) {\n" +
  "                    if (d > 0) {\n" +
  "                        if (e > 0) {\n" +
  "                            if (f > 0) {\n" +
  "                                total += 1;\n" +
  "                            }\n" +
  "                        }\n" +
  "                    }\n" +
  "                }\n" +
  "            }\n" +
  "        }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_48
let java_text_48 : String = "class Calm {\n" +
  "    int score(int a, int b) {\n" +
  "        int total = 0;\n" +
  "        if (a > 0) {\n" +
  "            total += 1;\n" +
  "        } else {\n" +
  "            total -= 1;\n" +
  "        }\n" +
  "        while (total > 100) {\n" +
  "            total -= 100;\n" +
  "        }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_49
let java_text_49 : String = "class Hot {\n" +
  "    int score(int a, int b) {\n" +
  "        int total = 0;\n" +
  "        if (a > 0) { total += 1; }\n" +
  "        if (a > 1) { total += 2; }\n" +
  "        if (a > 2) { total += 3; }\n" +
  "        if (a > 3) { total += 4; }\n" +
  "        if (a > 4) { total += 5; }\n" +
  "        if (a > 5) { total += 6; }\n" +
  "        if (a > 6) { total += 7; }\n" +
  "        if (a > 7) { total += 8; }\n" +
  "        if (a > 8) { total += 9; }\n" +
  "        if (a > 9) { total += 10; }\n" +
  "        if (a > 10) { total += 11; }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_50
let java_text_50 : String = "class Calm {\n" +
  "    int score(int a, int b) {\n" +
  "        int total = 0;\n" +
  "        if (a > 0) {\n" +
  "            total += 1;\n" +
  "        }\n" +
  "        for (int i = 0; i < b; i++) {\n" +
  "            total += i;\n" +
  "        }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_51
let java_text_51 : String = "class Branchy {\n" +
  "    int pick(int a) {\n" +
  "        int total = 0;\n" +
  "        if (a == 1) { total += 1; }\n" +
  "        if (a == 2) { total += 2; }\n" +
  "        if (a == 3) { total += 3; }\n" +
  "        if (a == 4) { total += 4; }\n" +
  "        if (a == 5) { total += 5; }\n" +
  "        if (a == 6) { total += 6; }\n" +
  "        if (a == 7) { total += 7; }\n" +
  "        if (a == 8) { total += 8; }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_52
let java_text_52 : String = "class Calm {\n" +
  "    int pick(int a) {\n" +
  "        int total = 0;\n" +
  "        if (a == 1) {\n" +
  "            total += 1;\n" +
  "        }\n" +
  "        if (a == 2) {\n" +
  "            total += 2;\n" +
  "        }\n" +
  "        return total;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_53
let java_text_53 : String = "class Shadow {\n" +
  "    private int value = 1;\n" +
  "\n" +
  "    int pick() {\n" +
  "        int value = 2;\n" +
  "        return value;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_54
let java_text_54 : String = "class Clean {\n" +
  "    private int total = 1;\n" +
  "\n" +
  "    int add(int delta) {\n" +
  "        int local = total + delta;\n" +
  "        return local;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_55
let java_text_55 : String = "class Sealed {\n" +
  "    public final String greet() {\n" +
  "        return \"hi\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_56
let java_text_56 : String = "class Plain {\n" +
  "    public String greet() {\n" +
  "        return \"hi\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_57
let java_text_57 : String = "class Bad {\n" +
  "    void run(MySink sink) {\n" +
  "        String payload = \"data\";\n" +
  "        payload.error(\"boom\");\n" +
  "        sink.log(\"custom receiver resolves in the same compilation unit\");\n" +
  "    }\n" +
  "\n" +
  "    static class MySink {\n" +
  "        void log(String message) {\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_58
let java_text_58 : String = "class Clean {\n" +
  "    java.util.logging.Logger log = java.util.logging.Logger.getLogger(\"demo\");\n" +
  "\n" +
  "    void run() {\n" +
  "        log.info(\"started\");\n" +
  "        log.warn(\"careful\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_59
let java_text_59 : String = "final class Locked {\n" +
  "    public final String greet() {\n" +
  "        return \"hi\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_60
let java_text_60 : String = "class Open {\n" +
  "    public String hello() {\n" +
  "        return \"hi\";\n" +
  "    }\n" +
  "\n" +
  "    private String secret() {\n" +
  "        return \"x\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_61
let java_text_61 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run() {\n" +
  "        try {\n" +
  "            work();\n" +
  "        } catch (NullPointerException e) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_62
let java_text_62 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run() {\n" +
  "        try {\n" +
  "            work();\n" +
  "        } catch (RuntimeException e) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_63
let java_text_63 : String = "package demo;\n" +
  "\n" +
  "import java.util.ArrayList;\n" +
  "import java.util.HashMap;\n" +
  "import java.util.List;\n" +
  "import java.util.Map;\n" +
  "\n" +
  "class Bad {\n" +
  "    Map<String, String> build() {\n" +
  "        return new HashMap<String, String>() {\n" +
  "            {\n" +
  "                put(\"a\", \"b\");\n" +
  "            }\n" +
  "        };\n" +
  "    }\n" +
  "\n" +
  "    List<Integer> numbers() {\n" +
  "        return new ArrayList<Integer>() {\n" +
  "            {\n" +
  "                add(1);\n" +
  "            }\n" +
  "        };\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_64
let java_text_64 : String = "package demo;\n" +
  "\n" +
  "import java.util.HashMap;\n" +
  "import java.util.Map;\n" +
  "\n" +
  "class Clean {\n" +
  "    Map<String, String> build() {\n" +
  "        Map<String, String> map = new HashMap<>();\n" +
  "        map.put(\"a\", \"b\");\n" +
  "        Runnable task = new Runnable() {\n" +
  "            public void run() {\n" +
  "            }\n" +
  "        };\n" +
  "        return map;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_65
let java_text_65 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run(boolean flag, boolean other) {\n" +
  "        if (flag) {\n" +
  "        }\n" +
  "        if (other) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_66
let java_text_66 : String = "package demo;\n" +
  "\n" +
  "class Boundary {\n" +
  "    void run(boolean a) {\n" +
  "        if (a) {\n" +
  "        } else {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_67
let java_text_67 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run(boolean flag, boolean other) {\n" +
  "        if (flag) {\n" +
  "            work();\n" +
  "        }\n" +
  "        if (other) {\n" +
  "            // intentionally empty: handled upstream\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_68
let java_text_68 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    private final Object lock = new Object();\n" +
  "    private final Object other = new Object();\n" +
  "\n" +
  "    void run() {\n" +
  "        synchronized (lock) {\n" +
  "        }\n" +
  "        synchronized (other) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_69
let java_text_69 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    private final Object lock = new Object();\n" +
  "\n" +
  "    void run() {\n" +
  "        synchronized (lock) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_70
let java_text_70 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void boxed() {\n" +
  "        Integer count = new Integer(5);\n" +
  "        Long total = new Long(10L);\n" +
  "        Double ratio = new Double(0.5);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_71
let java_text_71 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    Integer boxed(int raw) {\n" +
  "        Integer count = Integer.valueOf(raw);\n" +
  "        Long total = 10L;\n" +
  "        return count;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_72
let java_text_72 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void fail(RuntimeException ex) {\n" +
  "        ex.printStackTrace();\n" +
  "        ex.printStackTrace(System.out);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_73
let java_text_73 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void fail(RuntimeException ex) {\n" +
  "        LOG.error(\"failed\", ex);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_74
let java_text_74 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void fail(int code) {\n" +
  "        System.exit(code);\n" +
  "        System.exit(0);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_75
let java_text_75 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    int identity(int code) {\n" +
  "        return code;\n" +
  "    }\n" +
  "\n" +
  "    long now() {\n" +
  "        return System.currentTimeMillis();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_76
let java_text_76 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run() {\n" +
  "        try {\n" +
  "            work();\n" +
  "        } finally {\n" +
  "            throw new IllegalStateException(\"cleanup failed\");\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_77
let java_text_77 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run(boolean bad) {\n" +
  "        try {\n" +
  "            if (bad) {\n" +
  "                throw new IllegalStateException(\"input\");\n" +
  "            }\n" +
  "        } finally {\n" +
  "            cleanup();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void cleanup() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_78
let java_text_78 : String = "package demo;\n" +
  "\n" +
  "class NopOrderBizModel extends CrudBizModel<OrderEntity> {\n" +
  "\n" +
  "    OrderEntity load(String id) {\n" +
  "        return dao().getEntityById(id);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_79
let java_text_79 : String = "package demo;\n" +
  "\n" +
  "class NopRepoBizModel extends CrudBizModel<RepoEntity> {\n" +
  "\n" +
  "    void sync(java.util.List<String> ids) {\n" +
  "        if (ids.isEmpty()) {\n" +
  "            dao().saveEntity(buildDefault());\n" +
  "        } else {\n" +
  "            for (String id : ids) {\n" +
  "                dao().removeEntity(id);\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // nested class boundary: the nearest enclosing class_declaration is\n" +
  "    // Inner (no CrudBizModel superclass), so the call is filtered\n" +
  "    static class Inner {\n" +
  "        void touch() {\n" +
  "            dao().clearAll();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_80
let java_text_80 : String = "package demo;\n" +
  "\n" +
  "// filter path: plain class without a CrudBizModel superclass\n" +
  "class PlainService {\n" +
  "\n" +
  "    OrderEntity load(String id) {\n" +
  "        return dao().getEntityById(id);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  "\n" +
  "// filter path: CrudBizModel subclass but no dao() call at all\n" +
  "class NopOtherBizModel {\n" +
  "\n" +
  "    OrderEntity load(String id) {\n" +
  "        return get(id);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_81
let java_text_81 : String = "package demo;\n" +
  "\n" +
  "class NopOrderBizModel extends CrudBizModel<OrderEntity> {\n" +
  "\n" +
  "    OrderEntity load(String id) {\n" +
  "        return dao().getEntityById(id);\n" +
  "    }\n" +
  "\n" +
  "    void store(OrderEntity entity) {\n" +
  "        dao().saveEntity(entity);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_82
let java_text_82 : String = "package demo;\n" +
  "\n" +
  "class NopRepoBizModel extends CrudBizModel<RepoEntity> {\n" +
  "\n" +
  "    java.util.List<RepoEntity> search(String q) {\n" +
  "        return dao().findAllByQuery(newQuery(q));\n" +
  "    }\n" +
  "\n" +
  "    OrderEntity proxy(String id) {\n" +
  "        return dao().getEntityById(translate(id));\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_83
let java_text_83 : String = "package demo;\n" +
  "\n" +
  "// filter path: CrudBizModel subclass, but dao() chain calls a non-bypass method\n" +
  "class NopOrderBizModel extends CrudBizModel<OrderEntity> {\n" +
  "\n" +
  "    OrderEntity load(String id) {\n" +
  "        return dao().otherMethod(id);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  "\n" +
  "// filter path: bypass method shape, but no CrudBizModel superclass\n" +
  "class PlainService {\n" +
  "\n" +
  "    OrderEntity load(String id) {\n" +
  "        return dao().saveEntity(id);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_84
let java_text_84 : String = "package demo;\n" +
  "\n" +
  "interface IOrderBiz extends ICrudBiz<OrderEntity> {\n" +
  "\n" +
  "    OrderEntity get(String id, IServiceContext ctx);\n" +
  "\n" +
  "    @BizQuery\n" +
  "    OrderEntity find(String id, IServiceContext ctx);\n" +
  "\n" +
  "    void remove(String id, IServiceContext ctx);\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_85
let java_text_85 : String = "package demo;\n" +
  "\n" +
  "interface IRepoBiz<T> extends ICrudBiz<T> {\n" +
  "\n" +
  "    T require(String id, IServiceContext ctx);\n" +
  "\n" +
  "    @BizQuery\n" +
  "    java.util.List<T> list(IServiceContext ctx);\n" +
  "\n" +
  "    void deleteAll(IServiceContext ctx);\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_86
let java_text_86 : String = "package demo;\n" +
  "\n" +
  "interface IOrderBiz extends ICrudBiz<OrderEntity> {\n" +
  "\n" +
  "    @BizQuery\n" +
  "    OrderEntity get(@Name String id, IServiceContext ctx);\n" +
  "\n" +
  "    @BizMutation\n" +
  "    OrderEntity save(@Name OrderEntity entity, IServiceContext ctx);\n" +
  "\n" +
  "    @BizAction(\"approve\")\n" +
  "    void approve(@Name String id, IServiceContext ctx);\n" +
  "\n" +
  "}\n" +
  "\n" +
  "// filter path: interface name does not match the I*Biz convention\n" +
  "interface NotBizLike {\n" +
  "\n" +
  "    void plain(String id);\n" +
  "\n" +
  "}\n" +
  "\n" +
  "// filter path: I*Biz name but no ICrudBiz extension\n" +
  "interface IPlainBiz {\n" +
  "\n" +
  "    void noContract(String id);\n" +
  "\n" +
  "}\n" +
  "\n" +
  "// filter path: biz-like class name, but not an interface\n" +
  "class IWeirdBiz {\n" +
  "\n" +
  "    public void decoy(String id) {\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_87
let java_text_87 : String = "package demo;\n" +
  "\n" +
  "interface IOrderBiz extends ICrudBiz<OrderEntity> {\n" +
  "\n" +
  "    OrderEntity get(String id);\n" +
  "\n" +
  "    OrderEntity find(String id, IServiceContext ctx);\n" +
  "\n" +
  "    void reload();\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_88
let java_text_88 : String = "package demo;\n" +
  "\n" +
  "interface IRepoBiz<T> extends ICrudBiz<T> {\n" +
  "\n" +
  "    void loadAll(String pattern, String... parts);\n" +
  "\n" +
  "    T get(String id, IServiceContext ctx, String extra);\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_89
let java_text_89 : String = "package demo;\n" +
  "\n" +
  "interface IOrderBiz extends ICrudBiz<OrderEntity> {\n" +
  "\n" +
  "    OrderEntity get(String id, IServiceContext ctx);\n" +
  "\n" +
  "    OrderEntity require(String id, FieldSelectionBean selection, IServiceContext ctx);\n" +
  "\n" +
  "}\n" +
  "\n" +
  "// filter path: interface name does not match the I*Biz convention\n" +
  "interface NotBizLike {\n" +
  "\n" +
  "    void plain(String id);\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_90
let java_text_90 : String = "class Basic {\n" +
  "    void m() {\n" +
  "        System.out.println(\"debugging\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_91
let java_text_91 : String = "class Clean {\n" +
  "    int add(int a, int b) {\n" +
  "        return a + b;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_92
let java_text_92 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run() throws Exception {\n" +
  "        try {\n" +
  "            risky();\n" +
  "        } finally {\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void risky() throws Exception {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_93
let java_text_93 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run() throws Exception {\n" +
  "        try {\n" +
  "            risky();\n" +
  "        } finally {\n" +
  "            cleanup();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void risky() throws Exception {\n" +
  "    }\n" +
  "\n" +
  "    void cleanup() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_94
let java_text_94 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    boolean check(String name) {\n" +
  "        if (name.equals(null)) {\n" +
  "            return true;\n" +
  "        }\n" +
  "        return false;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_95
let java_text_95 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    boolean check(String name, String other) {\n" +
  "        if (name != null) {\n" +
  "            return name.equals(other);\n" +
  "        }\n" +
  "        return other == null;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_96
let java_text_96 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run() {\n" +
  "        try {\n" +
  "            work();\n" +
  "        } catch (Throwable t) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_97
let java_text_97 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run() {\n" +
  "        try {\n" +
  "            work();\n" +
  "        } catch (IllegalStateException e) {\n" +
  "            work();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_98
let java_text_98 : String = "package demo;\n" +
  "\n" +
  "class Basic {\n" +
  "\n" +
  "    void load(String id) {\n" +
  "        try {\n" +
  "            load0(id);\n" +
  "        } catch (Exception e) {\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_99
let java_text_99 : String = "package demo;\n" +
  "\n" +
  "class Boundary {\n" +
  "\n" +
  "    void multi(String raw) {\n" +
  "        try {\n" +
  "            step1();\n" +
  "        } catch (IllegalStateException e) {\n" +
  "        } catch (IllegalArgumentException e2) {\n" +
  "        }\n" +
  "        try {\n" +
  "            step2();\n" +
  "        } catch (Exception e) {\n" +
  "            try {\n" +
  "                step3();\n" +
  "            } catch (Error fatal) {\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_100
let java_text_100 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "\n" +
  "    int parse(String raw) {\n" +
  "        try {\n" +
  "            return Integer.parseInt(raw);\n" +
  "        } catch (NumberFormatException e) {\n" +
  "            throw new NopAiException(\"Failed to parse number\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void tolerated() {\n" +
  "        try {\n" +
  "            probe();\n" +
  "        } catch (IllegalStateException e) {\n" +
  "            // intentionally ignored: probe failure is non-fatal\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_101
let java_text_101 : String = "package demo;\n" +
  "\n" +
  "/**\n" +
  " * Invalid catch blocks: getMessage is the only trace-bearing use and the\n" +
  " * catch does not rethrow (ast-grep java-lint-getmessage-only semantics).\n" +
  " */\n" +
  "class Basic {\n" +
  "\n" +
  "    // the canonical shape from the ast-grep rule header\n" +
  "    void logMessageOnly() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.error(\"Failed: {}\", e.getMessage());\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // warn variant\n" +
  "    void warnMessageOnly() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.warn(\"failed with \" + e.getMessage());\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_102
let java_text_102 : String = "package demo;\n" +
  "\n" +
  "/**\n" +
  " * Boundary shapes for no-log-getmessage: a throw mentioned only in a comment\n" +
  " * cannot exempt (AST signals are structural), and the getMessage use is\n" +
  " * found even nested inside a lambda (stopBy: end is a full DFS).\n" +
  " */\n" +
  "class Boundary {\n" +
  "\n" +
  "    void commentThrowDoesNotExempt() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            // throw new RuntimeException(e) in a comment is not a rethrow\n" +
  "            LOG.warn(\"failed with {}\", e.getMessage());\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void deepInsideLambda() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            Runnable r = () -> LOG.debug(\"msg {}\", e.getMessage());\n" +
  "            r.run();\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_103
let java_text_103 : String = "package demo;\n" +
  "\n" +
  "/**\n" +
  " * Compliant catch blocks for no-log-getmessage: the exception object (not\n" +
  " * only its message) reaches the logger, or the catch rethrows.\n" +
  " */\n" +
  "class Clean {\n" +
  "\n" +
  "    // full stack trace preserved: only the exception object is logged.\n" +
  "    // (Note: the ast-grep original's \"Good\" example LOG.error(msg,\n" +
  "    // e.getMessage(), e) is still flagged by that rule's own matchers —\n" +
  "    // only a rethrow exempts; nop-lint keeps the identical semantics and\n" +
  "    // records the imprecision in the plan comparison table.)\n" +
  "    void logsFullException() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.error(\"Failed: {}\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // rethrow exempt: getMessage use plus a throw in the same catch\n" +
  "    void getMessageThenRethrow() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.warn(\"retrying after {}\", e.getMessage());\n" +
  "            throw new RuntimeException(e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // no getMessage at all\n" +
  "    void noMessageUse() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.error(\"Failed\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // getMessage use outside any catch clause is not this rule's concern\n" +
  "    void messageOutsideCatch() {\n" +
  "        String label = config.getMessage();\n" +
  "        LOG.info(label);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_104
let java_text_104 : String = "package demo;\n" +
  "\n" +
  "class Basic {\n" +
  "\n" +
  "    void load(String id) {\n" +
  "        if (id == null) {\n" +
  "            throw new RuntimeException(\"id is null\");\n" +
  "        }\n" +
  "        throw new Exception();\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_105
let java_text_105 : String = "package demo;\n" +
  "\n" +
  "class Boundary {\n" +
  "\n" +
  "    <T> T pick(T first) {\n" +
  "        if (first == null) {\n" +
  "            throw new Throwable(\"no first\", null);\n" +
  "        }\n" +
  "        return first;\n" +
  "    }\n" +
  "\n" +
  "    static class Inner {\n" +
  "        void nested(java.util.List<String> items) {\n" +
  "            for (String item : items) {\n" +
  "                if (item.isEmpty()) {\n" +
  "                    throw new Exception(\"empty item\");\n" +
  "                }\n" +
  "            }\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_106
let java_text_106 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "\n" +
  "    int parse(String raw) {\n" +
  "        if (raw == null) {\n" +
  "            throw new NopException(MyErrors.ERR_INVALID_ARG);\n" +
  "        }\n" +
  "        try {\n" +
  "            return Integer.parseInt(raw);\n" +
  "        } catch (NumberFormatException e) {\n" +
  "            throw new NopAiException(\"Failed to parse number\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_107
let java_text_107 : String = "public class Basic {\n" +
  "    void simple() throws RuntimeException {\n" +
  "    }\n" +
  "\n" +
  "    void qualified() throws java.lang.Error {\n" +
  "    }\n" +
  "\n" +
  "    void base() throws Throwable {\n" +
  "    }\n" +
  "\n" +
  "    void multi() throws java.io.IOException, RuntimeException, Error {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_108
let java_text_108 : String = "import java.io.IOException;\n" +
  "\n" +
  "public class Clean {\n" +
  "    void concrete() throws IOException {\n" +
  "    }\n" +
  "\n" +
  "    void nopStyle() throws NopException {\n" +
  "    }\n" +
  "\n" +
  "    void legacy() throws Exception {\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public void overridden() throws RuntimeException {\n" +
  "    }\n" +
  "\n" +
  "    void multi() throws IOException, NopException {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_109
let java_text_109 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void require(String msg) {\n" +
  "        if (msg == null) {\n" +
  "            throw new NullPointerException();\n" +
  "        }\n" +
  "        throw new NullPointerException(\"msg was null\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_110
let java_text_110 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void require(String msg) {\n" +
  "        if (msg == null) {\n" +
  "            throw new IllegalArgumentException(\"msg required\");\n" +
  "        }\n" +
  "        throw new IllegalStateException(\"unreachable\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_111
let java_text_111 : String = "package demo;\n" +
  "\n" +
  "/**\n" +
  " * Invalid catch blocks: each is a silent swallow (no good signal inside the\n" +
  " * body). mjs check-silent-swallow fixture semantics: violation, plus the\n" +
  " * comment-bypass and log-then-continue shapes the gate must keep catching.\n" +
  " */\n" +
  "class Basic {\n" +
  "\n" +
  "    // mjs fixture 'violation': log + return, no signal\n" +
  "    void violation() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.warn(\"ignored\", e);\n" +
  "            return null;\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // log-and-continue only\n" +
  "    void logAndContinue() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.warn(\"ignored\", e);\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_112
let java_text_112 : String = "package demo;\n" +
  "\n" +
  "/**\n" +
  " * Boundary shapes for silent-swallow (mjs fixture 'comment-bypass' family):\n" +
  " * signals appear ONLY inside comments or strings, so the catch remains a\n" +
  " * silent swallow; a signal in the catch header's parameter type does not\n" +
  " * exempt the body (the mjs gate scans the brace span only, field: body).\n" +
  " */\n" +
  "class Boundary {\n" +
  "\n" +
  "    // mjs fixture 'comment-bypass': the ErrorCode. mention is inside a\n" +
  "    // comment — it must NOT count as a good signal\n" +
  "    void commentBypass() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            // ErrorCode. in comment should NOT count\n" +
  "            LOG.warn(\"ignored\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // every signal keyword inside one comment still swallows\n" +
  "    void allSignalsInComment() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            // throw new NopMetadataException( x.errorCode( ErrorCode. Errors. new BizException( Biz.fatal(\n" +
  "            LOG.info(\"swallowed\");\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // a signal keyword inside a string literal does not exempt the body\n" +
  "    // (AST delta vs the text-level mjs gate, adjudicated in the plan)\n" +
  "    void signalInString() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            LOG.warn(\"rethrow with BizException when handled\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // the exception TYPE in the catch header (BizException) sits outside the\n" +
  "    // body block; field: body must not treat it as a signal\n" +
  "    void headerTypeIsNotASignal() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (BizException e) {\n" +
  "            LOG.warn(\"ignored\", e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // empty catch body: the original empty-catch shape, also a silent swallow\n" +
  "    void emptyBody() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_113
let java_text_113 : String = "package demo;\n" +
  "\n" +
  "import java.io.IOException;\n" +
  "\n" +
  "/**\n" +
  " * Compliant catch blocks: each carries at least one good signal inside its\n" +
  " * body (mjs check-silent-swallow fixture semantics: violation / compliant /\n" +
  " * errors-enum / throw / string-url / javadoc-catch). Parse-only fixtures:\n" +
  " * the surrounding identifiers need no declarations.\n" +
  " */\n" +
  "class Clean {\n" +
  "\n" +
  "    // mjs fixture 'compliant': wrap with an ErrorCode-bearing exception\n" +
  "    void compliant() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            throw new NopMetadataException(NopMetadataErrors.ERR_TEST, e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // mjs fixture 'throw': plain rethrow\n" +
  "    void rethrows() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            throw new RuntimeException(e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // mjs fixture 'errors-enum': an Errors-reference inside the body counts\n" +
  "    // as a signal (exact identifier form: Errors.<field>)\n" +
  "    void errorsEnum() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            log(Errors.ERR_INDEX_BUILD_FAILED + \": \" + e.getMessage());\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // the mjs errors-enum fixture's exact shape: NopMetadataErrors.<field>\n" +
  "    // read inside a message-building expression counts as a signal\n" +
  "    void nopMetadataErrorsEnum() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            result.setErrors(List.of(NopMetadataErrors.ERR_INDEX_BUILD_FAILED\n" +
  "                    + \": \" + e.getMessage()));\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // ErrorCode via a static helper call\n" +
  "    void errorCodeCall() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            report(ErrorCode.of(\"DEMO\"), e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // Biz.fatal( signal\n" +
  "    void bizFatal() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            Biz.fatal(e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // mjs fixture 'string-url': a \"//\" inside a string literal must not\n" +
  "    // mask the real throw signal; and a signal-bearing comment is harmless\n" +
  "    void stringUrlThenThrow() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            // ErrorCode. in this comment does not matter: the throw below is real\n" +
  "            LOG.warn(\"see http://example.com for details\");\n" +
  "            throw new RuntimeException(e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // mjs fixture 'javadoc-catch': `catch (SQLException)` appearing only in\n" +
  "    // a javadoc block must not create a phantom catch block; the real catch\n" +
  "    // below carries a signal\n" +
  "    /**\n" +
  "     * AR-06: catch (SQLException) handling distinguishes two failures.\n" +
  "     */\n" +
  "    void javadocCatch() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (IOException e) {\n" +
  "            throw new RuntimeException(e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    // Signal keywords appear only inside a comment; the real signal is the\n" +
  "    // rethrow below. Comments can never carry an AST signal (kind isolation).\n" +
  "    void commentOnlyMentions() {\n" +
  "        try {\n" +
  "            doSomething();\n" +
  "        } catch (Exception e) {\n" +
  "            // BizException NopMetadataException( .errorCode( Errors.\n" +
  "            LOG.info(\"handled elsewhere\");\n" +
  "            throw new RuntimeException(e);\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_114
let java_text_114 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void fail() {\n" +
  "        throw null;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_115
let java_text_115 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void fail(String msg) {\n" +
  "        if (msg == null) {\n" +
  "            throw new IllegalArgumentException(\"msg required\");\n" +
  "        }\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_116
let java_text_116 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    @Inject\n" +
  "    DataSource dataSource;\n" +
  "\n" +
  "    void run(@Inject DataSource paramSource) {\n" +
  "        dataSource.getConnection();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_117
let java_text_117 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    javax.sql.DataSource pool;\n" +
  "\n" +
  "    void run(DataSource plainParameter) {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_118
let java_text_118 : String = "package demo;\n" +
  "\n" +
  "import java.nio.file.Files;\n" +
  "\n" +
  "class Basic {\n" +
  "\n" +
  "    String read(java.nio.file.Path p) {\n" +
  "        return Files.readString(p);\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_119
let java_text_119 : String = "package demo;\n" +
  "\n" +
  "import java.io.File;\n" +
  "\n" +
  "class Boundary {\n" +
  "\n" +
  "    void touch(java.util.List<String> paths) throws java.io.IOException {\n" +
  "        File f = new File(\"x.txt\");\n" +
  "        new FileInputStream(f);\n" +
  "        java.nio.file.Path p = java.nio.file.Paths.get(\"y\");\n" +
  "        Files.exists(p);\n" +
  "        String rel = p.relativize(p).toString();\n" +
  "        for (String path : paths) {\n" +
  "            new File(path).toPath();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_120
let java_text_120 : String = "package demo;\n" +
  "\n" +
  "import io.nop.core.resource.IResource;\n" +
  "\n" +
  "class Clean {\n" +
  "\n" +
  "    String read(IResource file) {\n" +
  "        return file.readText();\n" +
  "    }\n" +
  "\n" +
  "    java.util.List<IResource> list(IResource dir) {\n" +
  "        return dir.depthIterator();\n" +
  "    }\n" +
  "\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_121
let java_text_121 : String = "package demo;\n" +
  "\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Bad {\n" +
  "    List<String> load(DemoDao dao) {\n" +
  "        var q = dao.newQuery();\n" +
  "        List<String> rows = dao.findAllByQuery(q);\n" +
  "        return rows;\n" +
  "    }\n" +
  "\n" +
  "    List<String> wrongVariable(DemoDao dao) {\n" +
  "        var q = dao.newQuery();\n" +
  "        var other = dao.newQuery();\n" +
  "        other.setLimit(100);\n" +
  "        return dao.selectFieldsByQuery(q);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_122
let java_text_122 : String = "package demo;\n" +
  "\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Clean {\n" +
  "    List<String> load(DemoDao dao) {\n" +
  "        var q = dao.newQuery();\n" +
  "        q.setLimit(100);\n" +
  "        List<String> rows = dao.findAllByQuery(q);\n" +
  "        return rows;\n" +
  "    }\n" +
  "\n" +
  "    List<String> cappedByMaxResults(DemoDao dao) {\n" +
  "        var q2 = dao.newQuery();\n" +
  "        q2.setMaxResults(50);\n" +
  "        return dao.selectFieldsByQuery(q2);\n" +
  "    }\n" +
  "\n" +
  "    void bareStatement(DemoDao dao) {\n" +
  "        var q3 = dao.newQuery();\n" +
  "        q3.setLimit(10);\n" +
  "        dao.findAllByQuery(q3);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_123
let java_text_123 : String = "package demo;\n" +
  "\n" +
  "import java.math.BigInteger;\n" +
  "\n" +
  "class Bad {\n" +
  "    BigInteger make() {\n" +
  "        BigInteger a = new BigInteger(\"0\");\n" +
  "        BigInteger b = new BigInteger(\"1\");\n" +
  "        BigInteger c = new BigInteger(\"10\");\n" +
  "        return a.add(b).add(c);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_124
let java_text_124 : String = "package demo;\n" +
  "\n" +
  "import java.math.BigInteger;\n" +
  "\n" +
  "class Clean {\n" +
  "    BigInteger make(String raw) {\n" +
  "        BigInteger real = new BigInteger(\"12345\");\n" +
  "        BigInteger viaFactory = BigInteger.valueOf(1);\n" +
  "        return real.add(viaFactory).add(new BigInteger(raw));\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_125
let java_text_125 : String = "public class Basic {\n" +
  "    public Object clone() {\n" +
  "        return null;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_126
let java_text_126 : String = "public class Clean {\n" +
  "    @Override\n" +
  "    public Clean clone() {\n" +
  "        return null;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_127
let java_text_127 : String = "import java.io.FileInputStream;\n" +
  "\n" +
  "public class Basic {\n" +
  "    void leak(String path) throws Exception {\n" +
  "        FileInputStream in = new FileInputStream(path);\n" +
  "        byte b = in.read();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_128
let java_text_128 : String = "import java.io.FileInputStream;\n" +
  "// NOTE: heap-memory types (ByteArrayOutputStream etc.) hit the wide suffix —\n" +
  "// known v1 FP by design (plan nop-lint/23 M4 adjudication: warning severity,\n" +
  "// ignore list deferred).\n" +
  "\n" +
  "public class Clean {\n" +
  "    private FileInputStream field; // field: M1 gate exempt\n" +
  "\n" +
  "    byte twr(String path) throws Exception {\n" +
  "        try (FileInputStream in = new FileInputStream(path)) {\n" +
  "            return in.read();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    byte explicit(String path) throws Exception {\n" +
  "        FileInputStream in = new FileInputStream(path);\n" +
  "        byte b = in.read();\n" +
  "        in.close();\n" +
  "        return b;\n" +
  "    }\n" +
  "\n" +
  "    FileInputStream ownership(String path) throws Exception {\n" +
  "        FileInputStream in = new FileInputStream(path);\n" +
  "        return register(in);\n" +
  "    }\n" +
  "\n" +
  "    FileInputStream register(FileInputStream in) { return in; }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_129
let java_text_129 : String = "package demo;\n" +
  "\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Bad {\n" +
  "    boolean check(List<String> items) {\n" +
  "        return items.size() >= 0;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_130
let java_text_130 : String = "package demo;\n" +
  "\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Clean {\n" +
  "    boolean hasItems(List<String> items) {\n" +
  "        return items.size() > 0;\n" +
  "    }\n" +
  "\n" +
  "    boolean empty(List<String> items) {\n" +
  "        return items.size() == 0;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_131
let java_text_131 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run(boolean flag) {\n" +
  "        if (flag)\n" +
  "            work();\n" +
  "        if (!flag) work();\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_132
let java_text_132 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run(boolean flag) {\n" +
  "        if (flag) {\n" +
  "            work();\n" +
  "        }\n" +
  "        if (!flag) {\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void work() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_133
let java_text_133 : String = "public class Basic {\n" +
  "    private int v;\n" +
  "\n" +
  "    public boolean equals(Basic other) {\n" +
  "        return other.v == v;\n" +
  "    }\n" +
  "}\n" +
  "\n" +
  "enum Mode {\n" +
  "    A;\n" +
  "\n" +
  "    public boolean equals(Mode other) {\n" +
  "        return false;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_134
let java_text_134 : String = "public class Clean {\n" +
  "    private int v;\n" +
  "\n" +
  "    @Override\n" +
  "    public boolean equals(Object o) {\n" +
  "        return o instanceof Clean && ((Clean) o).v == v;\n" +
  "    }\n" +
  "\n" +
  "    boolean withObjectBaseline(int v2) {\n" +
  "        return v2 == v;\n" +
  "    }\n" +
  "\n" +
  "    boolean primitiveForm(int x) {\n" +
  "        return equals(x);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_135
let java_text_135 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void drain(boolean running) {\n" +
  "        while (running) {\n" +
  "        }\n" +
  "        while (running) {\n" +
  "            step();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    boolean step() {\n" +
  "        return false;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_136
let java_text_136 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void drain(boolean running) {\n" +
  "        while (running) {\n" +
  "            running = step();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    boolean step() {\n" +
  "        return false;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_137
let java_text_137 : String = "public class Basic {\n" +
  "    int scan(List<String> items) {\n" +
  "        for (String item : items) {\n" +
  "            return 0;\n" +
  "        }\n" +
  "        while (items.size() > 0) {\n" +
  "            break;\n" +
  "        }\n" +
  "        do {\n" +
  "            continue;\n" +
  "        } while (items.size() > 0);\n" +
  "        for (int i = 0; i < 3; i++) {\n" +
  "            return i;\n" +
  "        }\n" +
  "        return -1;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_138
let java_text_138 : String = "import java.util.List;\n" +
  "\n" +
  "public class Clean {\n" +
  "    int guarded(List<String> items) {\n" +
  "        int hits = 0;\n" +
  "        for (String item : items) {\n" +
  "            if (item.isEmpty()) {\n" +
  "                continue;\n" +
  "            }\n" +
  "            if (item.equals(\"stop\")) {\n" +
  "                break;\n" +
  "            }\n" +
  "            hits = hits + 1;\n" +
  "        }\n" +
  "        while (items.size() > 0) {\n" +
  "            if (work()) {\n" +
  "                return 1;\n" +
  "            }\n" +
  "        }\n" +
  "        return hits;\n" +
  "    }\n" +
  "\n" +
  "    boolean work() {\n" +
  "        return false;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_139
let java_text_139 : String = "public class Basic {\n" +
  "    private int v;\n" +
  "\n" +
  "    public Basic clone() {\n" +
  "        Basic copy = new Basic();\n" +
  "        copy.v = v;\n" +
  "        return copy;\n" +
  "    }\n" +
  "\n" +
  "    public Object cloneOnlyThrow() {\n" +
  "        throw new CloneNotSupportedException();\n" +
  "    }\n" +
  "\n" +
  "    protected Object clone2() throws CloneNotSupportedException {\n" +
  "        throw new CloneNotSupportedException();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_140
let java_text_140 : String = "public class Clean implements Cloneable {\n" +
  "    private int v;\n" +
  "\n" +
  "    @Override\n" +
  "    public Clean clone() {\n" +
  "        try {\n" +
  "            return (Clean) super.clone();\n" +
  "        } catch (CloneNotSupportedException e) {\n" +
  "            throw new IllegalStateException(e);\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    static Object clone(String overload) {\n" +
  "        return overload;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_141
let java_text_141 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run() {\n" +
  "        if (true) {\n" +
  "            doIt();\n" +
  "        }\n" +
  "        while (false) {\n" +
  "            doIt();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void doIt() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_142
let java_text_142 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void run(boolean flag, java.util.Iterator<String> it) {\n" +
  "        if (flag) {\n" +
  "            doIt();\n" +
  "        }\n" +
  "        while (it.hasNext()) {\n" +
  "            step();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void doIt() {\n" +
  "    }\n" +
  "\n" +
  "    void step() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_143
let java_text_143 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    @Override\n" +
  "    protected void finalize() throws Throwable {\n" +
  "        cleanup();\n" +
  "    }\n" +
  "\n" +
  "    void cleanup() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_144
let java_text_144 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    void finalizeInput(String raw) {\n" +
  "    }\n" +
  "\n" +
  "    @Override\n" +
  "    public String toString() {\n" +
  "        return \"Clean\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_145
let java_text_145 : String = "public class Basic {\n" +
  "    public native void raw();\n" +
  "\n" +
  "    native int withReturn(long id);\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_146
let java_text_146 : String = "public class Clean {\n" +
  "    void normal() {\n" +
  "    }\n" +
  "\n" +
  "    @Native\n" +
  "    int annotated() {\n" +
  "        return 0;\n" +
  "    }\n" +
  "\n" +
  "    static synchronized strictfp void strict() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_147
let java_text_147 : String = "class Basic {\n" +
  "    String find(String key) {\n" +
  "        return null;\n" +
  "    }\n" +
  "\n" +
  "    String find2(String key) {\n" +
  "        if (key.isEmpty()) {\n" +
  "            return null;\n" +
  "        }\n" +
  "        return key;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_148
let java_text_148 : String = "class Clean {\n" +
  "    java.util.Optional<String> find(String key) {\n" +
  "        return java.util.Optional.empty();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_149
let java_text_149 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    boolean check(int a, int b) {\n" +
  "        if (a == a) {\n" +
  "            return true;\n" +
  "        }\n" +
  "        return b != b;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_150
let java_text_150 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    boolean check(int a, int b) {\n" +
  "        if (a == b) {\n" +
  "            return true;\n" +
  "        }\n" +
  "        return a != b + 1;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_151
let java_text_151 : String = "import java.util.*;\n" +
  "import static java.util.Collections.*;\n" +
  "\n" +
  "class Basic {\n" +
  "    java.util.List<String> items;\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_152
let java_text_152 : String = "import java.util.List;\n" +
  "\n" +
  "class Clean {\n" +
  "    List<String> items;\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_153
let java_text_153 : String = "public class Basic {\n" +
  "    String normalize(String s) {\n" +
  "        if (s.matches(\"\\\\d+\")) {\n" +
  "            return s.replaceAll(\"a+\", \"b\").replaceFirst(\"^-\", \"\").split(\",\")[0];\n" +
  "        }\n" +
  "        return s.split(\",\", 2)[0];\n" +
  "    }\n" +
  "\n" +
  "    String[] viaReturnType(String s) {\n" +
  "        return sameFileString().split(\",\");\n" +
  "    }\n" +
  "\n" +
  "    String sameFileString() {\n" +
  "        return s2();\n" +
  "    }\n" +
  "\n" +
  "    String s2() {\n" +
  "        return \"x\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_154
let java_text_154 : String = "import java.util.regex.Pattern;\n" +
  "\n" +
  "public class Clean {\n" +
  "    private static final Pattern DASH = Pattern.compile(\"a+\");\n" +
  "\n" +
  "    String replace(String s) {\n" +
  "        return DASH.matcher(s).replaceAll(\"b\");\n" +
  "    }\n" +
  "\n" +
  "    String[] splitVarPattern(String s) {\n" +
  "        var p = Pattern.compile(\"a+\");\n" +
  "        return p.split(s);\n" +
  "    }\n" +
  "\n" +
  "    String[] splitPatternField(String s) {\n" +
  "        return DASH.split(s);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_155
let java_text_155 : String = "class Basic {\n" +
  "    void m() {\n" +
  "        System.out.println(\"one\");\n" +
  "        System.err.print(\"two\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_156
let java_text_156 : String = "class Clean {\n" +
  "    void m(java.util.logging.Logger log) {\n" +
  "        log.info(\"clean\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_157
let java_text_157 : String = "class Basic {\n" +
  "    @Transactional\n" +
  "    void save() {\n" +
  "    }\n" +
  "\n" +
  "    @Transactional\n" +
  "    void update() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_158
let java_text_158 : String = "class Clean {\n" +
  "    void save() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_159
let java_text_159 : String = "public class Basic {\n" +
  "    private int v;\n" +
  "\n" +
  "    public Basic clone() {\n" +
  "        Basic copy = new Basic();\n" +
  "        copy.v = v;\n" +
  "        return copy;\n" +
  "    }\n" +
  "}\n" +
  "\n" +
  "class GenericBox<T> {\n" +
  "    public GenericBox<T> clone() {\n" +
  "        GenericBox<T> copy = new GenericBox<>();\n" +
  "        return copy;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_160
let java_text_160 : String = "public class Clean {\n" +
  "    private int v;\n" +
  "\n" +
  "    public Clean clone() {\n" +
  "        Clean copy;\n" +
  "        try {\n" +
  "            copy = (Clean) super.clone();\n" +
  "        } catch (CloneNotSupportedException e) {\n" +
  "            throw new IllegalStateException(e);\n" +
  "        }\n" +
  "        return copy;\n" +
  "    }\n" +
  "}\n" +
  "\n" +
  "final class Frozen {\n" +
  "    private int v;\n" +
  "\n" +
  "    public Frozen clone() {\n" +
  "        return new Frozen();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_161
let java_text_161 : String = "package demo;\n" +
  "\n" +
  "import java.util.Random;\n" +
  "\n" +
  "class Bad {\n" +
  "    int draw(Random random, Random rnd, Random other, int bound) {\n" +
  "        int a = random.nextInt() % bound;\n" +
  "        int b = rnd.nextInt() % bound;\n" +
  "        int c = other.nextInt() % bound;\n" +
  "        return a + b + c;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_162
let java_text_162 : String = "package demo;\n" +
  "\n" +
  "import java.util.Random;\n" +
  "\n" +
  "class Clean {\n" +
  "    int draw(Random random, int bound, String key) {\n" +
  "        int unbiased = random.nextInt(bound);\n" +
  "        int hash = key.hashCode() % bound;\n" +
  "        return unbiased + hash;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_163
let java_text_163 : String = "package demo;\n" +
  "\n" +
  "import java.util.Hashtable;\n" +
  "\n" +
  "class Bad {\n" +
  "    Hashtable build() {\n" +
  "        Hashtable table = new Hashtable();\n" +
  "        table.put(\"a\", \"b\");\n" +
  "        return table;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_164
let java_text_164 : String = "package demo;\n" +
  "\n" +
  "import java.util.Map;\n" +
  "import java.util.concurrent.ConcurrentHashMap;\n" +
  "\n" +
  "class Clean {\n" +
  "    Map<String, String> build() {\n" +
  "        Map<String, String> table = new ConcurrentHashMap<>();\n" +
  "        table.put(\"a\", \"b\");\n" +
  "        return table;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_165
let java_text_165 : String = "package demo;\n" +
  "\n" +
  "import java.util.Vector;\n" +
  "\n" +
  "class Bad {\n" +
  "    Vector build() {\n" +
  "        Vector rows = new Vector();\n" +
  "        rows.add(\"a\");\n" +
  "        return rows;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_166
let java_text_166 : String = "package demo;\n" +
  "\n" +
  "import java.util.ArrayList;\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Clean {\n" +
  "    List<String> build() {\n" +
  "        List<String> rows = new ArrayList<>();\n" +
  "        rows.add(\"a\");\n" +
  "        return rows;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_167
let java_text_167 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    int order(Integer a) {\n" +
  "        return a.compareTo(a);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_168
let java_text_168 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    int order(Integer a, Integer b) {\n" +
  "        return a.compareTo(b);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_169
let java_text_169 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    boolean same(String a) {\n" +
  "        return a.equals(a);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_170
let java_text_170 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    boolean same(String a, String b) {\n" +
  "        return a.equals(b);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_171
let java_text_171 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    void run(byte[] bytes) {\n" +
  "        String a = new String();\n" +
  "        String b = new String(\"literal\");\n" +
  "        String c = new String(bytes);\n" +
  "        use(a, b, c);\n" +
  "    }\n" +
  "\n" +
  "    void use(String... parts) {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_172
let java_text_172 : String = "package demo;\n" +
  "\n" +
  "import java.nio.charset.StandardCharsets;\n" +
  "\n" +
  "class Clean {\n" +
  "    String decode(byte[] bytes, char[] chars) {\n" +
  "        String fromBytes = new String(bytes, StandardCharsets.UTF_8);\n" +
  "        return fromBytes + new String(chars);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_173
let java_text_173 : String = "public class Basic {\n" +
  "    boolean check(String a) {\n" +
  "        if (a == \"x\") {\n" +
  "            return true;\n" +
  "        }\n" +
  "        if (\"y\" != a) {\n" +
  "            return false;\n" +
  "        }\n" +
  "        return a == \"z\" ? true : false;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_174
let java_text_174 : String = "public class Clean {\n" +
  "    boolean ok(String a, String b) {\n" +
  "        if (a.equals(b)) {\n" +
  "            return true;\n" +
  "        }\n" +
  "        int x = 1;\n" +
  "        if (x == 2) {\n" +
  "            return false;\n" +
  "        }\n" +
  "        String c = \"a\" + \"b\";\n" +
  "        return c != null && a.hashCode() != b.hashCode();\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_175
let java_text_175 : String = "package demo;\n" +
  "\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Bad {\n" +
  "    void reload(List<String> items) {\n" +
  "        if (items.size() == 0) {\n" +
  "            load();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void load() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_176
let java_text_176 : String = "package demo;\n" +
  "\n" +
  "import java.util.List;\n" +
  "\n" +
  "class Clean {\n" +
  "    void reload(List<String> items) {\n" +
  "        if (items.isEmpty()) {\n" +
  "            load();\n" +
  "        }\n" +
  "        if (items.size() > 0) {\n" +
  "            use();\n" +
  "        }\n" +
  "    }\n" +
  "\n" +
  "    void load() {\n" +
  "    }\n" +
  "\n" +
  "    void use() {\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_177
let java_text_177 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    Class<?> load(String name) throws ClassNotFoundException {\n" +
  "        return Class.forName(name);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_178
let java_text_178 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    Class<?> known() {\n" +
  "        return String.class;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_179
let java_text_179 : String = "package demo;\n" +
  "\n" +
  "import javax.crypto.Cipher;\n" +
  "import javax.crypto.KeyGenerator;\n" +
  "import javax.crypto.NoSuchPaddingException;\n" +
  "import java.security.NoSuchAlgorithmException;\n" +
  "\n" +
  "class Bad {\n" +
  "    Cipher des() throws NoSuchAlgorithmException, NoSuchPaddingException {\n" +
  "        return Cipher.getInstance(\"DES\");\n" +
  "    }\n" +
  "\n" +
  "    KeyGenerator desede() throws NoSuchAlgorithmException {\n" +
  "        return KeyGenerator.getInstance(\"DESede\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_180
let java_text_180 : String = "package demo;\n" +
  "\n" +
  "import javax.crypto.Cipher;\n" +
  "import javax.crypto.NoSuchPaddingException;\n" +
  "import java.security.NoSuchAlgorithmException;\n" +
  "\n" +
  "class Clean {\n" +
  "    Cipher aes() throws NoSuchAlgorithmException, NoSuchPaddingException {\n" +
  "        return Cipher.getInstance(\"AES/CBC/PKCS5Padding\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_181
let java_text_181 : String = "import javax.crypto.spec.IvParameterSpec;\n" +
  "\n" +
  "class Basic {\n" +
  "    void m() {\n" +
  "        javax.crypto.spec.SecretKeySpec spec = new javax.crypto.spec.SecretKeySpec(\"myKey123\", \"AES\");\n" +
  "        new IvParameterSpec(\"0123456789abcdef\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_182
let java_text_182 : String = "class Clean {\n" +
  "    void m(byte[] keyBytes) {\n" +
  "        javax.crypto.spec.SecretKeySpec spec = new javax.crypto.spec.SecretKeySpec(keyBytes, \"AES\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_183
let java_text_183 : String = "import javax.crypto.spec.IvParameterSpec;\n" +
  "\n" +
  "public class Basic {\n" +
  "    IvParameterSpec bytesIv() {\n" +
  "        return new IvParameterSpec(new byte[]{0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15});\n" +
  "    }\n" +
  "\n" +
  "    IvParameterSpec stringIv() {\n" +
  "        return new IvParameterSpec(\"0123456789abcdef\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_184
let java_text_184 : String = "import javax.crypto.spec.IvParameterSpec;\n" +
  "import java.security.SecureRandom;\n" +
  "\n" +
  "public class Clean {\n" +
  "    IvParameterSpec randomIv() {\n" +
  "        byte[] iv = new byte[16];\n" +
  "        new SecureRandom().nextBytes(iv);\n" +
  "        return new IvParameterSpec(iv);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_185
let java_text_185 : String = "package demo;\n" +
  "\n" +
  "import java.security.MessageDigest;\n" +
  "import java.security.NoSuchAlgorithmException;\n" +
  "\n" +
  "class Bad {\n" +
  "    MessageDigest md5() throws NoSuchAlgorithmException {\n" +
  "        return MessageDigest.getInstance(\"MD5\");\n" +
  "    }\n" +
  "\n" +
  "    MessageDigest md5Lower() throws NoSuchAlgorithmException {\n" +
  "        return MessageDigest.getInstance(\"md5\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_186
let java_text_186 : String = "package demo;\n" +
  "\n" +
  "import java.security.MessageDigest;\n" +
  "import java.security.NoSuchAlgorithmException;\n" +
  "\n" +
  "class Clean {\n" +
  "    MessageDigest strong() throws NoSuchAlgorithmException {\n" +
  "        return MessageDigest.getInstance(\"SHA-256\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_187
let java_text_187 : String = "package demo;\n" +
  "\n" +
  "class Bad {\n" +
  "    Process run(String command) throws java.io.IOException {\n" +
  "        return Runtime.getRuntime().exec(command);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_188
let java_text_188 : String = "package demo;\n" +
  "\n" +
  "class Clean {\n" +
  "    ProcessBuilder build(String... command) {\n" +
  "        return new ProcessBuilder(command);\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_189
let java_text_189 : String = "class Basic {\n" +
  "    void m(org.slf4j.Logger log, RuntimeException ex) {\n" +
  "        log.info(\"jdbc:mysql://user:pass@host/db\");\n" +
  "        throw ex.param(\"sql\", \"select * from users\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_190
let java_text_190 : String = "class Clean {\n" +
  "    void cleanup(org.slf4j.Logger log, String entityType, String id) {\n" +
  "        log.warn(\"delete index cleanup failed for entityType={} id={}\", entityType, id);\n" +
  "        log.info(\"plain message without keywords\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_191
let java_text_191 : String = "class AnnotationSuppressed {\n" +
  "    @SuppressWarnings(\"nop-lint:demo/no-suppress-demo\")\n" +
  "    void m1() {\n" +
  "        System.out.println(\"one\");\n" +
  "    }\n" +
  "\n" +
  "    void m2() {\n" +
  "        System.out.println(\"two\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_192
let java_text_192 : String = "class CommentSuppressed {\n" +
  "    void m() {\n" +
  "        // nop-lint-disable-next-line demo/no-suppress-demo\n" +
  "        System.out.println(\"one\");\n" +
  "        System.out.println(\"two\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_193
let java_text_193 : String = "// nop-lint-disable demo/no-suppress-demo\n" +
  "class UnpairedDisable {\n" +
  "    void m() {\n" +
  "        System.out.println(\"suppressed\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_194
let java_text_194 : String = "class UnusedDirective {\n" +
  "    void m() {\n" +
  "        // nop-lint-disable-line demo/no-suppress-demo\n" +
  "        System.out.println(\"hit\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_195
let java_text_195 : String = "class Clean {\n" +
  "    int add(int a, int b) {\n" +
  "        return a + b;\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_196
let java_text_196 : String = "class Legacy {\n" +
  "    void run() {\n" +
  "        System.out.println(\"legacy\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_197
let java_text_197 : String = "class Legacy {\n" +
  "    void run() {\n" +
  "        System.out.println(\"legacy\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_198
let java_text_198 : String = "class Demo {\n" +
  "    void run(String raw) {\n" +
  "        log.info(\"hello\");\n" +
  "        Integer boxed = Integer.valueOf(raw);\n" +
  "        String copy = \"literal\";\n" +
  "    }\n" +
  "}\n" +
  ""

///|
///文本常量 java_text_199
let java_text_199 : String = "class Demo {\n" +
  "    void run(String raw) {\n" +
  "        System.out.println(\"hello\");\n" +
  "        Integer boxed = new Integer(raw);\n" +
  "        String copy = new String(\"literal\");\n" +
  "    }\n" +
  "}\n" +
  ""

///|
/// `asset-java` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn java_corpus_items() -> Array[JavaCorpusItem] {
  [
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/java/IStdDomainHandler.java",
      rel_path: "test/java/IStdDomainHandler.java",
      sha256: "34938372bb49335baf4f451cf49b21ef11ef5578027f0c16d6f8c26b15781d09",
      text: java_text_0,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/java/VueNodeStdDomainHandler.java",
      rel_path: "test/java/VueNodeStdDomainHandler.java",
      sha256: "6df306059ef21952f7d4e3a3c8a997d156bc26bb279fa4b32f63dc9130f0a33c",
      text: java_text_1,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/java/XDefBodyType.java",
      rel_path: "test/java/XDefBodyType.java",
      sha256: "b676617c27cdbe02d011d5fee1e6fc8fd2b37adb56729bcf8644aeaafc657d79",
      text: java_text_2,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/java/XDefConstants.java",
      rel_path: "test/java/XDefConstants.java",
      sha256: "8a7a212696889e8d56b8e476ad9978abe068bafa5003d97e9934f19af3aafd4b",
      text: java_text_3,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/java/XDefOverride.java",
      rel_path: "test/java/XDefOverride.java",
      sha256: "d80e35246d015a34b9b76c1a2afdaff841e32b9f98ddce794f4dbab34a1e4e0f",
      text: java_text_4,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/java/XJsonDomainHandler.java",
      rel_path: "test/java/XJsonDomainHandler.java",
      sha256: "487ea67bd4491e5b7c3e0f095b4c6f19017e9a3685fbf5d88966ee6de24938f7",
      text: java_text_5,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/count-mismatch/invalid/one.java",
      rel_path: "test/lint/broken-suites/demo/count-mismatch/invalid/one.java",
      sha256: "373bc6ab22b551dc0b690a23bfc630a7f90be204d2dd9bbb547b1c337b444374",
      text: java_text_6,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/line-mismatch/invalid/shifted.java",
      rel_path: "test/lint/broken-suites/demo/line-mismatch/invalid/shifted.java",
      sha256: "c412484e1ec7bb9fcc454a50341f55e624912fe7e6b02ef444624d42db904900",
      text: java_text_7,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/message-mismatch/invalid/hit.java",
      rel_path: "test/lint/broken-suites/demo/message-mismatch/invalid/hit.java",
      sha256: "373bc6ab22b551dc0b690a23bfc630a7f90be204d2dd9bbb547b1c337b444374",
      text: java_text_8,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/missing-expect/invalid/hit.java",
      rel_path: "test/lint/broken-suites/demo/missing-expect/invalid/hit.java",
      sha256: "373bc6ab22b551dc0b690a23bfc630a7f90be204d2dd9bbb547b1c337b444374",
      text: java_text_9,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/missing-rule-file/invalid/hit.java",
      rel_path: "test/lint/broken-suites/demo/missing-rule-file/invalid/hit.java",
      sha256: "373bc6ab22b551dc0b690a23bfc630a7f90be204d2dd9bbb547b1c337b444374",
      text: java_text_10,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/missing-rule-file/valid/clean.java",
      rel_path: "test/lint/broken-suites/demo/missing-rule-file/valid/clean.java",
      sha256: "492476a24e023cf8abe717fa7c1a61da70cb1b99e5c4438de2c71f7e5b73f2c3",
      text: java_text_11,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.java",
      rel_path: "test/lint/broken-suites/demo/ruleid-mismatch/invalid/hit.java",
      sha256: "373bc6ab22b551dc0b690a23bfc630a7f90be204d2dd9bbb547b1c337b444374",
      text: java_text_12,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/stray-file/valid/clean.java",
      rel_path: "test/lint/broken-suites/demo/stray-file/valid/clean.java",
      sha256: "fb8101deeea3a83642dc9007f6a2542c2ecaab75f5a3cd27c23afb033891d97b",
      text: java_text_13,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/broken-suites/demo/valid-not-clean/valid/dirty.java",
      rel_path: "test/lint/broken-suites/demo/valid-not-clean/valid/dirty.java",
      sha256: "dbd862f4cd5287cde3e6db573110ca3bbe1700930b9a8abe9b72280a1336fe82",
      text: java_text_14,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.java",
      rel_path: "test/lint/cli-test-suites-green/green/demo-suite/invalid/basic.java",
      sha256: "769e208ead65d4479ce36c98e9b1219469429b5520c82a7f9b2ccd07f4722715",
      text: java_text_15,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-test-suites-green/green/demo-suite/valid/clean.java",
      rel_path: "test/lint/cli-test-suites-green/green/demo-suite/valid/clean.java",
      sha256: "a0001494a22e1c8ef52a62f6f7814e6cb81134aae5adeef94fa9c36b8820a4d3",
      text: java_text_16,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/cli-test-suites-mixed/mixed/red-suite/invalid/basic.java",
      rel_path: "test/lint/cli-test-suites-mixed/mixed/red-suite/invalid/basic.java",
      sha256: "769e208ead65d4479ce36c98e9b1219469429b5520c82a7f9b2ccd07f4722715",
      text: java_text_17,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/invalid/direct-close.java",
      rel_path: "test/lint/suites/composite/demo-composite-close/invalid/direct-close.java",
      sha256: "24021b5b90c95db72a4c872179af43f09f8b716a4402c00dc075c97989e5a96d",
      text: java_text_18,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/invalid/two-closes.java",
      rel_path: "test/lint/suites/composite/demo-composite-close/invalid/two-closes.java",
      sha256: "e36227d7992568a22f91fffd0f7c597a11c26e8daf5702ec39233eb7944b2144",
      text: java_text_19,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/valid/inside-helper.java",
      rel_path: "test/lint/suites/composite/demo-composite-close/valid/inside-helper.java",
      sha256: "22f9cf15dad4319e7f8ebbdc0000e4863cbbd1d03f9cb3f7e76dc84dda28ef25",
      text: java_text_20,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/composite/demo-composite-close/valid/safe-api-only.java",
      rel_path: "test/lint/suites/composite/demo-composite-close/valid/safe-api-only.java",
      sha256: "4b2d9b92876d7c2d1cfa5688de962dcc700a490ba15ed487410dfded2e1cfc1f",
      text: java_text_21,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/different-text-demo/invalid/basic.java",
      rel_path: "test/lint/suites/constraints/different-text-demo/invalid/basic.java",
      sha256: "a06765ed3767c46c4e9588596e66697aeab3176d972692a06bf8af9eb95090a5",
      text: java_text_22,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/different-text-demo/valid/clean.java",
      rel_path: "test/lint/suites/constraints/different-text-demo/valid/clean.java",
      sha256: "65312a33857b547b8bffbc08c6aa1ae0d0fad33c1d8532d7dbcb073e047d48ee",
      text: java_text_23,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/in-list-demo/invalid/basic.java",
      rel_path: "test/lint/suites/constraints/in-list-demo/invalid/basic.java",
      sha256: "582aa2672f34539faaf6864e6a16a45fa2060d85d4809e2dac08741b068ea599",
      text: java_text_24,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/in-list-demo/valid/clean.java",
      rel_path: "test/lint/suites/constraints/in-list-demo/valid/clean.java",
      sha256: "ee6d3d5573c65e2b281dd4a765163a473ac5e7cf53545f1c412c145b4a018893",
      text: java_text_25,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/not-exists-demo/invalid/basic.java",
      rel_path: "test/lint/suites/constraints/not-exists-demo/invalid/basic.java",
      sha256: "94f7d8da349586bfbd95236205f91e0cffde0067a64613733ea1cd1f8ad804c6",
      text: java_text_26,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/not-exists-demo/valid/clean.java",
      rel_path: "test/lint/suites/constraints/not-exists-demo/valid/clean.java",
      sha256: "467dbe047518217b2e35989d2b888f2a945fb0d5d53b9049f3d3ca35bf6506ff",
      text: java_text_27,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/regex-capture-demo/invalid/basic.java",
      rel_path: "test/lint/suites/constraints/regex-capture-demo/invalid/basic.java",
      sha256: "46e80b6f58d2389df41f2e8970e491a8d7c7ec1f975de8d8d360a83efe5e0e27",
      text: java_text_28,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/regex-capture-demo/valid/clean.java",
      rel_path: "test/lint/suites/constraints/regex-capture-demo/valid/clean.java",
      sha256: "e38963aea62863d56d7391ecae444db5c9de7fc62ee66d4b8c51767c68751827",
      text: java_text_29,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/same-text-demo/invalid/basic.java",
      rel_path: "test/lint/suites/constraints/same-text-demo/invalid/basic.java",
      sha256: "3f381b5defb8c1ae1cd90157cf1a7d3a1dabaa587d84973a87f4ac2f32d164a3",
      text: java_text_30,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/same-text-demo/valid/clean.java",
      rel_path: "test/lint/suites/constraints/same-text-demo/valid/clean.java",
      sha256: "4a76e119d0263fd02ff470d18e7c150fe75b950515a2702a6c86904f1e328470",
      text: java_text_31,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/typeof-pending-l2/valid/clean.java",
      rel_path: "test/lint/suites/constraints/typeof-pending-l2/valid/clean.java",
      sha256: "36c651ac3c2f53827f802dd577989f861fcefe6c8fb6fe2dc60038a7f0a4e78f",
      text: java_text_32,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/within-depth-demo/invalid/basic.java",
      rel_path: "test/lint/suites/constraints/within-depth-demo/invalid/basic.java",
      sha256: "e4a0e293d41a09228388b15297d859e3682973b99f28517c9b1296b7f766af12",
      text: java_text_33,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/constraints/within-depth-demo/valid/clean.java",
      rel_path: "test/lint/suites/constraints/within-depth-demo/valid/clean.java",
      sha256: "3cc47649a8174af0377c4c145c4ad6e4c9d38b1f8565be8e09118ecf0556f23b",
      text: java_text_34,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-console/invalid/basic.java",
      rel_path: "test/lint/suites/demo/no-console/invalid/basic.java",
      sha256: "f59ca45e26e8d1b9585d62dd93678442394346b672d568057d23e0aeab1d21f5",
      text: java_text_35,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-console/valid/clean.java",
      rel_path: "test/lint/suites/demo/no-console/valid/clean.java",
      sha256: "3f39497c3a348d0d56c568b666c4a74b238b361bfd6380d2eac0c181636120b7",
      text: java_text_36,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.java",
      rel_path: "test/lint/suites/demo/no-dynamic-dispatch/invalid/multiline.java",
      sha256: "c8fdfe188510cc44d117d0777df85065e1ff970a9613963c146fc1a6a39deca3",
      text: java_text_37,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/test/resources/_vfs/test/lint/suites/demo/no-dynamic-dispatch/valid/clean.java",
      rel_path: "test/lint/suites/demo/no-dynamic-dispatch/valid/clean.java",
      sha256: "eb763f124a2df66d7e2b3db7c98fcffd2fd3d1d172f67b400fa55ed5881cfce1",
      text: java_text_38,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-l3/invalid/constant.java",
      rel_path: "test/lint/deep-suites/dataflow-l3/invalid/constant.java",
      sha256: "45f44426cbfe07d9bf4df0d3aec93c3eaacc8770e9306a991792cbab0b813413",
      text: java_text_39,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-l3/valid/computed.java",
      rel_path: "test/lint/deep-suites/dataflow-l3/valid/computed.java",
      sha256: "c089915087e4901c2b8e240a9d9da91cd723315dea0eef27e48dcc3720243748",
      text: java_text_40,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.java",
      rel_path: "test/lint/deep-suites/dataflow-self-assigned-local/invalid/basic.java",
      sha256: "7b0bc9cc5f41bf68a16fc2ef0c4cd7d4758650843ad27978d4930904412defca",
      text: java_text_41,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-self-assigned-local/valid/clean.java",
      rel_path: "test/lint/deep-suites/dataflow-self-assigned-local/valid/clean.java",
      sha256: "0e2082ff5bc2f6d97e559ee8c09ff598a03abf900c98efb57c63654adc973670",
      text: java_text_42,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.java",
      rel_path: "test/lint/deep-suites/dataflow-unused-local-variable/invalid/basic.java",
      sha256: "495f5d5207bb2613075d9009e5b71bb626e99018d8e175bacc38af07cd69fc82",
      text: java_text_43,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/dataflow-unused-local-variable/valid/clean.java",
      rel_path: "test/lint/deep-suites/dataflow-unused-local-variable/valid/clean.java",
      sha256: "4e62fe07566f705867da98a0996ea8f576d8adb740faa953df511550744fd954",
      text: java_text_44,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-complexity/invalid/complex.java",
      rel_path: "test/lint/deep-suites/metrics-complexity/invalid/complex.java",
      sha256: "bfd79e9284e4860e1c1f49b729a3f4d4833a149b21c80e5ac9a0e257a2ed9874",
      text: java_text_45,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-complexity/valid/simple.java",
      rel_path: "test/lint/deep-suites/metrics-complexity/valid/simple.java",
      sha256: "e528ad70900176fa7207e4078d3b5d98047e477f74ca05eb2afb45d93f3be6d8",
      text: java_text_46,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.java",
      rel_path: "test/lint/deep-suites/metrics-method-cognitive-complexity/invalid/basic.java",
      sha256: "468c476441e533b560c66119c2902adcbfa82c5a090d5e1f93b3cfc0c52c181e",
      text: java_text_47,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cognitive-complexity/valid/clean.java",
      rel_path: "test/lint/deep-suites/metrics-method-cognitive-complexity/valid/clean.java",
      sha256: "0513dad0592a960c10ea0b1c0eb783cafd4d6b23313e7bc34b258a62c2bb5e7f",
      text: java_text_48,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.java",
      rel_path: "test/lint/deep-suites/metrics-method-cyclomatic-complexity/invalid/basic.java",
      sha256: "d3a6a72fffa12908670594f5408baf8fe5d7e7d05fe4b22e41c7eea13f29b9c0",
      text: java_text_49,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-cyclomatic-complexity/valid/clean.java",
      rel_path: "test/lint/deep-suites/metrics-method-cyclomatic-complexity/valid/clean.java",
      sha256: "713d13c94a2a0ba09282730ebf0941678ed604df0ab94824767e2c54ff24815c",
      text: java_text_50,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.java",
      rel_path: "test/lint/deep-suites/metrics-method-npath-complexity/invalid/basic.java",
      sha256: "a022c44b090dc9c22b3ec4b50a8ccaa0fa8266258cfe399acc84ba7f95eca48d",
      text: java_text_51,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/metrics-method-npath-complexity/valid/clean.java",
      rel_path: "test/lint/deep-suites/metrics-method-npath-complexity/valid/clean.java",
      sha256: "b35486732c72e932dd669992b49fc34f2469a59554155da71eb94589412bfab5",
      text: java_text_52,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/scope-shadow/invalid/shadow.java",
      rel_path: "test/lint/deep-suites/scope-shadow/invalid/shadow.java",
      sha256: "d037612f1e71f3a264d0fb810403c7929f2a70f56538eb6dbeb73929158d7609",
      text: java_text_53,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/scope-shadow/valid/clean.java",
      rel_path: "test/lint/deep-suites/scope-shadow/valid/clean.java",
      sha256: "f3d16be7acfaa8cf565b807818a82d7afa635669af8f91cef288ab62c6c690c7",
      text: java_text_54,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-l4/invalid/locked.java",
      rel_path: "test/lint/deep-suites/semantic-l4/invalid/locked.java",
      sha256: "aafdc5ccfd3cc55131b45e9bc0cf568926ff975fbfb3603245b534b931ca4577",
      text: java_text_55,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-l4/valid/plain.java",
      rel_path: "test/lint/deep-suites/semantic-l4/valid/plain.java",
      sha256: "04f3861bc26f6f6c67ace20e5cb3e3c7e0af19940bf5e5d219022d9e35c91c69",
      text: java_text_56,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.java",
      rel_path: "test/lint/deep-suites/semantic-no-nonslf4j-logger-call/invalid/basic.java",
      sha256: "5d4cab3ceea39272c5627b74a633014505cae1be2c7fda7b6e2834ee72318a3e",
      text: java_text_57,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-nonslf4j-logger-call/valid/clean.java",
      rel_path: "test/lint/deep-suites/semantic-no-nonslf4j-logger-call/valid/clean.java",
      sha256: "f97936ca028d15367c0ee301de95f0a1eab088c0cb039fe2cf91ad76c8ecfd29",
      text: java_text_58,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.java",
      rel_path: "test/lint/deep-suites/semantic-no-proxy-hostile-method/invalid/basic.java",
      sha256: "6fa7b5b1983978065434c521dd666a27265104d57b36b57aebc58e2daed4950f",
      text: java_text_59,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/deep-suites/semantic-no-proxy-hostile-method/valid/clean.java",
      rel_path: "test/lint/deep-suites/semantic-no-proxy-hostile-method/valid/clean.java",
      sha256: "ade9481cc4300ad5e86b7d4fb65e493c5a68ec15846a01189985023fcc37d648",
      text: java_text_60,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/catch-npe/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/catch-npe/invalid/basic.java",
      sha256: "fcf765423281ef7a198bd8397ffa1efc01e48255a4377cec3900977b1bc075e4",
      text: java_text_61,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/catch-npe/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/catch-npe/valid/clean.java",
      sha256: "1a98d08bb3a5db77b40e4c3aebe62c40332bab412c54429d529bbb64c5b9561b",
      text: java_text_62,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/double-brace-init/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/double-brace-init/invalid/basic.java",
      sha256: "eb08dd305aa20ca7df561845789bad37e4936544c9b8148e0d434e0b359f172d",
      text: java_text_63,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/double-brace-init/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/double-brace-init/valid/clean.java",
      sha256: "b7fa5359267147701bd9368c75da5f0996a84e9005f0a3bad1312c9d978038e9",
      text: java_text_64,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/empty-if-block/invalid/basic.java",
      sha256: "b4dac648ae20f0c44122d970de86aecc51fdbd862bfd6a58e8fd53c528c7fcd5",
      text: java_text_65,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/invalid/boundary.java",
      rel_path: "test/lint/suites/antipattern/empty-if-block/invalid/boundary.java",
      sha256: "1e095237f172db2f67ca7fec10db8f8f4b16912b4a77099ce90db1702a41e4b7",
      text: java_text_66,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-if-block/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/empty-if-block/valid/clean.java",
      sha256: "eeb3189b92f67ea10a8add41b3cb17fb66009a459815d2d77fb3b5ce87b204ac",
      text: java_text_67,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-sync-block/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/empty-sync-block/invalid/basic.java",
      sha256: "23016e0a5bfe17d2d5a0e1d14f562882d6f597cb21b7c51b132bd43f3b1ea958",
      text: java_text_68,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/empty-sync-block/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/empty-sync-block/valid/clean.java",
      sha256: "f0857da9dde73f80467c3cfc78a7bbaf2f58133f879d0c4b0c45bbf72fa8aa07",
      text: java_text_69,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/new-primitive-boxing/invalid/basic.java",
      sha256: "87f436c788aeac5ab698a62f79bc580f6901ef42bdd6a854f9fa5916bed6db40",
      text: java_text_70,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/new-primitive-boxing/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/new-primitive-boxing/valid/clean.java",
      sha256: "5fd42f10c974ccaf888bdf6ac3c809aa87e4e6047a1e132656e32c3a50316a23",
      text: java_text_71,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/print-stack-trace/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/print-stack-trace/invalid/basic.java",
      sha256: "4368e1cb5751b45c0047e5b255bd7cb9ac1e44f2af0c3e16fc15146c4137313a",
      text: java_text_72,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/print-stack-trace/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/print-stack-trace/valid/clean.java",
      sha256: "c79e8cfb4f55418219682db92dbda69b416fc6450721433705a622fa5579256d",
      text: java_text_73,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/system-exit/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/system-exit/invalid/basic.java",
      sha256: "9d5012e2148e06ccd5043cc7949c385fe4081631cf6073b6654ee1a67ade6162",
      text: java_text_74,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/system-exit/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/system-exit/valid/clean.java",
      sha256: "d33f1b432e11d8f09cdc69d6739a173ea7be27c87c59aa57832b0065163dc156",
      text: java_text_75,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/throw-in-finally/invalid/basic.java",
      rel_path: "test/lint/suites/antipattern/throw-in-finally/invalid/basic.java",
      sha256: "9a5cf15100dfe3e6e6dd9be05417c9cad825ea21ea88288635e0abc276ada7fd",
      text: java_text_76,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/antipattern/throw-in-finally/valid/clean.java",
      rel_path: "test/lint/suites/antipattern/throw-in-finally/valid/clean.java",
      sha256: "18bc170c463dbb6ce96b9b4d37a5b7f9fd64f45764b9384b68309de71a0559f3",
      text: java_text_77,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/basic.java",
      rel_path: "test/lint/suites/api/bizmodel-dao-access/invalid/basic.java",
      sha256: "a183073b4bbbb5afa810c2f1fb737242b17be54679539023d1c34cfe102759d9",
      text: java_text_78,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/invalid/boundary.java",
      rel_path: "test/lint/suites/api/bizmodel-dao-access/invalid/boundary.java",
      sha256: "f315a58b6652bdca995a6a4c554d41a1a42bcfc6b3929d38ffd0f4efb3cbc4e0",
      text: java_text_79,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-dao-access/valid/clean.java",
      rel_path: "test/lint/suites/api/bizmodel-dao-access/valid/clean.java",
      sha256: "8154722440956cfb889759c3ae48ca026d15da04e807b495e145c721feb0c8d6",
      text: java_text_80,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/basic.java",
      rel_path: "test/lint/suites/api/bizmodel-safe-api/invalid/basic.java",
      sha256: "7158a8d3c1ee25c506c968c73f3a140d47b0cbc988750991394afe35eb4f6be8",
      text: java_text_81,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/invalid/boundary.java",
      rel_path: "test/lint/suites/api/bizmodel-safe-api/invalid/boundary.java",
      sha256: "6b9c3c89b8447e229e5120edf444e0298065ec3274ebb1dbdddc7e43038e0a12",
      text: java_text_82,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/bizmodel-safe-api/valid/clean.java",
      rel_path: "test/lint/suites/api/bizmodel-safe-api/valid/clean.java",
      sha256: "b241d94e4152ed1d8fef53e69a3be7d5e4d24a6bb4c86da998743628945ed27e",
      text: java_text_83,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/basic.java",
      rel_path: "test/lint/suites/api/ibiz-missing-annotation/invalid/basic.java",
      sha256: "41791cd2353409a4712bd566531cadc795ae51159afe5e5969ceacc9c86ca7e4",
      text: java_text_84,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.java",
      rel_path: "test/lint/suites/api/ibiz-missing-annotation/invalid/boundary.java",
      sha256: "b08f470f6e82629de61bc3c2e1cefcb64c314ee6c9c9cf10b968a15933864ab4",
      text: java_text_85,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-annotation/valid/clean.java",
      rel_path: "test/lint/suites/api/ibiz-missing-annotation/valid/clean.java",
      sha256: "4908a49b6044f613cc8ad624821f325a1fb7595c9a2584e8918487af010df282",
      text: java_text_86,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/basic.java",
      rel_path: "test/lint/suites/api/ibiz-missing-context/invalid/basic.java",
      sha256: "8058fcdade74a00c38aac619ab3eeeaee9027e57d38941c2ece887c0091be4ce",
      text: java_text_87,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/invalid/boundary.java",
      rel_path: "test/lint/suites/api/ibiz-missing-context/invalid/boundary.java",
      sha256: "f1b99ba1c51ce6712de2285d669ee3993b2e25472102ef1beb402f468ebcc210",
      text: java_text_88,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/api/ibiz-missing-context/valid/clean.java",
      rel_path: "test/lint/suites/api/ibiz-missing-context/valid/clean.java",
      sha256: "5de35f71377f33d7bff860600d35a2d3e762fa12267e8aab54df5b042682015f",
      text: java_text_89,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/autofix/no-print-demo/invalid/basic.java",
      rel_path: "test/lint/suites/autofix/no-print-demo/invalid/basic.java",
      sha256: "7d786a32ae19eda60d053bc65272d43f24d0925a280b2d3825920eac8770e92c",
      text: java_text_90,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/autofix/no-print-demo/valid/clean.java",
      rel_path: "test/lint/suites/autofix/no-print-demo/valid/clean.java",
      sha256: "3de261b1d57fd8591698b3fad2656bf7f941b2e56dffe742c1f96fae1338c9d0",
      text: java_text_91,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/empty-finally-block/invalid/basic.java",
      rel_path: "test/lint/suites/exception/empty-finally-block/invalid/basic.java",
      sha256: "cab7486baf7ffa41b5284344509f8cecfb11648dc79fd71030afba2e2c5b3302",
      text: java_text_92,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/empty-finally-block/valid/clean.java",
      rel_path: "test/lint/suites/exception/empty-finally-block/valid/clean.java",
      sha256: "aa83ab7eff8f68ba6ca8906af1170bcd1fa4a3bd0206376665ca7ca82803debb",
      text: java_text_93,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/equals-null/invalid/basic.java",
      rel_path: "test/lint/suites/exception/equals-null/invalid/basic.java",
      sha256: "73a3ac2cd6cead78091b20e6a199d65b1bab3c10dac47e7623be8683d67fdd97",
      text: java_text_94,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/equals-null/valid/clean.java",
      rel_path: "test/lint/suites/exception/equals-null/valid/clean.java",
      sha256: "7fb0f9217d76f885d429bda57bb951dc9eec5eaaf91469199362e9a18ef02c8b",
      text: java_text_95,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-catch-throwable/invalid/basic.java",
      rel_path: "test/lint/suites/exception/no-catch-throwable/invalid/basic.java",
      sha256: "f33374dcb8d876c96ac798c200ab833a1b69c1acda2ef67c2fe83fd2f1f8d8ea",
      text: java_text_96,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-catch-throwable/valid/clean.java",
      rel_path: "test/lint/suites/exception/no-catch-throwable/valid/clean.java",
      sha256: "d0caa79563d5595384d2260133c5407dc5dc49391c6799599e4b30db8c7a56b1",
      text: java_text_97,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/invalid/basic.java",
      rel_path: "test/lint/suites/exception/no-empty-catch/invalid/basic.java",
      sha256: "91a9956be6271f9e031c0ae4dbb07563707475bb6facc59302f96ff096102123",
      text: java_text_98,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/invalid/boundary.java",
      rel_path: "test/lint/suites/exception/no-empty-catch/invalid/boundary.java",
      sha256: "ec07dd4089f12f44799e97e1f7197cc8e6cec78e1a84854191f5d10d0d4f9383",
      text: java_text_99,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-empty-catch/valid/clean.java",
      rel_path: "test/lint/suites/exception/no-empty-catch/valid/clean.java",
      sha256: "0599f84fa2db2feca12b7090260fb6373d3272367cae7690096fa04cf87ec8d1",
      text: java_text_100,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/basic.java",
      rel_path: "test/lint/suites/exception/no-log-getmessage/invalid/basic.java",
      sha256: "75e52e89a79acccec921851ede087932c2bf72a347495e76fe5bc5679389fbca",
      text: java_text_101,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/invalid/boundary.java",
      rel_path: "test/lint/suites/exception/no-log-getmessage/invalid/boundary.java",
      sha256: "6769f91ba83b2ce1aeca1cf62148dcd586ea72bccc631467ce8b5e58ba148e97",
      text: java_text_102,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-log-getmessage/valid/clean.java",
      rel_path: "test/lint/suites/exception/no-log-getmessage/valid/clean.java",
      sha256: "bf840e61af1b471aa3957689c31553ec44faf86a0743e9f63dffc639dd0fee8c",
      text: java_text_103,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/invalid/basic.java",
      rel_path: "test/lint/suites/exception/no-raw-exception/invalid/basic.java",
      sha256: "b25a1c8d1da8fd599f8164a0b02f5dcfaec28f9ceb5467954163890f053e3995",
      text: java_text_104,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/invalid/boundary.java",
      rel_path: "test/lint/suites/exception/no-raw-exception/invalid/boundary.java",
      sha256: "7e3cb4ab039d695a4d2ecc6f845c49166b82304f1c0617586b6ac6805a48052a",
      text: java_text_105,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-exception/valid/clean.java",
      rel_path: "test/lint/suites/exception/no-raw-exception/valid/clean.java",
      sha256: "21305882815b0c7646b890333be400da1a32c9026202ac324a002436749e6afc",
      text: java_text_106,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-throws/invalid/basic.java",
      rel_path: "test/lint/suites/exception/no-raw-throws/invalid/basic.java",
      sha256: "83c1e0d6ac62314345f092d6c9b791f6812290b85334cbc100ac36c92a5ee554",
      text: java_text_107,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-raw-throws/valid/clean.java",
      rel_path: "test/lint/suites/exception/no-raw-throws/valid/clean.java",
      sha256: "e667d22c84b863500cf618bd2162658bd1f7ca4750ea5f1ca890723d51e5e660",
      text: java_text_108,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-throw-npe/invalid/basic.java",
      rel_path: "test/lint/suites/exception/no-throw-npe/invalid/basic.java",
      sha256: "429b952fdb79f6f929ee06518d7e3bbd1f4f3413d64637ec72bdc2199e050bac",
      text: java_text_109,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/no-throw-npe/valid/clean.java",
      rel_path: "test/lint/suites/exception/no-throw-npe/valid/clean.java",
      sha256: "0c82ef1e4bf90c4a389c6d4f4655aab1575a58c48916fcf33d0d06eb6c3c9e06",
      text: java_text_110,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/invalid/basic.java",
      rel_path: "test/lint/suites/exception/silent-swallow/invalid/basic.java",
      sha256: "497a69c8df20871ad0d8b58629d44e9411d8c9e25bbdc9fb2584dc78c22648fa",
      text: java_text_111,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/invalid/boundary.java",
      rel_path: "test/lint/suites/exception/silent-swallow/invalid/boundary.java",
      sha256: "e23e29e0bd58fe0888914fffa4818ff5267fd75d2513acff9abe10fddc7f3460",
      text: java_text_112,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/silent-swallow/valid/clean.java",
      rel_path: "test/lint/suites/exception/silent-swallow/valid/clean.java",
      sha256: "dbc246bdab3567f2259b971909573022af295a24c23cd58447d2f94100fcfaa6",
      text: java_text_113,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/throw-null/invalid/basic.java",
      rel_path: "test/lint/suites/exception/throw-null/invalid/basic.java",
      sha256: "0eace1e4f45e19f379933a9a9ef357757c1dfda60ac281366ddee5c494c41059",
      text: java_text_114,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/exception/throw-null/valid/clean.java",
      rel_path: "test/lint/suites/exception/throw-null/valid/clean.java",
      sha256: "a6c208faa93a3f9b1e54d7b6af70b4424bec762000af3ea53453ae644046dd8b",
      text: java_text_115,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.java",
      rel_path: "test/lint/suites/nop/no-direct-datasource-inject/invalid/basic.java",
      sha256: "5c354f6134ce590f43dfde6b18e6cb65f6f22bb168edc203c0bc97391c9dbd46",
      text: java_text_116,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-direct-datasource-inject/valid/clean.java",
      rel_path: "test/lint/suites/nop/no-direct-datasource-inject/valid/clean.java",
      sha256: "d3a97684aa0f157069098dc8387b8e7ff1894a6f999fc63818a1f2c09f435008",
      text: java_text_117,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/basic.java",
      rel_path: "test/lint/suites/nop/no-vfs-violation/invalid/basic.java",
      sha256: "efdab56600cecd52c7a0dd260f1a71703e442cad7b03d3a0318e30c49d17fad6",
      text: java_text_118,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/invalid/boundary.java",
      rel_path: "test/lint/suites/nop/no-vfs-violation/invalid/boundary.java",
      sha256: "18c5dc9429e14b5d1aafb61c3e95871426393b261e523451f3807d65fc215ea5",
      text: java_text_119,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/no-vfs-violation/valid/clean.java",
      rel_path: "test/lint/suites/nop/no-vfs-violation/valid/clean.java",
      sha256: "d1880e1744a263bb32cce3e80d62421347f638df429a364d3c8e213efd6690fd",
      text: java_text_120,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/query-limit-required/invalid/basic.java",
      rel_path: "test/lint/suites/nop/query-limit-required/invalid/basic.java",
      sha256: "daa7ea70c564606c464fa8f489f35dc0cf7a4f58c710f185e9f9522827e84732",
      text: java_text_121,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/nop/query-limit-required/valid/clean.java",
      rel_path: "test/lint/suites/nop/query-limit-required/valid/clean.java",
      sha256: "072e3f766eb5fa16a506286bb050a602560b9e556e450557e516b09c3f44797b",
      text: java_text_122,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/biginteger-instantiation/invalid/basic.java",
      rel_path: "test/lint/suites/quality/biginteger-instantiation/invalid/basic.java",
      sha256: "acc537e681bbe27f59f06680fe40f6f0c77f29897c1347da377eecfab2cf0ee1",
      text: java_text_123,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/biginteger-instantiation/valid/clean.java",
      rel_path: "test/lint/suites/quality/biginteger-instantiation/valid/clean.java",
      sha256: "babced34f7786a7f42eb367d0ae2b3f9fc2828fdc093e5bc102e66875feebb8a",
      text: java_text_124,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.java",
      rel_path: "test/lint/suites/quality/clone-return-type-mismatch/invalid/basic.java",
      sha256: "39255a2c197764b0c086c5f5182888225aebf09fb11135a0bd0d7a1dafc5b94c",
      text: java_text_125,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/clone-return-type-mismatch/valid/clean.java",
      rel_path: "test/lint/suites/quality/clone-return-type-mismatch/valid/clean.java",
      sha256: "48ad1ddef08d0fc1497d811219afd89bd11faa58aa7fcbc6860d4941508736c2",
      text: java_text_126,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/closeable-not-closed/invalid/basic.java",
      rel_path: "test/lint/suites/quality/closeable-not-closed/invalid/basic.java",
      sha256: "0637ca560b7881ad8f17a41240e88afcfd2e9be431ad9ea84dd1e55ed0bad4f5",
      text: java_text_127,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/closeable-not-closed/valid/clean.java",
      rel_path: "test/lint/suites/quality/closeable-not-closed/valid/clean.java",
      sha256: "c267d89f12c5d306f0a7adb9648684873ab081cd796163f364316bcef502b18f",
      text: java_text_128,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/collection-size-nonnegative/invalid/basic.java",
      rel_path: "test/lint/suites/quality/collection-size-nonnegative/invalid/basic.java",
      sha256: "ab4c7428f6edeb42c8699bd4312d20393fd3994d345a0252af50db88db998d6c",
      text: java_text_129,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/collection-size-nonnegative/valid/clean.java",
      rel_path: "test/lint/suites/quality/collection-size-nonnegative/valid/clean.java",
      sha256: "4867e48d8a0a7d2c2b314d3bc072054cf79a7dae9ee773f96b179f4198d59e37",
      text: java_text_130,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/control-statement-braces/invalid/basic.java",
      rel_path: "test/lint/suites/quality/control-statement-braces/invalid/basic.java",
      sha256: "6a223748621cbd4bbdc226c3f8baddd0ade0ac8d139d296a0df0eb810d3d93bb",
      text: java_text_131,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/control-statement-braces/valid/clean.java",
      rel_path: "test/lint/suites/quality/control-statement-braces/valid/clean.java",
      sha256: "b1ea5fd106bd4f959589a9a4c1170283ac030caffcb088c524e874cbfc68c7dc",
      text: java_text_132,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/covariant-equals/invalid/basic.java",
      rel_path: "test/lint/suites/quality/covariant-equals/invalid/basic.java",
      sha256: "3eb4c54d3ecec365654d64da88384d6644570070830622ddc7a83297d2fcdd9d",
      text: java_text_133,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/covariant-equals/valid/clean.java",
      rel_path: "test/lint/suites/quality/covariant-equals/valid/clean.java",
      sha256: "8ab1c4ff2efae9fb9c15039a2e05425f5b3f364ab35cbe89668e67803336db7b",
      text: java_text_134,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/empty-while-body/invalid/basic.java",
      rel_path: "test/lint/suites/quality/empty-while-body/invalid/basic.java",
      sha256: "dc58cb9e63b6e3da95429a4192d435d4ed722e58de0d86b895d941f369c31f20",
      text: java_text_135,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/empty-while-body/valid/clean.java",
      rel_path: "test/lint/suites/quality/empty-while-body/valid/clean.java",
      sha256: "7804d8b22f53eb11bd3e84320c45d83c2faa26a192f4e7fc9b67b2ca9a8d59cf",
      text: java_text_136,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-branching-in-loop-body/invalid/basic.java",
      sha256: "b8915e9e0e76fe2648c2c60840b354f17fdf2b86978e8366f97b536cc8bf51bd",
      text: java_text_137,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-branching-in-loop-body/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-branching-in-loop-body/valid/clean.java",
      sha256: "25bf3555b8689e7b8df3bdf4c741bcaf29fb436bbf8da700345bb0ad20071721",
      text: java_text_138,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-clone-without-cloneable/invalid/basic.java",
      sha256: "04f03ef12617025f42d8c2b610c556a4649c2ff5e046703bdc4cf972146bdd22",
      text: java_text_139,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-clone-without-cloneable/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-clone-without-cloneable/valid/clean.java",
      sha256: "7dbdcdd9119f5b12b193972ee619202b259bf2cf775047a1ca192d118d4afa6b",
      text: java_text_140,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-constant-condition/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-constant-condition/invalid/basic.java",
      sha256: "3696c41aa2e4e6940e0075bee6b7c4c38407c69cd28c2760c286b5f5898e5dbe",
      text: java_text_141,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-constant-condition/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-constant-condition/valid/clean.java",
      sha256: "64177e0044fdaf2f7d5d0040177c1a94744b25808f77d7d4cdf789d11a4449e1",
      text: java_text_142,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-finalize/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-finalize/invalid/basic.java",
      sha256: "f2eabb975646f506cb9a1d497c22911bb5121c08215608ebe5212eaea0f4b75c",
      text: java_text_143,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-finalize/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-finalize/valid/clean.java",
      sha256: "66fe7e029f75f25a491676ed7b52864f96fb4d04531bdd48d5beec9c04647e2f",
      text: java_text_144,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-native-method/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-native-method/invalid/basic.java",
      sha256: "e62080b269c549e3ad38e78c08cfee777eab6b3b4aef3067a3c9a46cdcdc4002",
      text: java_text_145,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-native-method/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-native-method/valid/clean.java",
      sha256: "2df43ef328a71d662ec8a5a89cfc36428ba91e15aba577b67cac7e70f11bf38f",
      text: java_text_146,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-return-null/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-return-null/invalid/basic.java",
      sha256: "54ed4da94e0ddaa215f4a646f04dccbdc5078c6489c13cd312df75d80cae79cd",
      text: java_text_147,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-return-null/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-return-null/valid/clean.java",
      sha256: "94d1ac2e21a0cfd707bd227a7bd7d3a0a8c7234246f30b2f1fa82384842895dc",
      text: java_text_148,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-self-compare/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-self-compare/invalid/basic.java",
      sha256: "df6f7aa8f1afdff2f430e033b03949675327552330673d15cd76335c56097d0c",
      text: java_text_149,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-self-compare/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-self-compare/valid/clean.java",
      sha256: "54aec25dd0b6ef715a76045cb099449d6680cfe62c2078589ef491a557f2a8e1",
      text: java_text_150,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-star-import/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-star-import/invalid/basic.java",
      sha256: "7a8f725de001e717d367738138a6cec27d63640c4163571d48890276e532863f",
      text: java_text_151,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-star-import/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-star-import/valid/clean.java",
      sha256: "93ee7ae9dc1d7e1fb95eb3b530cd84a685b5a0bf87c65e39232a997779c4b329",
      text: java_text_152,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-string-regex-methods/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-string-regex-methods/invalid/basic.java",
      sha256: "cd36ef0ed7d154e192c1c42922e28e6abfe70b71b8f822fb21155e7edd229be2",
      text: java_text_153,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-string-regex-methods/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-string-regex-methods/valid/clean.java",
      sha256: "90a38d3010c97709f32161869b4bb8749f9f283b4f6a5d47e26560d37cceef08",
      text: java_text_154,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-system-out/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-system-out/invalid/basic.java",
      sha256: "cc99d4ff3bd64f7ed92c1878e7a0ae2ff189b6e260bc6a576bc75b55fa33840a",
      text: java_text_155,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-system-out/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-system-out/valid/clean.java",
      sha256: "c77913faf637a8a9f88c9d6644294372c388e9a59abbcdcc2f2af6a66f4272d0",
      text: java_text_156,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-transactional-annotation/invalid/basic.java",
      rel_path: "test/lint/suites/quality/no-transactional-annotation/invalid/basic.java",
      sha256: "bab811c286758bc6cb415aef26196eb069dcab7188a57c52c57336aac9f9e509",
      text: java_text_157,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/no-transactional-annotation/valid/clean.java",
      rel_path: "test/lint/suites/quality/no-transactional-annotation/valid/clean.java",
      sha256: "68f3ea9bad4b3af203feefe4f918ad9b3649093c93eaaa046e4fb6fd3e067e7f",
      text: java_text_158,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/proper-clone-implementation/invalid/basic.java",
      rel_path: "test/lint/suites/quality/proper-clone-implementation/invalid/basic.java",
      sha256: "64ee45d44a3dde0cdfa08ccee2f373b7db37da184561558acb4d4fbb37b0ce6e",
      text: java_text_159,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/proper-clone-implementation/valid/clean.java",
      rel_path: "test/lint/suites/quality/proper-clone-implementation/valid/clean.java",
      sha256: "5021825b1006206533c6ae7e14e79bc6f1d9c101188c7e8ca810ffa9620f38a7",
      text: java_text_160,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/random-mod/invalid/basic.java",
      rel_path: "test/lint/suites/quality/random-mod/invalid/basic.java",
      sha256: "85e41c974673b42cf7a1f947ba21964761102e022f4d1852b9481da1c7d96b70",
      text: java_text_161,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/random-mod/valid/clean.java",
      rel_path: "test/lint/suites/quality/random-mod/valid/clean.java",
      sha256: "2a1803261d78f5f1200c4a2020e3377a4126573cf943bd304c79a5823e401767",
      text: java_text_162,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-hashtable/invalid/basic.java",
      rel_path: "test/lint/suites/quality/replace-hashtable/invalid/basic.java",
      sha256: "d5745e78420380896e77f6fa313a167c135ffecf0a97c4f2d03552c4c49205aa",
      text: java_text_163,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-hashtable/valid/clean.java",
      rel_path: "test/lint/suites/quality/replace-hashtable/valid/clean.java",
      sha256: "17c90b25a02328e1f55554fffaede44dede2ce093e56422374e2a31a5a7c4806",
      text: java_text_164,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-vector/invalid/basic.java",
      rel_path: "test/lint/suites/quality/replace-vector/invalid/basic.java",
      sha256: "2a85b1d51c763707ae8dfd354e2f54310481a49849e0b356e358fb694e8bb696",
      text: java_text_165,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/replace-vector/valid/clean.java",
      rel_path: "test/lint/suites/quality/replace-vector/valid/clean.java",
      sha256: "bfaef4f36ff0683481735dc062705c504240ad73b057391476aa65c175ccc266",
      text: java_text_166,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-comparison/invalid/basic.java",
      rel_path: "test/lint/suites/quality/self-comparison/invalid/basic.java",
      sha256: "0526866bf6b89967fbe90ccbee35250d97800f57b04e73380e795e5bd3a71ee3",
      text: java_text_167,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-comparison/valid/clean.java",
      rel_path: "test/lint/suites/quality/self-comparison/valid/clean.java",
      sha256: "e61104a5ab99fe3b75d52f888a861dc9a9966c4b7389f13260953fc404a4a52a",
      text: java_text_168,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-equals/invalid/basic.java",
      rel_path: "test/lint/suites/quality/self-equals/invalid/basic.java",
      sha256: "048993b59e3888a1d9b9951b1c5657231f4937ec7d3497c9b2dfee1f1c1afcda",
      text: java_text_169,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/self-equals/valid/clean.java",
      rel_path: "test/lint/suites/quality/self-equals/valid/clean.java",
      sha256: "611f34e0064d34dfdd92192307ab6c6bbc5720d88e3ba57e42b3cc44aa4d0d99",
      text: java_text_170,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-instantiation/invalid/basic.java",
      rel_path: "test/lint/suites/quality/string-instantiation/invalid/basic.java",
      sha256: "2412f8a0544d6eb07ce2e1929565d89f515477830b1677ac3d075d412e0c5956",
      text: java_text_171,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-instantiation/valid/clean.java",
      rel_path: "test/lint/suites/quality/string-instantiation/valid/clean.java",
      sha256: "ed7b4092ebaac985d38e52a582271b7481dfbf75195651c01c3fc1e81b5164c7",
      text: java_text_172,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-literal-equality/invalid/basic.java",
      rel_path: "test/lint/suites/quality/string-literal-equality/invalid/basic.java",
      sha256: "83401f69d34dc8f937aaeb8011012420a47ad22c58d51ecab62e06d552afea10",
      text: java_text_173,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/string-literal-equality/valid/clean.java",
      rel_path: "test/lint/suites/quality/string-literal-equality/valid/clean.java",
      sha256: "aaa46c788f7086b79ac4f78c1fc1e6bbe34ca89b06885c10710903528d9aef84",
      text: java_text_174,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/use-collection-isempty/invalid/basic.java",
      rel_path: "test/lint/suites/quality/use-collection-isempty/invalid/basic.java",
      sha256: "7c5db2b2d8588654fa48dd2fd58d8679776aeb96953c155c8de80c2b280759ab",
      text: java_text_175,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/quality/use-collection-isempty/valid/clean.java",
      rel_path: "test/lint/suites/quality/use-collection-isempty/valid/clean.java",
      sha256: "deb315323db0eb924e39f0737b6855cacfa510a2877a72009773346b1827dd9c",
      text: java_text_176,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-class-forname/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-class-forname/invalid/basic.java",
      sha256: "fcd161b6564ae2113c393ea64ada5f94355112239f328a21642e74fd143f837a",
      text: java_text_177,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-class-forname/valid/clean.java",
      rel_path: "test/lint/suites/security/no-class-forname/valid/clean.java",
      sha256: "eb4ee83651e724a618c8257a074d5d9a60202aa41daf8a14a04f651d9f87fd82",
      text: java_text_178,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-des-encryption/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-des-encryption/invalid/basic.java",
      sha256: "06a3895ce6c917ead8ded4e9bf4c8d57346e5b29ced57c99ebffe8f099ccd8c7",
      text: java_text_179,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-des-encryption/valid/clean.java",
      rel_path: "test/lint/suites/security/no-des-encryption/valid/clean.java",
      sha256: "f541efae816fb26f2580f7d6bf4a6ab12bc9300451873b94b987b4018a34ecf2",
      text: java_text_180,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-crypto/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-hardcoded-crypto/invalid/basic.java",
      sha256: "5f103d5fd6ba75393ff5fb570c21b387f6ce5c2a89dd4189f3266e62a1e87467",
      text: java_text_181,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-crypto/valid/clean.java",
      rel_path: "test/lint/suites/security/no-hardcoded-crypto/valid/clean.java",
      sha256: "14dad2fe177db54b1ab7a56d7d70e583f9018a237d346bbc135b55434b8c1512",
      text: java_text_182,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-iv/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-hardcoded-iv/invalid/basic.java",
      sha256: "13b38baf6b6c06271818d47c812f72a95e338e6fbeffd7d2a1d95434bbd8160e",
      text: java_text_183,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-hardcoded-iv/valid/clean.java",
      rel_path: "test/lint/suites/security/no-hardcoded-iv/valid/clean.java",
      sha256: "9aa4ac24679455904ccb04f5e22be1006b3917a425fb14dee215a33c74e437bc",
      text: java_text_184,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-md5-digest/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-md5-digest/invalid/basic.java",
      sha256: "b2a3b34f8b1bc114dc45d678778e3e1870a830b5c0ca84d7fe3cc30b27e88738",
      text: java_text_185,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-md5-digest/valid/clean.java",
      rel_path: "test/lint/suites/security/no-md5-digest/valid/clean.java",
      sha256: "3ab05fa13f7d8f4840ca70996b4efe77c1e3c73196341676260b8d66c24fe0d5",
      text: java_text_186,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-runtime-exec/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-runtime-exec/invalid/basic.java",
      sha256: "f8260445a1fc82b7a7534d2781cdbc135c41484818c992572bc17929bb585595",
      text: java_text_187,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-runtime-exec/valid/clean.java",
      rel_path: "test/lint/suites/security/no-runtime-exec/valid/clean.java",
      sha256: "0257276023c9070bec64ccaa5fe71c5681b2916ef841858e1541cb8c8ee3c729",
      text: java_text_188,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-sensitive-literal/invalid/basic.java",
      rel_path: "test/lint/suites/security/no-sensitive-literal/invalid/basic.java",
      sha256: "350e114b250018c18f31bdb8cba10eff1602c4a0cf3636c26ed1198e937bd44c",
      text: java_text_189,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/security/no-sensitive-literal/valid/clean.java",
      rel_path: "test/lint/suites/security/no-sensitive-literal/valid/clean.java",
      sha256: "4f88bbebd0c4e750605a54f71b7f6f6a7a0399115a77a480b7dc15d30dea818e",
      text: java_text_190,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.java",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/annotation-suppressed.java",
      sha256: "9a063f91e03a288c2944f94b5859536ccf874679353445212c88e1b11331bf42",
      text: java_text_191,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.java",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/comment-suppressed.java",
      sha256: "15c625c0b405a887b8cb2be198beabd70ea868bcb596c48d813fd1ecc9ad2a2b",
      text: java_text_192,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.java",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/unpaired-disable.java",
      sha256: "0510d28988852e037a8d53da12166a668b0a97505d63a5544a1a046c25e93b6f",
      text: java_text_193,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.java",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/invalid/unused-directive.java",
      sha256: "60b1a4dedf218463a36635fe30d21f90285ac27d458fcebf69592393b8731819",
      text: java_text_194,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-nop/src/test/resources/_vfs/test/lint/suites/suppression/no-suppress-demo/valid/clean.java",
      rel_path: "test/lint/suites/suppression/no-suppress-demo/valid/clean.java",
      sha256: "3de261b1d57fd8591698b3fad2656bf7f941b2e56dffe742c1f96fae1338c9d0",
      text: java_text_195,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/test/resources/_vfs/test/lint/refactor-p0/fixtures/legacy.after.java",
      rel_path: "test/lint/refactor-p0/fixtures/legacy.after.java",
      sha256: "f143946341c0e80ba55ecd5010b378b9d00eab326d16e54d913647d91493c0e1",
      text: java_text_196,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/test/resources/_vfs/test/lint/refactor-p0/fixtures/legacy.before.java",
      rel_path: "test/lint/refactor-p0/fixtures/legacy.before.java",
      sha256: "f143946341c0e80ba55ecd5010b378b9d00eab326d16e54d913647d91493c0e1",
      text: java_text_197,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/test/resources/_vfs/test/lint/refactor-p0/fixtures/sample.after.java",
      rel_path: "test/lint/refactor-p0/fixtures/sample.after.java",
      sha256: "8c3897c894ddc7cc6720f01b06f155aae16df5dbd7024d85c0b42380c23c0869",
      text: java_text_198,
    },
    {
      path: "nop-tools/nop-refactor/nop-refactor-graphql/src/test/resources/_vfs/test/lint/refactor-p0/fixtures/sample.before.java",
      rel_path: "test/lint/refactor-p0/fixtures/sample.before.java",
      sha256: "741187a398373dec182d22eedc474f61efd0cc93921e5fea822c8538b47e4f2f",
      text: java_text_199,
    },
  ]
}

///|
/// inventory `asset-java` family 全量 item 数（total = src + build）。
pub const EXPECTED_JAVA_COUNT : Int32 = 394

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_JAVA_SRC_COUNT : Int32 = 200

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_JAVA_BUILD_COUNT : Int32 = 194

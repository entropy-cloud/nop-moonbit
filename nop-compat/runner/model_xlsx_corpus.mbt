/// inventory `asset-xlsx` family 全量语料（145 items = src 75 +
/// 构建副本 70（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct XlsxCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
/// 二进制项登记向量（sha256 + byte_len + magic4；登记不加载，live-disk
/// 守卫承载字节保真——WI17 OQ4 二进制面裁定）。
#derive(Eq, Debug)
pub(all) struct XlsxBinaryCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  byte_len : Int32
  magic4 : String
}

///|
/// `asset-xlsx` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn xlsx_corpus_items() -> Array[XlsxCorpusItem] {
  []
}

///|
/// `asset-xlsx` family 全量 src 二进制项登记向量表（pin 顺序）。
pub fn xlsx_binary_corpus_items() -> Array[XlsxBinaryCorpusItem] {
  [
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/simple.record-file.xlsx",
      rel_path: "test/batch/simple.record-file.xlsx",
      sha256: "45be3ed756aef606638b6d0d745996c5bd744c8af77b54a783aab64412f6bf28",
      byte_len: 12552,
      magic4: "504b0304",
    },
    {
      path: "nop-batch/nop-batch-dsl/src/test/resources/_vfs/test/batch/test.xlsx",
      rel_path: "test/batch/test.xlsx",
      sha256: "c47d2ec1cbcc5f241173ac78864e281162c64d86e32731440ad284b99a54f4aa",
      byte_len: 10718,
      magic4: "504b0304",
    },
    {
      path: "nop-batch/nop-batch-gen/src/main/resources/_vfs/nop/batch/imp/template.batch-gen.xlsx",
      rel_path: "nop/batch/imp/template.batch-gen.xlsx",
      sha256: "009d222aa710ad2981953be94d5e891ba395fa9db445695951cf51d3d84290ae",
      byte_len: 12657,
      magic4: "504b0304",
    },
    {
      path: "nop-demo/nop-spring-report-demo/src/main/resources/_vfs/nop/test/imp/template3.test.xlsx",
      rel_path: "nop/test/imp/template3.test.xlsx",
      sha256: "4d1413892c5e927b1fa9b8427b4eb5b38f5e0cd46dcfeba80d5d21edfb23983f",
      byte_len: 10851,
      magic4: "504b0304",
    },
    {
      path: "nop-demo/nop-spring-report-demo/src/main/resources/_vfs/nop/test/report/test-report.xpt.xlsx",
      rel_path: "nop/test/report/test-report.xpt.xlsx",
      sha256: "d3b946dd47eea65b53df90f6216a87980ce1bc7ff68e63081eadf12b780ec26c",
      byte_len: 12689,
      magic4: "504b0304",
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-xlsx/src/main/resources/_vfs/nop/ooxml/templates/empty.xlsx",
      rel_path: "nop/ooxml/templates/empty.xlsx",
      sha256: "c3523bd13e4e354b15864408644c37a1b6965a4461166656f1be741757b9d681",
      byte_len: 8432,
      magic4: "504b0304",
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-xlsx/src/main/resources/_vfs/nop/ooxml/templates/simple-data.xpt.xlsx",
      rel_path: "nop/ooxml/templates/simple-data.xpt.xlsx",
      sha256: "f825a13c98df94e714e541b029121c7690db696d9f74e0e6698c685ca33bd0e7",
      byte_len: 9307,
      magic4: "504b0304",
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/record/imp/template.record-file.xlsx",
      rel_path: "nop/record/imp/template.record-file.xlsx",
      sha256: "a67ade08c07961da57caf18b70756542a790c9391624db9574270723724859cd",
      byte_len: 16760,
      magic4: "504b0304",
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/nop/record/mapping/test/demo.record-mappings.xlsx",
      rel_path: "nop/record/mapping/test/demo.record-mappings.xlsx",
      sha256: "d67582a648c1766ed10d3d3e991430eef5e100348547d43aaaa21bba8da44f75",
      byte_len: 14686,
      magic4: "504b0304",
    },
    {
      path: "nop-format/nop-record/src/test/resources/_vfs/test/record/test.record-file.xlsx",
      rel_path: "test/record/test.record-file.xlsx",
      sha256: "e14b89f1675d2879119714500b4bf40d62608b16e0dfe191d73e12c91dc9bdde",
      byte_len: 15265,
      magic4: "504b0304",
    },
    {
      path: "nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/record/imp/template.record-mappings.xlsx",
      rel_path: "nop/record/imp/template.record-mappings.xlsx",
      sha256: "defa92f25ce2dc36fdaf313433a32a023972b7743446a0f964eaa3020e0cf69f",
      byte_len: 14356,
      magic4: "504b0304",
    },
    {
      path: "nop-network/nop-rpc/nop-rpc-model/src/main/resources/_vfs/nop/rpc/imp/template.api.xlsx",
      rel_path: "nop/rpc/imp/template.api.xlsx",
      sha256: "78cab188c29bfa8c298ad5290348973096fbc291351f0dbc6fe3baac8430233a",
      byte_len: 13678,
      magic4: "504b0304",
    },
    {
      path: "nop-persistence/nop-orm-model/src/main/resources/_vfs/nop/orm/imp/template.orm.xlsx",
      rel_path: "nop/orm/imp/template.orm.xlsx",
      sha256: "927505fbea2971556f81c94aaf12bcd72521438d09ecd484a2aa1c7a8b446551",
      byte_len: 17986,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-chart-report/src/test/resources/_vfs/nop/report/demo/test-bar-chart.xpt.xlsx",
      rel_path: "nop/report/demo/test-bar-chart.xpt.xlsx",
      sha256: "8efa55695ef3f75c3a3773afc825c5f41f037c62c66e7601341698a76b84dbc4",
      byte_len: 18473,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-bar-chart.xpt.xlsx",
      rel_path: "nop/report/demo/test-bar-chart.xpt.xlsx",
      sha256: "8efa55695ef3f75c3a3773afc825c5f41f037c62c66e7601341698a76b84dbc4",
      byte_len: 18473,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-expand-excel-formula.xpt.xlsx",
      rel_path: "nop/report/demo/test-expand-excel-formula.xpt.xlsx",
      sha256: "664011cf40295c98bec9361f34a6ced65b5f40cb66c1131dff9feb4c66e52860",
      byte_len: 10456,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-expand-inplace-count.xpt.xlsx",
      rel_path: "nop/report/demo/test-expand-inplace-count.xpt.xlsx",
      sha256: "5bbb92c20e025e2e24a4927af0bb5e2898e333b5e6a5a41c95bee99123d7663b",
      byte_len: 16433,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-hidden.xpt.xlsx",
      rel_path: "nop/report/demo/test-hidden.xpt.xlsx",
      sha256: "6753e18282b020008af11f4107d6ad75145af6fde4049480debaf76b73e78403",
      byte_len: 9996,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-image.xpt.xlsx",
      rel_path: "nop/report/demo/test-image.xpt.xlsx",
      sha256: "0ad74c88732687736450ffa4d6dc32728ce13fe9eed0ef8ce5adc5c6ead6b750",
      byte_len: 227643,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-layer-coordinate.xpt.xlsx",
      rel_path: "nop/report/demo/test-layer-coordinate.xpt.xlsx",
      sha256: "6e1cda755f64306d4f1c46724226923fe48eef3b1afe394398c0d5223cfe9c8a",
      byte_len: 10865,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-range-formula.xpt.xlsx",
      rel_path: "nop/report/demo/test-range-formula.xpt.xlsx",
      sha256: "2f367823a44ec4008e30fbab9b467a715f78e287c913d019bfbda30b45427c24",
      byte_len: 12726,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test-sum-values.xpt.xlsx",
      rel_path: "nop/report/demo/test-sum-values.xpt.xlsx",
      sha256: "049af06bd331201cbd139ba6615faa8f5882aee03d304c352d4da185cc325651",
      byte_len: 12808,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/demo/test.xpt.xlsx",
      rel_path: "nop/report/demo/test.xpt.xlsx",
      sha256: "0f42aa66ce0584e13a162c30f1d9ef041bb457ba52d415146a8db5efd9bd59b5",
      byte_len: 17335,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/calc.xlsx",
      rel_path: "nop/report/orm/calc.xlsx",
      sha256: "e5840d0f6073f8df49098489645267f23301e8dd5f8f28f9243c0d3eeb50ccf9",
      byte_len: 29998,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/orm/test-template.orm.xlsx",
      rel_path: "nop/report/orm/test-template.orm.xlsx",
      sha256: "32faad1ba014141274b040fb9d8c560f7688bf2f5bc38afdd0ae70808aac00fd",
      byte_len: 13310,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/01-档案式报表.xpt.xlsx",
      rel_path: "nop/report/demo/base/01-档案式报表.xpt.xlsx",
      sha256: "15a84e0a6e67d0424f687c2c3bd8d34ae1b286f0dccf010e097e48d6757cd2c7",
      byte_len: 17618,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/02-段落明细表.xpt.xlsx",
      rel_path: "nop/report/demo/base/02-段落明细表.xpt.xlsx",
      sha256: "1fe1f2955777032c1c5037471bd84f9ff8fed7fd221c4f6069a2d6a4aa0a9d7f",
      byte_len: 13811,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/03-复杂多源报表.xpt.xlsx",
      rel_path: "nop/report/demo/base/03-复杂多源报表.xpt.xlsx",
      sha256: "1107b1ccc5a82d88551d4ed030a1b63a7886ba617f4908640effd03fae727e7d",
      byte_len: 12802,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/04-交叉报表—数据双向扩展.xpt.xlsx",
      rel_path: "nop/report/demo/base/04-交叉报表—数据双向扩展.xpt.xlsx",
      sha256: "9495eeb1987e1111a34dc6e8075d5e5da6b2b4dd944778b8faaaf6cd11064013",
      byte_len: 13002,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/05-同比环比等财务统计表.xpt.xlsx",
      rel_path: "nop/report/demo/base/05-同比环比等财务统计表.xpt.xlsx",
      sha256: "9ecfe9c6614235756be550a810fd1d9436e5df6d45c5f85eb83f789ce5fe9b8c",
      byte_len: 14539,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/06-Sheet循环.xpt.xlsx",
      rel_path: "nop/report/demo/base/06-Sheet循环.xpt.xlsx",
      sha256: "5f8b825b1dd9ac371f60f332fd2e88008f94ea834264f409f8605a2c6d866da9",
      byte_len: 17536,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/07-数据钻取主报表.xpt.xlsx",
      rel_path: "nop/report/demo/base/07-数据钻取主报表.xpt.xlsx",
      sha256: "b43eeddfddcf0735feee29eedb2122cb894d4322211f9f2b59812ed37f8e08ce",
      byte_len: 13590,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/08-动态展开列.xpt.xlsx",
      rel_path: "nop/report/demo/base/08-动态展开列.xpt.xlsx",
      sha256: "1e15141d60deef04414458ecdb6f571187cc8642e2407e2f14d8d9a28855bf1a",
      byte_len: 17028,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/09-套打.xpt.xlsx",
      rel_path: "nop/report/demo/base/09-套打.xpt.xlsx",
      sha256: "1d3e959502ce442165a26c9a15b1298c433422013df13ea6b5ff190b340397cb",
      byte_len: 402828,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/10-导出Excel公式.xpt.xlsx",
      rel_path: "nop/report/demo/base/10-导出Excel公式.xpt.xlsx",
      sha256: "48201f01c0b6764213557c5facb6a60f46c382ef18aa78f4d711a978de570c0b",
      byte_len: 12636,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/11-打印条码和二维码.xpt.xlsx",
      rel_path: "nop/report/demo/base/11-打印条码和二维码.xpt.xlsx",
      sha256: "6a50cbe8c2bde41680dce3dc8b60d4549e50222b5cdc422a46120c5f4b893a49",
      byte_len: 14897,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/12-动态Sheet和动态列.xpt.xlsx",
      rel_path: "nop/report/demo/base/12-动态Sheet和动态列.xpt.xlsx",
      sha256: "61d5a42a0ff9a49369d50162ddc151f6dfba8709dab7957634101beef5afbafd",
      byte_len: 12885,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/13-复杂结构列展开.xpt.xlsx",
      rel_path: "nop/report/demo/base/13-复杂结构列展开.xpt.xlsx",
      sha256: "634fc70f30b01b27bb060311624edfb0d4494fe14176b91fddb8a46d52e51c1b",
      byte_len: 12732,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/14-复杂结构行展开.xpt.xlsx",
      rel_path: "nop/report/demo/base/14-复杂结构行展开.xpt.xlsx",
      sha256: "57629f61c9a01c1c599d88745230462c0ad810a4f874403cdae5ad2144fd6610",
      byte_len: 13140,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/15-兄弟节点同时展开.xpt.xlsx",
      rel_path: "nop/report/demo/base/15-兄弟节点同时展开.xpt.xlsx",
      sha256: "04d6be9c7356c471408b8b919ae693b594bb390b876aa6962981daeff1af5ff2",
      byte_len: 11438,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/16-多个数据源展开.xpt.xlsx",
      rel_path: "nop/report/demo/base/16-多个数据源展开.xpt.xlsx",
      sha256: "800833ac06287da4364954376b335ac42ae57cae966e988b4c766ebca1b6e7c4",
      byte_len: 14062,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/17-动态Sheet和动态列.xpt.xlsx",
      rel_path: "nop/report/demo/base/17-动态Sheet和动态列.xpt.xlsx",
      sha256: "dc6b94984d0b9aa7398b5fe754f919cdf5a82f6de89fd2c1854253336534e000",
      byte_len: 14052,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/base/18-兄弟节点不自动展开.xpt.xlsx",
      rel_path: "nop/report/demo/base/18-兄弟节点不自动展开.xpt.xlsx",
      sha256: "a68669d63d78c9db951cd1ff5103bc3b654eaec8c3f8aec8eee61253891e2a53",
      byte_len: 13538,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/ext/report-with-params.xpt.xlsx",
      rel_path: "nop/report/demo/ext/report-with-params.xpt.xlsx",
      sha256: "0f42aa66ce0584e13a162c30f1d9ef041bb457ba52d415146a8db5efd9bd59b5",
      byte_len: 17335,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/main/resources/_vfs/nop/report/demo/performance/测试同比环比.xpt.xlsx",
      rel_path: "nop/report/demo/performance/测试同比环比.xpt.xlsx",
      sha256: "04257467f39617f47b94fb6dff3f2fd15468843d4e220f21f3f02076e1f85460",
      byte_len: 14648,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/template-group-header.test.xlsx",
      rel_path: "nop/test/imp/template-group-header.test.xlsx",
      sha256: "a130efe834c1ad5eb7af03f7ee70fe71a3b96db8a7743e619c221a0dfe33dea4",
      byte_len: 10538,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/template3.test.xlsx",
      rel_path: "nop/test/imp/template3.test.xlsx",
      sha256: "622151dd06aeff9516af8b5ef41b67fa8017c9d0d3da887ebf66c8afc0e2a394",
      byte_len: 10902,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/template4.test.xlsx",
      rel_path: "nop/test/imp/template4.test.xlsx",
      sha256: "3d18f897628a0e05b8b03243c30f4edb5dd499b00027d0d994ae5aab3cb09306",
      byte_len: 14998,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/template5.test.xlsx",
      rel_path: "nop/test/imp/template5.test.xlsx",
      sha256: "69e5375fe73301e0dca214bfbf47ed4d0bd1eca60a89a58688e9ae3303d7ebdc",
      byte_len: 10506,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/template5.xlsx",
      rel_path: "nop/test/imp/template5.xlsx",
      sha256: "3925ea3139884b8e744e16f8b886b7f1dffaedbb435e99672a65d6f69575fc48",
      byte_len: 13165,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/nop/test/imp/tree.test.xlsx",
      rel_path: "nop/test/imp/tree.test.xlsx",
      sha256: "0975ea24a850b4ced36927f42d4d0220f7d76cce12465622b0fa218f3b030240",
      byte_len: 9363,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/report/test-jdbc-data-set.xpt.xlsx",
      rel_path: "report/test-jdbc-data-set.xpt.xlsx",
      sha256: "348c772c9ff09687eae3f29ec3849f77567032a4340871d34d13a3012538b899",
      byte_len: 9868,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/report/validate-after-expand.xpt.xlsx",
      rel_path: "report/validate-after-expand.xpt.xlsx",
      sha256: "224f369500d454c386e656e84cc4ffff338bace771deca0907940b415f12445b",
      byte_len: 12804,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/report/通过scope传递数据.xpt.xlsx",
      rel_path: "report/通过scope传递数据.xpt.xlsx",
      sha256: "fc3a5a6d7f7f4e6e0cd49ac1b59d135aa4b2df85aee36eb179271e370e7edeaf",
      byte_len: 12644,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-pdf/src/test/resources/_vfs/test/test-bar-chart.xpt.xlsx",
      rel_path: "test/test-bar-chart.xpt.xlsx",
      sha256: "8efa55695ef3f75c3a3773afc825c5f41f037c62c66e7601341698a76b84dbc4",
      byte_len: 18473,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-pdf/src/test/resources/_vfs/test/test-image.xpt.xlsx",
      rel_path: "test/test-image.xpt.xlsx",
      sha256: "2addf45c324992cbdd18e799cf5ca15b0e88f399e13439271d69ee5c2c6dc7a9",
      byte_len: 15828,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-pdf/src/test/resources/_vfs/test/test-pdf-simple.xpt.xlsx",
      rel_path: "test/test-pdf-simple.xpt.xlsx",
      sha256: "84bcf577b7db49549561e22b6602433db7cef72b97d32c793acc1e9b165dc560",
      byte_len: 9295,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-pdf/src/test/resources/_vfs/test/test-pdf.xpt.xlsx",
      rel_path: "test/test-pdf.xpt.xlsx",
      sha256: "22498148071c311499247086b746b64a6cae2a736a5b3fee59e48930d7e27713",
      byte_len: 17356,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-service/src/test/resources/_vfs/report/auth/sec-rows.xpt.xlsx",
      rel_path: "report/auth/sec-rows.xpt.xlsx",
      sha256: "348c772c9ff09687eae3f29ec3849f77567032a4340871d34d13a3012538b899",
      byte_len: 9868,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-service/src/test/resources/_vfs/report/auth/test-auth-jdbc-denied.xpt.xlsx",
      rel_path: "report/auth/test-auth-jdbc-denied.xpt.xlsx",
      sha256: "7c4a25cb7ee82f6867b69e86da2560f963847f4564dcc8207404c8645d30b66e",
      byte_len: 7489,
      magic4: "504b0304",
    },
    {
      path: "nop-report/nop-report-service/src/test/resources/_vfs/report/auth/test-auth-jdbc.xpt.xlsx",
      rel_path: "report/auth/test-auth-jdbc.xpt.xlsx",
      sha256: "348c772c9ff09687eae3f29ec3849f77567032a4340871d34d13a3012538b899",
      byte_len: 9868,
      magic4: "504b0304",
    },
    {
      path: "nop-rule/nop-rule-core/src/test/resources/_vfs/nop/rule/test/test-matrix.rule.xlsx",
      rel_path: "nop/rule/test/test-matrix.rule.xlsx",
      sha256: "a3f1d352fb697469301978fd596239c5d82041245bc743e1228ca3a4d9aea868",
      byte_len: 15194,
      magic4: "504b0304",
    },
    {
      path: "nop-rule/nop-rule-core/src/test/resources/_vfs/nop/rule/test/test-multi-output.rule.xlsx",
      rel_path: "nop/rule/test/test-multi-output.rule.xlsx",
      sha256: "a8c33ed9bc1d06c8bd425a071c149d3b75068c0224abb0edb04a1d8b8facf9e7",
      byte_len: 12359,
      magic4: "504b0304",
    },
    {
      path: "nop-rule/nop-rule-core/src/test/resources/_vfs/nop/rule/test/test-rule-function.rule.xlsx",
      rel_path: "nop/rule/test/test-rule-function.rule.xlsx",
      sha256: "aef90244cc2be0c6191e280b12a3d45db9552d05a7dc584242453d413e10b968",
      byte_len: 12037,
      magic4: "504b0304",
    },
    {
      path: "nop-rule/nop-rule-core/src/test/resources/_vfs/nop/rule/test/test-rule-list.rule.xlsx",
      rel_path: "nop/rule/test/test-rule-list.rule.xlsx",
      sha256: "fc5cb40651e66e7cee546207569a35721315df7f445cfd0edb60a45e20b26cc6",
      byte_len: 12707,
      magic4: "504b0304",
    },
    {
      path: "nop-rule/nop-rule-core/src/test/resources/_vfs/nop/rule/test/test-table-in.rule.xlsx",
      rel_path: "nop/rule/test/test-table-in.rule.xlsx",
      sha256: "4ae8ac4b411ef327c9ed6b3098b19137ab5ec1a1dc030319325352f91f738e1e",
      byte_len: 13940,
      magic4: "504b0304",
    },
    {
      path: "nop-rule/nop-rule-core/src/test/resources/_vfs/nop/rule/test/test-table.rule.xlsx",
      rel_path: "nop/rule/test/test-table.rule.xlsx",
      sha256: "37697ea3dbc949a86ae92c8e1e1d54d80d682634eeb682e3fb426af4c78a9e92",
      byte_len: 11856,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/xpt/test-large-ds.xpt.xlsx",
      rel_path: "xpt/test-large-ds.xpt.xlsx",
      sha256: "c913e24b9d89b0b91ec35260c3e3815399d04e5033d866945c43ce378cb30d66",
      byte_len: 11798,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli-core/src/test/resources/_vfs/xpt/test.xpt.xlsx",
      rel_path: "xpt/test.xpt.xlsx",
      sha256: "4e5eff82a1500ae3078d6dce655895ef0e382280a7eb7c63cd53c5e3d5c01f18",
      byte_len: 10412,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/app/demo/orm/demo-delta.orm.xlsx",
      rel_path: "app/demo/orm/demo-delta.orm.xlsx",
      sha256: "5a9cda918d6ea00dfc8f6d53d383619cf5f52bba7858b90da994a9ce414c1cca",
      byte_len: 15601,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/app/demo/orm/demo.orm.xlsx",
      rel_path: "app/demo/orm/demo.orm.xlsx",
      sha256: "d46f77d908704a650b21eb3f78de89d282478ecf42333f9b899eaf6e36d0be17",
      byte_len: 31607,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/batch/create-card.batch-gen.xlsx",
      rel_path: "batch/create-card.batch-gen.xlsx",
      sha256: "dd605daf76946e74594c1ed2921aed2b8ff6e40a10f2a5fc57e96a8283a4b9ef",
      byte_len: 14374,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/batch/demo-card.xpt.xlsx",
      rel_path: "batch/demo-card.xpt.xlsx",
      sha256: "c4c8956b123f58b8037017e1aaf06efad760020c2c0627c6f894b79589da2897",
      byte_len: 11984,
      magic4: "504b0304",
    },
    {
      path: "nop-runner/nop-cli/demo/_vfs/batch/txn.record-file.xlsx",
      rel_path: "batch/txn.record-file.xlsx",
      sha256: "0ac4bb8d1e32d2bf4ac6cba49dc44c8b8f22b55c3cf8b20d26773346a47fb815",
      byte_len: 15902,
      magic4: "504b0304",
    },
    {
      path: "nop-task/nop-task-ext/src/test/resources/_vfs/nop/demo/rule/discount.rule.xlsx",
      rel_path: "nop/demo/rule/discount.rule.xlsx",
      sha256: "5f630887d9bd84ec6b5a0a8ff9ba2f22d21e42bc7d543e4232aa68622c3f3e75",
      byte_len: 11544,
      magic4: "504b0304",
    },
  ]
}

///|
/// inventory `asset-xlsx` family 全量 item 数（total = src + build）。
pub const EXPECTED_XLSX_COUNT : Int32 = 145

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XLSX_SRC_COUNT : Int32 = 75

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XLSX_BUILD_COUNT : Int32 = 70

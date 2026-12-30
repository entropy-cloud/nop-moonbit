/// inventory `asset-js` family 全量语料（97 items = src 50 +
/// 构建副本 47（registered carrier，parity WI3 裁决口径：登记不加载）。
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
pub(all) struct JsCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 js_text_0
let js_text_0 : String = "return {\n" +
  "    test(options, page){\n" +
  "        page.env.alert('test')\n" +
  "    }\n" +
  "}"

///|
///文本常量 js_text_1
let js_text_1 : String = "//generate from /nop/auth/pages/DemoPage/demo.lib.xjs\n" +
  "System.register(['@nop-chaos/sdk', './sub.lib.js'], (function (exports) {\n" +
  "    'use strict';\n" +
  "    var ajaxFetch, ajaxRequest, myAction;\n" +
  "    return {\n" +
  "        setters: [module => {\n" +
  "            ajaxFetch = module.ajaxFetch;\n" +
  "            ajaxRequest = module.ajaxRequest;\n" +
  "        }, module => {\n" +
  "            myAction = module.myAction;\n" +
  "        }],\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            exports('testAction', testAction);\n" +
  "            exports('handlePageAction', handlePageAction)\n" +
  "\n" +
  "            function handlePageAction(args, page){\n" +
  "              page.env.alert('pageAction:'+args.a)\n" +
  "            }\n" +
  "\n" +
  "            function myAction2(options, page){\n" +
  "                page.env.alert(\"in sub2 lib\");\n" +
  "            }\n" +
  "\n" +
  "            function testAction(options, page){\n" +
  "            page.env.alert(\"xx\");\n" +
  "            ajaxFetch({url:'/r/NopAuthUser__findPage'});\n" +
  "           // myAction(options,page);\n" +
  "           // myAction2(options,page);\n" +
  "            return Promise.resolve({\n" +
  "            status: 200 ,\n" +
  "            data: {\n" +
  "            status: 0\n" +
  "            }\n" +
  "            })\n" +
  "            }\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_2
let js_text_2 : String = "export function myAction2(options, page){\n" +
  "    page.env.alert(\"in sub2 lib\");\n" +
  "}"

///|
///文本常量 js_text_3
let js_text_3 : String = "//generate from /nop/auth/pages/DemoPage/sub.lib.xjs\n" +
  "System.register([], (function (exports) {\n" +
  "	'use strict';\n" +
  "	return {\n" +
  "		execute: (function () {\n" +
  "\n" +
  "			exports('myAction', myAction);\n" +
  "\n" +
  "			function myAction(options, page){\n" +
  "			page.env.alert(\"in sub lib\");\n" +
  "			}\n" +
  "\n" +
  "		})\n" +
  "	};\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_4
let js_text_4 : String = "//generate from /nop/auth/pages/NopAuthDept/NopAuthDept.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_5
let js_text_5 : String = "//generate from /nop/auth/pages/NopAuthExtLogin/NopAuthExtLogin.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_6
let js_text_6 : String = "//generate from /nop/auth/pages/NopAuthGroup/NopAuthGroup.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_7
let js_text_7 : String = "//generate from /nop/auth/pages/NopAuthOpLog/NopAuthOpLog.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_8
let js_text_8 : String = "//generate from /nop/auth/pages/NopAuthPosition/NopAuthPosition.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_9
let js_text_9 : String = "//generate from /nop/auth/pages/NopAuthResource/NopAuthResource.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_10
let js_text_10 : String = "//generate from /nop/auth/pages/NopAuthRole/NopAuthRole.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_11
let js_text_11 : String = "//generate from /nop/auth/pages/NopAuthRoleDataAuth/NopAuthRoleDataAuth.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_12
let js_text_12 : String = "//generate from /nop/auth/pages/NopAuthSession/NopAuthSession.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_13
let js_text_13 : String = "//generate from /nop/auth/pages/NopAuthSite/NopAuthSite.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_14
let js_text_14 : String = "//generate from /nop/auth/pages/NopAuthTenant/NopAuthTenant.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_15
let js_text_15 : String = "//generate from /nop/auth/pages/NopAuthUser/NopAuthUser.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_16
let js_text_16 : String = "//generate from /nop/auth/pages/NopAuthUser/NopAuthUser_tenant.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_17
let js_text_17 : String = "//generate from /nop/auth/pages/NopAuthUserSubstitution/NopAuthUserSubstitution.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_18
let js_text_18 : String = "window.myVar = 1"

///|
///文本常量 js_text_19
let js_text_19 : String = "import './other.lib.js'\n" +
  "export function myAction(){\n" +
  "    alert('x')\n" +
  "}"

///|
///文本常量 js_text_20
let js_text_20 : String = "import { ajaxFetch} from '@nop/utils'\n" +
  "\n" +
  "import {myAction} from './parts/sub.lib.js'\n" +
  "\n" +
  "import { ajaxRequest} from '@nop/utils'\n" +
  "\n" +
  "import {otherAction} from '/api/other.lib.js'\n" +
  "\n" +
  "export function testAction(options, page){\n" +
  "    page.env.alert(\"xx\");\n" +
  "    myAction(options,page)\n" +
  "\n" +
  "     ajaxFetch(options,page)\n" +
  "     ajaxRequest(options,page)\n" +
  "     otherAction()\n" +
  "\n" +
  "\n" +
  "    return Promise.resolve({\n" +
  "        status: 200 ,\n" +
  "        data: {\n" +
  "            status: 0\n" +
  "        }\n" +
  "    })\n" +
  "}"

///|
///文本常量 js_text_21
let js_text_21 : String = "function test(){\n" + "}\n" + ""

///|
///文本常量 js_text_22
let js_text_22 : String = "//generate from /nop/rule/pages/NopRuleDefinition/NopRuleDefinition.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_23
let js_text_23 : String = "//generate from /nop/rule/pages/NopRuleLog/NopRuleLog.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_24
let js_text_24 : String = "//generate from /nop/rule/pages/NopRuleNode/NopRuleNode.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_25
let js_text_25 : String = "//generate from /nop/rule/pages/NopRuleRole/NopRuleRole.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_26
let js_text_26 : String = "//generate from /nop/sys/pages/NopSysClusterLeader/NopSysClusterLeader.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_27
let js_text_27 : String = "//generate from /nop/sys/pages/NopSysCodeRule/NopSysCodeRule.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_28
let js_text_28 : String = "//generate from /nop/sys/pages/NopSysDict/NopSysDict.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_29
let js_text_29 : String = "//generate from /nop/sys/pages/NopSysDictOption/NopSysDictOption.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_30
let js_text_30 : String = "//generate from /nop/sys/pages/NopSysExtField/NopSysExtField.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_31
let js_text_31 : String = "//generate from /nop/sys/pages/NopSysI18n/NopSysI18n.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_32
let js_text_32 : String = "//generate from /nop/sys/pages/NopSysLock/NopSysLock.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_33
let js_text_33 : String = "//generate from /nop/sys/pages/NopSysNoticeTemplate/NopSysNoticeTemplate.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_34
let js_text_34 : String = "//generate from /nop/sys/pages/NopSysSequence/NopSysSequence.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_35
let js_text_35 : String = "//generate from /nop/sys/pages/NopSysUserVariable/NopSysUserVariable.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_36
let js_text_36 : String = "//generate from /nop/sys/pages/NopSysVariable/NopSysVariable.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_37
let js_text_37 : String = "//generate from /nop/wf/designer/dingflow.lib.xjs\n" +
  "System.register(['react', '@nop-chaos/plugin-dingflow'], (function (exports) {\n" +
  "  'use strict';\n" +
  "  var createElement, Fragment, NodeTitleShell, NodeContent, ContentPlaceholder, NodeTitle, ConditionNodeTitle;\n" +
  "  return {\n" +
  "    setters: [module => {\n" +
  "      createElement = module.createElement;\n" +
  "      Fragment = module.Fragment;\n" +
  "    }, module => {\n" +
  "      NodeTitleShell = module.NodeTitleShell;\n" +
  "      NodeContent = module.NodeContent;\n" +
  "      ContentPlaceholder = module.ContentPlaceholder;\n" +
  "      NodeTitle = module.NodeTitle;\n" +
  "      ConditionNodeTitle = module.ConditionNodeTitle;\n" +
  "    }],\n" +
  "    execute: (function () {\n" +
  "\n" +
  "      function Node_start(props){\n" +
  "                      const {node, material, parent, index,t,editable} = props;\n" +
  "                      \n" +
  "                     return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(NodeTitleShell,\n" +
  "            {\n" +
  "              className:\"node-title start-node-title\",\n" +
  "              style:{\"backgroundColor\" : material.color},\n" +
  "            },\n" +
  "            \"\\n                    \"+node.name || t(material.label || \"\")+\"\\n                \"\n" +
  "          ),\n" +
  "          createElement(NodeContent,\n" +
  "            {\n" +
  "              className:\"content\",\n" +
  "            },\n" +
  "            [\n" +
  "              createElement(ContentPlaceholder,\n" +
  "                {\n" +
  "                  text:node.label || t(material.info),\n" +
  "                },\n" +
  "                null\n" +
  "              ),\n" +
  "              createElement(\"i\",\n" +
  "                {\n" +
  "                  className:\"fas fa-angle-right arrow\",\n" +
  "                },\n" +
  "                null\n" +
  "              ),\n" +
  "            ]\n" +
  "          ),\n" +
  "        ]\n" +
  "      )\n" +
  "                  }\n" +
  "              \n" +
  "                  function Node_end(props){\n" +
  "                      const {node, material, parent, index,t,editable} = props;\n" +
  "                      \n" +
  "                     return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"end-node-circle\",\n" +
  "            },\n" +
  "            null\n" +
  "          ),\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"end-node-text\",\n" +
  "            },\n" +
  "            t(\"finish\")\n" +
  "          ),\n" +
  "        ]\n" +
  "      )\n" +
  "                  }\n" +
  "              \n" +
  "                  function Node_approver(props){\n" +
  "                      const {node, material, parent, index,t,editable} = props;\n" +
  "                      \n" +
  "                     return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(NodeTitle,\n" +
  "            {\n" +
  "              node:node,\n" +
  "              material:material,\n" +
  "              closable:editable && material.deletable,\n" +
  "              editable:editable,\n" +
  "            },\n" +
  "            null\n" +
  "          ),\n" +
  "          createElement(NodeContent,\n" +
  "            {\n" +
  "              className:\"content\",\n" +
  "            },\n" +
  "            [\n" +
  "              createElement(ContentPlaceholder,\n" +
  "                {\n" +
  "                  text:t(material.info),\n" +
  "                },\n" +
  "                null\n" +
  "              ),\n" +
  "              createElement(\"i\",\n" +
  "                {\n" +
  "                  className:\"fas fa-angle-right arrow\",\n" +
  "                },\n" +
  "                null\n" +
  "              ),\n" +
  "            ]\n" +
  "          ),\n" +
  "        ]\n" +
  "      )\n" +
  "                  }\n" +
  "              \n" +
  "                  function Node_condition(props){\n" +
  "                      const {node, material, parent, index,t,editable} = props;\n" +
  "                      \n" +
  "                     return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(ConditionNodeTitle,\n" +
  "            {\n" +
  "              node:node,\n" +
  "              parent:parent,\n" +
  "              index:index,\n" +
  "              editable:editable,\n" +
  "            },\n" +
  "            null\n" +
  "          ),\n" +
  "          createElement(NodeContent,\n" +
  "            {\n" +
  "              className:\"content\",\n" +
  "            },\n" +
  "            [\n" +
  "              createElement(ContentPlaceholder,\n" +
  "                {\n" +
  "                  text:t(\"pleaseSetCondition\"),\n" +
  "                },\n" +
  "                null\n" +
  "              ),\n" +
  "            ]\n" +
  "          ),\n" +
  "        ]\n" +
  "      )\n" +
  "                  }\n" +
  "              \n" +
  "                  const Node_notifier = Node_approver;\n" +
  "              \n" +
  "                  const Node_audit = Node_approver;\n" +
  "              \n" +
  "\n" +
  "          const NODE_COMPONENTS = exports('default', {\n" +
  "              \n" +
  "                  \"start\": Node_start,\n" +
  "              \n" +
  "                  \"end\": Node_end,\n" +
  "              \n" +
  "                  \"approver\": Node_approver,\n" +
  "              \n" +
  "                  \"notifier\": Node_notifier,\n" +
  "              \n" +
  "                  \"audit\": Node_audit,\n" +
  "              \n" +
  "                  \"condition\": Node_condition,\n" +
  "              \n" +
  "          });\n" +
  "\n" +
  "    })\n" +
  "  };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_38
let js_text_38 : String = "//generate from /nop/wf/pages/NopWfAction/NopWfAction.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_39
let js_text_39 : String = "//generate from /nop/wf/pages/NopWfDefinition/NopWfDefinition.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_40
let js_text_40 : String = "//generate from /nop/wf/pages/NopWfDefinition/ofd-models.lib.xjs\n" +
  "System.register(['react', '@nop-chaos/nop-sdk'], (function () {\n" +
  "  'use strict';\n" +
  "  var createElement, NodeContext, registerFlowModel;\n" +
  "  return {\n" +
  "    setters: [module => {\n" +
  "      createElement = module.createElement;\n" +
  "    }, module => {\n" +
  "      NodeContext = module.NodeContext;\n" +
  "      registerFlowModel = module.registerFlowModel;\n" +
  "    }],\n" +
  "    execute: (function () {\n" +
  "\n" +
  "      function NodeComponent_start(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"start-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "      function NodeComponent_end(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"end-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "      function NodeComponent_signNode(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"other-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "      function NodeComponent_conditionNode(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"condition-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "      function NodeComponent_branchNode(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"other-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "      function NodeComponent_commonNode(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"other-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "      function NodeComponent_ccNode(){\n" +
  "          const node = useContext(NodeContext);\n" +
  "          return createElement(Fragment,\n" +
  "        null,\n" +
  "        [\n" +
  "          createElement(\"div\",\n" +
  "            {\n" +
  "              className:\"other-node\",\n" +
  "            },\n" +
  "            node.label\n" +
  "          ),\n" +
  "        ]\n" +
  "      );\n" +
  "      }\n" +
  "          \n" +
  "\n" +
  "          const registerNodes = [\n" +
  "          \n" +
  "              {\n" +
  "                type: \"start\",\n" +
  "                name: \"start\",\n" +
  "                label: \"起始步骤\",\n" +
  "                displayComponent: NodeComponent_start,\n" +
  "                \n" +
  "              },\n" +
  "          \n" +
  "              {\n" +
  "                type: \"end\",\n" +
  "                name: \"end\",\n" +
  "                label: \"结束步骤\",\n" +
  "                displayComponent: NodeComponent_end,\n" +
  "                \n" +
  "              },\n" +
  "          \n" +
  "              {\n" +
  "                type: \"common\",\n" +
  "                name: \"sign-node\",\n" +
  "                label: \"审批步骤\",\n" +
  "                displayComponent: NodeComponent_signNode,\n" +
  "                \n" +
  "              },\n" +
  "          \n" +
  "              {\n" +
  "                type: \"common\",\n" +
  "                name: \"condition-node\",\n" +
  "                label: \"条件节点\",\n" +
  "                displayComponent: NodeComponent_conditionNode,\n" +
  "                \n" +
  "              },\n" +
  "          \n" +
  "              {\n" +
  "                type: \"common\",\n" +
  "                name: \"branch-node\",\n" +
  "                label: \"分支节点\",\n" +
  "                displayComponent: NodeComponent_branchNode,\n" +
  "                conditionNodeType: \"condition-node\"\n" +
  "              },\n" +
  "          \n" +
  "              {\n" +
  "                type: \"common\",\n" +
  "                name: \"common-node\",\n" +
  "                label: \"普通步骤\",\n" +
  "                displayComponent: NodeComponent_commonNode,\n" +
  "                \n" +
  "              },\n" +
  "          \n" +
  "              {\n" +
  "                type: \"common\",\n" +
  "                name: \"cc-node\",\n" +
  "                label: \"传阅步骤\",\n" +
  "                displayComponent: NodeComponent_ccNode,\n" +
  "                \n" +
  "              },\n" +
  "          \n" +
  "          ];\n" +
  "\n" +
  "          registerFlowModel(\"oa-flow\", registerNodes);\n" +
  "\n" +
  "    })\n" +
  "  };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_41
let js_text_41 : String = "//generate from /nop/wf/pages/NopWfDefinitionAuth/NopWfDefinitionAuth.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_42
let js_text_42 : String = "//generate from /nop/wf/pages/NopWfInstance/NopWfInstance.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_43
let js_text_43 : String = "//generate from /nop/wf/pages/NopWfLog/NopWfLog.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_44
let js_text_44 : String = "//generate from /nop/wf/pages/NopWfOutput/NopWfOutput.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_45
let js_text_45 : String = "//generate from /nop/wf/pages/NopWfStatusHistory/NopWfStatusHistory.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_46
let js_text_46 : String = "//generate from /nop/wf/pages/NopWfStepInstance/NopWfStepInstance.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_47
let js_text_47 : String = "//generate from /nop/wf/pages/NopWfStepInstanceLink/NopWfStepInstanceLink.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_48
let js_text_48 : String = "//generate from /nop/wf/pages/NopWfVar/NopWfVar.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
///文本常量 js_text_49
let js_text_49 : String = "//generate from /nop/wf/pages/NopWfWork/NopWfWork.lib.xjs\n" +
  "System.register([], (function () {\n" +
  "    'use strict';\n" +
  "    return {\n" +
  "        execute: (function () {\n" +
  "\n" +
  "            // x:gen-extends用于动态生成代码\n" +
  "\n" +
  "            /* @x:gen-extends:\n" +
  "            */\n" +
  "\n" +
  "            /*\n" +
  "            // @action:name 触发这里的函数，options为ajax请求参数\n" +
  "            export function myAction(options, page,scoped){\n" +
  "                return page.env.fetcher(options)\n" +
  "            }\n" +
  "            */\n" +
  "\n" +
  "        })\n" +
  "    };\n" +
  "}));\n" +
  ""

///|
/// `asset-js` family 全量 src 文本项表（pin 顺序 = inventory 顺序）。
pub fn js_corpus_items() -> Array[JsCorpusItem] {
  [
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/DemoPage/action.js",
      rel_path: "nop/auth/pages/DemoPage/action.js",
      sha256: "f35713d4578108bb49206c03ec8aeffbd094ee3ecb263b7e49b21d4211fe044f",
      text: js_text_0,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/DemoPage/demo.lib.js",
      rel_path: "nop/auth/pages/DemoPage/demo.lib.js",
      sha256: "0cd4b7e21b45aa2738661a04fe636a52251a560c505cef7f291fa138eabec50d",
      text: js_text_1,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/DemoPage/parts/sub2.lib.js",
      rel_path: "nop/auth/pages/DemoPage/parts/sub2.lib.js",
      sha256: "73cee2ec4885eb7b7327a2215beff63480e15c73d7bee2aac61640b295981a60",
      text: js_text_2,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/DemoPage/sub.lib.js",
      rel_path: "nop/auth/pages/DemoPage/sub.lib.js",
      sha256: "b1313d76e7b76dd6a4e13f8fd6e4ffdcbb0f9aca6491c058d786e939914e603f",
      text: js_text_3,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthDept/NopAuthDept.lib.js",
      rel_path: "nop/auth/pages/NopAuthDept/NopAuthDept.lib.js",
      sha256: "fead7a0269f93e9a6fc22547790e87cd3024b6188fc6fdc44fcfd9add9e004da",
      text: js_text_4,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthExtLogin/NopAuthExtLogin.lib.js",
      rel_path: "nop/auth/pages/NopAuthExtLogin/NopAuthExtLogin.lib.js",
      sha256: "a9a284b77d29611f99ee79181366520a9488ac2dda34d4e948e49c3de0b5f038",
      text: js_text_5,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthGroup/NopAuthGroup.lib.js",
      rel_path: "nop/auth/pages/NopAuthGroup/NopAuthGroup.lib.js",
      sha256: "f4caa1c1988f2ee48fe3eaabd5fb3a3c18290472f8c00f744003318fee6e6c93",
      text: js_text_6,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthOpLog/NopAuthOpLog.lib.js",
      rel_path: "nop/auth/pages/NopAuthOpLog/NopAuthOpLog.lib.js",
      sha256: "2dce7622bcd806e8cdbd1f6286ef3550e1ad53e8319998d5764292be3c71e9c0",
      text: js_text_7,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthPosition/NopAuthPosition.lib.js",
      rel_path: "nop/auth/pages/NopAuthPosition/NopAuthPosition.lib.js",
      sha256: "6d61a0a1557804f72fb663fb382105b9f4b22ebb3ef90ee674fbbe22ded30aa4",
      text: js_text_8,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthResource/NopAuthResource.lib.js",
      rel_path: "nop/auth/pages/NopAuthResource/NopAuthResource.lib.js",
      sha256: "bcb28d6137421904107b84f9619490db406229fe664a46f2e478b8fb352778ec",
      text: js_text_9,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthRole/NopAuthRole.lib.js",
      rel_path: "nop/auth/pages/NopAuthRole/NopAuthRole.lib.js",
      sha256: "d4d78cbc26cab81be60242a03f4636124086b250bb9a7690d49f11180ad3e4a2",
      text: js_text_10,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthRoleDataAuth/NopAuthRoleDataAuth.lib.js",
      rel_path: "nop/auth/pages/NopAuthRoleDataAuth/NopAuthRoleDataAuth.lib.js",
      sha256: "9bde2ead4eee97b568e7578843905872bb7c195ea7a88581c8d37024e9461c9d",
      text: js_text_11,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthSession/NopAuthSession.lib.js",
      rel_path: "nop/auth/pages/NopAuthSession/NopAuthSession.lib.js",
      sha256: "62c5e687d4937e862451ccee04357605867a69cda0886db5a01a8770ae2f5407",
      text: js_text_12,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthSite/NopAuthSite.lib.js",
      rel_path: "nop/auth/pages/NopAuthSite/NopAuthSite.lib.js",
      sha256: "96b5e474eec68af24adf0d5990d29bf4dc58e17b056267db21ca5471d5b93d87",
      text: js_text_13,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthTenant/NopAuthTenant.lib.js",
      rel_path: "nop/auth/pages/NopAuthTenant/NopAuthTenant.lib.js",
      sha256: "b31d6f6cdcf073ddb7682928322a7b4cb65ffe7b3fbc20acf38905b3e6a2373a",
      text: js_text_14,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthUser/NopAuthUser.lib.js",
      rel_path: "nop/auth/pages/NopAuthUser/NopAuthUser.lib.js",
      sha256: "ba869837e408176cb739c2fd15c50e8949673daef5ad552a8e53250725701da0",
      text: js_text_15,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthUser/NopAuthUser_tenant.lib.js",
      rel_path: "nop/auth/pages/NopAuthUser/NopAuthUser_tenant.lib.js",
      sha256: "4041f2a2c96900069a89e1a76d565873206ca7b0e0a208f0119a5b549cd4fb62",
      text: js_text_16,
    },
    {
      path: "nop-auth/nop-auth-web/src/main/resources/_vfs/nop/auth/pages/NopAuthUserSubstitution/NopAuthUserSubstitution.lib.js",
      rel_path: "nop/auth/pages/NopAuthUserSubstitution/NopAuthUserSubstitution.lib.js",
      sha256: "eb8dc2bbfd609dcdc1a1394c30a848318bcd4ed903d8724e2b330b72da17a8fe",
      text: js_text_17,
    },
    {
      path: "nop-frontend-support/nop-js/src/test/resources/_vfs/nop/js/parts/other.lib.js",
      rel_path: "nop/js/parts/other.lib.js",
      sha256: "0a770c132f4c2c6d87b62c5a7ff7fb349aa406ccde668551bf23f4b550af301f",
      text: js_text_18,
    },
    {
      path: "nop-frontend-support/nop-js/src/test/resources/_vfs/nop/js/parts/sub.lib.js",
      rel_path: "nop/js/parts/sub.lib.js",
      sha256: "1d823e5cf563c771dcdbc691d875d6b58007db85176e95a43911aaea451b0415",
      text: js_text_19,
    },
    {
      path: "nop-frontend-support/nop-js/src/test/resources/_vfs/nop/js/test.lib.js",
      rel_path: "nop/js/test.lib.js",
      sha256: "1b4735909cf5dced362d0f27d5bb5a8d0f065845ba1ec396dc0fcd7a75d26103",
      text: js_text_20,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/pages/test.lib.js",
      rel_path: "nop/test/pages/test.lib.js",
      sha256: "6952943042944ee2d77f9abb336daedff6299032b627c6cdf3896036461be4ea",
      text: js_text_21,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleDefinition/NopRuleDefinition.lib.js",
      rel_path: "nop/rule/pages/NopRuleDefinition/NopRuleDefinition.lib.js",
      sha256: "2c74d6fcb4d9db0d4be7e1005aa12c7dd50e58d575e55335530f197737401834",
      text: js_text_22,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleLog/NopRuleLog.lib.js",
      rel_path: "nop/rule/pages/NopRuleLog/NopRuleLog.lib.js",
      sha256: "2051b5b36a5eb2bf690c68f7fd9ebffd0b2da55277a3c0f277f1b749dace254f",
      text: js_text_23,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleNode/NopRuleNode.lib.js",
      rel_path: "nop/rule/pages/NopRuleNode/NopRuleNode.lib.js",
      sha256: "0517c675bd2c8cfe2d955b06a1c01331bc1771bee313ee4dcd55258e96bfc8f4",
      text: js_text_24,
    },
    {
      path: "nop-rule/nop-rule-web/src/main/resources/_vfs/nop/rule/pages/NopRuleRole/NopRuleRole.lib.js",
      rel_path: "nop/rule/pages/NopRuleRole/NopRuleRole.lib.js",
      sha256: "4097bcb49a8b8df0281ae263b5ee6fb69cb7b05797930907ac876d5506f208ac",
      text: js_text_25,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysClusterLeader/NopSysClusterLeader.lib.js",
      rel_path: "nop/sys/pages/NopSysClusterLeader/NopSysClusterLeader.lib.js",
      sha256: "930dc1ef742abb7c715fb3a8c9b15a0616930401eb8285ca3de638bd28af3e4e",
      text: js_text_26,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysCodeRule/NopSysCodeRule.lib.js",
      rel_path: "nop/sys/pages/NopSysCodeRule/NopSysCodeRule.lib.js",
      sha256: "d48323cf4ba0a950a6cf4fe2bfceb1113cc8821e02f0fb245462874c710feb83",
      text: js_text_27,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysDict/NopSysDict.lib.js",
      rel_path: "nop/sys/pages/NopSysDict/NopSysDict.lib.js",
      sha256: "f132eea302d972b9788b35e8431ccb74a01bd2f412e16e7d636b68bb95f39daa",
      text: js_text_28,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysDictOption/NopSysDictOption.lib.js",
      rel_path: "nop/sys/pages/NopSysDictOption/NopSysDictOption.lib.js",
      sha256: "2a6e2a2bc6f228045cca3d4143726d5035d383e9d6ff9460cd000f34b2aa8bc8",
      text: js_text_29,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysExtField/NopSysExtField.lib.js",
      rel_path: "nop/sys/pages/NopSysExtField/NopSysExtField.lib.js",
      sha256: "c7ff891ea6c9521a45b8f0f9b640b3e86eaf605b0b35b722a78742f94144bf4e",
      text: js_text_30,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysI18n/NopSysI18n.lib.js",
      rel_path: "nop/sys/pages/NopSysI18n/NopSysI18n.lib.js",
      sha256: "c05bf3074c41479c87cc66291f7059cf951c410e96e472cd06fa43e95bcec0dd",
      text: js_text_31,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysLock/NopSysLock.lib.js",
      rel_path: "nop/sys/pages/NopSysLock/NopSysLock.lib.js",
      sha256: "29d2652e9f33b8d0fb6a707bd3f7e20f5f04e8d1510c30cd2f64aee074df685f",
      text: js_text_32,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysNoticeTemplate/NopSysNoticeTemplate.lib.js",
      rel_path: "nop/sys/pages/NopSysNoticeTemplate/NopSysNoticeTemplate.lib.js",
      sha256: "04b9e533c67453ae6b37edb4ed98887787d3229235e4d953b43afb1d8329cbe4",
      text: js_text_33,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysSequence/NopSysSequence.lib.js",
      rel_path: "nop/sys/pages/NopSysSequence/NopSysSequence.lib.js",
      sha256: "c4a7a806b467f4066ca8ab70a3c223d9555eb6f37c2acc711067373a080034a7",
      text: js_text_34,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysUserVariable/NopSysUserVariable.lib.js",
      rel_path: "nop/sys/pages/NopSysUserVariable/NopSysUserVariable.lib.js",
      sha256: "0100f00683d3e407dc13289448d5d582ab3a865f4dbf3e9e35a65dcb58971aaa",
      text: js_text_35,
    },
    {
      path: "nop-sys/nop-sys-web/src/main/resources/_vfs/nop/sys/pages/NopSysVariable/NopSysVariable.lib.js",
      rel_path: "nop/sys/pages/NopSysVariable/NopSysVariable.lib.js",
      sha256: "cb53402e6636f8f48c85b9d282902b73ed22e46de003b9e4cd47125d5e4615e9",
      text: js_text_36,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/designer/dingflow.lib.js",
      rel_path: "nop/wf/designer/dingflow.lib.js",
      sha256: "9f963818b6ef10c63987d6a0fea5b7d6712d80b601171ab9f8accd464ff677b5",
      text: js_text_37,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfAction/NopWfAction.lib.js",
      rel_path: "nop/wf/pages/NopWfAction/NopWfAction.lib.js",
      sha256: "d292908721b6c647517aa91de3feb7b05343c7f2815e334fd44bad7a022973e1",
      text: js_text_38,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfDefinition/NopWfDefinition.lib.js",
      rel_path: "nop/wf/pages/NopWfDefinition/NopWfDefinition.lib.js",
      sha256: "9ec72c470417ad80509af986d15398c7a933a514cf557951e883dfcf3c69d419",
      text: js_text_39,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfDefinition/ofd-models.lib.js",
      rel_path: "nop/wf/pages/NopWfDefinition/ofd-models.lib.js",
      sha256: "cae22d4b8b541b47ce56ff90dd2fa738864c752030783407555adab9904604fc",
      text: js_text_40,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfDefinitionAuth/NopWfDefinitionAuth.lib.js",
      rel_path: "nop/wf/pages/NopWfDefinitionAuth/NopWfDefinitionAuth.lib.js",
      sha256: "65f59657f4ab2efee1faf2432aefcd50d1d9408eee6bd3da72082e1790766ef3",
      text: js_text_41,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfInstance/NopWfInstance.lib.js",
      rel_path: "nop/wf/pages/NopWfInstance/NopWfInstance.lib.js",
      sha256: "e224cc4985623dc1d770a61507ed11f21e98318eb8978db79bced2bc4dd177cb",
      text: js_text_42,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfLog/NopWfLog.lib.js",
      rel_path: "nop/wf/pages/NopWfLog/NopWfLog.lib.js",
      sha256: "5fb408444af6c27507922479562caa42a6573f3714abd6d965246b0d30a4e31e",
      text: js_text_43,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfOutput/NopWfOutput.lib.js",
      rel_path: "nop/wf/pages/NopWfOutput/NopWfOutput.lib.js",
      sha256: "023ef18865e3e138ae8b4856c9f0cb3b75a301e40f82388d006f72315d89848b",
      text: js_text_44,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfStatusHistory/NopWfStatusHistory.lib.js",
      rel_path: "nop/wf/pages/NopWfStatusHistory/NopWfStatusHistory.lib.js",
      sha256: "9d34f3a776560281e7a14c4d652019fa88c3affa7f97227f439d06136843749f",
      text: js_text_45,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfStepInstance/NopWfStepInstance.lib.js",
      rel_path: "nop/wf/pages/NopWfStepInstance/NopWfStepInstance.lib.js",
      sha256: "eac9017dfeaedce98c74573d954c0d5947349ce19dcd9575c7d66dd3e1c37fe2",
      text: js_text_46,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfStepInstanceLink/NopWfStepInstanceLink.lib.js",
      rel_path: "nop/wf/pages/NopWfStepInstanceLink/NopWfStepInstanceLink.lib.js",
      sha256: "ccc54b7774fc954604fe7d5af4f0db6431a8161bcbbb173bdf3b158fe1d38eb5",
      text: js_text_47,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfVar/NopWfVar.lib.js",
      rel_path: "nop/wf/pages/NopWfVar/NopWfVar.lib.js",
      sha256: "916a7bd245ac035d4cdf4e7e619b6c01ed704b7fc86668cd59c268edd6ca5355",
      text: js_text_48,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/pages/NopWfWork/NopWfWork.lib.js",
      rel_path: "nop/wf/pages/NopWfWork/NopWfWork.lib.js",
      sha256: "9ad254cda8b4938a88021d11450b8d0e335c801484772766850790f15b7817ab",
      text: js_text_49,
    },
  ]
}

///|
/// inventory `asset-js` family 全量 item 数（total = src + build）。
pub const EXPECTED_JS_COUNT : Int32 = 97

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_JS_SRC_COUNT : Int32 = 50

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_JS_BUILD_COUNT : Int32 = 47

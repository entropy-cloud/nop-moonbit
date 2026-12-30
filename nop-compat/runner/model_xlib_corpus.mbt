/// inventory `xlib` family 全量语料（173 items = src 88 +
/// 构建副本 85（registered carrier，parity WI3 裁决口径：登记不加载）。
/// GENERATED FILE — node nop-compat/tools/gen-model-xml-corpus.mjs
/// pin 8d1d72abfed097be5f79d31a076950ad9a54b8fc；逐 item 从 nopDir live 文件原样嵌入（零抽样），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验
/// （见 model_xml_corpus_wbtest.mbt 与 check-model-hashes.mjs live-disk 守卫）。
/// MoonBit 测试面无文件系统：live-load 由生成器读取并 verbatim 嵌入
/// （本工具链无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct XlibCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 xlib_text_0
let xlib_text_0 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "\n" +
  "        <ValidateDslNode>\n" +
  "            <description>根据XDef元模型验证dslNode节点满足格式要求</description>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "            <attr name=\"removeUnknownAttrs\" stdDomain=\"boolean\" optional=\"true\">\n" +
  "                <description>是否移除dslNode节点上未知的属性</description>\n" +
  "            </attr>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.ai.coder.utils.AiCoderHelper;\n" +
  "                return AiCoderHelper.validateDslNode(xdefPath, dslNode, removeUnknownAttrs ?? true);\n" +
  "            ]]></source>\n" +
  "        </ValidateDslNode>\n" +
  "\n" +
  "        <CleanDslNode>\n" +
  "            <description>根据XDef元模型，清理dslNode节点上未知的属性</description>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "               import io.nop.ai.coder.utils.AiCoderHelper;\n" +
  "               return AiCoderHelper.cleanDslNode(xdefPath, dslNode);\n" +
  "            ]]></source>\n" +
  "        </CleanDslNode>\n" +
  "\n" +
  "        <ExtractDslNode>\n" +
  "            <description>根据XDef元模型，选择dslNode节点上部分节点和属性</description>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "               import io.nop.ai.coder.utils.AiCoderHelper;\n" +
  "               return AiCoderHelper.extractDslNode(xdefPath, dslNode);\n" +
  "            ]]></source>\n" +
  "        </ExtractDslNode>\n" +
  "\n" +
  "        <CleanAndValidateDslNode>\n" +
  "            <description>根据XDef元模型，验证dslNode节点满足格式要求，并清理dslNode节点上未知的属性</description>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "               import io.nop.ai.coder.utils.AiCoderHelper;\n" +
  "               return AiCoderHelper.cleanAndValidateDslNode(xdefPath, dslNode);\n" +
  "            ]]></source>\n" +
  "        </CleanAndValidateDslNode>\n" +
  "\n" +
  "        <MergeDslNode>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNodeA\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNodeB\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "               import io.nop.ai.coder.utils.AiCoderHelper;\n" +
  "               return AiCoderHelper.mergeDslNode(xdefPath, dslNodeA,dslNodeB);\n" +
  "            ]]></source>\n" +
  "        </MergeDslNode>\n" +
  "\n" +
  "        <SaveDslModelAsExcel>\n" +
  "            <attr name=\"impModelPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslModel\" mandatory=\"true\"/>\n" +
  "            <attr name=\"outputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.report.core.util.ExcelReportHelper;\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(outputDir, fileName);\n" +
  "\n" +
  "                ExcelReportHelper.saveXlsxObject(impModelPath, resource, dslModel);\n" +
  "            ]]></source>\n" +
  "        </SaveDslModelAsExcel>\n" +
  "\n" +
  "        <SaveDslModelAsXml>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslModel\" mandatory=\"true\"/>\n" +
  "            <attr name=\"outputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(outputDir, fileName);\n" +
  "\n" +
  "                DslModelHelper.saveDslModel(xdefPath, dslModel,resource);\n" +
  "            ]]></source>\n" +
  "        </SaveDslModelAsXml>\n" +
  "\n" +
  "        <SaveDslNode>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "            <attr name=\"outputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.ai.coder.utils.AiCoderHelper\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(outputDir, fileName);\n" +
  "\n" +
  "                AiCoderHelper.saveDslNode(xdefPath, dslNode,resource);\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </SaveDslNode>\n" +
  "\n" +
  "        <ParseDslNode>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.ai.coder.utils.AiCoderHelper;\n" +
  "                return AiCoderHelper.parseDslNode(xdefPath, dslNode);\n" +
  "            </source>\n" +
  "        </ParseDslNode>\n" +
  "\n" +
  "        <SaveDslNodeAsYaml>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslNode\" mandatory=\"true\"/>\n" +
  "            <attr name=\"outputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.ai.coder.utils.AiCoderHelper\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(outputDir, fileName);\n" +
  "\n" +
  "                AiCoderHelper.saveDslNodeAsYaml(xdefPath, dslNode,resource);\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </SaveDslNodeAsYaml>\n" +
  "\n" +
  "        <SaveDslModelAsYaml>\n" +
  "            <attr name=\"xdefPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dslModel\" mandatory=\"true\"/>\n" +
  "            <attr name=\"outputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.ai.coder.utils.AiCoderHelper\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(outputDir, fileName);\n" +
  "\n" +
  "                AiCoderHelper.saveDslModelAsYaml(dslModel,resource);\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </SaveDslModelAsYaml>\n" +
  "\n" +
  "        <LoadDslModel>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "                return DslModelHelper.loadDslModel(resource.path);\n" +
  "            </source>\n" +
  "        </LoadDslModel>\n" +
  "\n" +
  "        <LoadMarkdown>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" optional=\"true\"/>\n" +
  "            <attr name=\"tplPath\" stdDomain=\"v-path\" optional=\"true\"/>\n" +
  "            <attr name=\"loadDocumentExt\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"sectionExtTplPath\" stdDomain=\"v-path\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.markdown.utils.MarkdownTool;\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "\n" +
  "                const doc = MarkdownTool.instance().parseFromResource(resource);\n" +
  "                if(tplPath){\n" +
  "                    doc.matchTplFromPath(tplPath,true);\n" +
  "                }\n" +
  "\n" +
  "                if(loadDocumentExt){\n" +
  "                    const ext = MarkdownTool.instance().loadDocumentExt(doc);\n" +
  "                    if(sectionExtTplPath){\n" +
  "                        ext.matchTplForSection(sectionExtTplPath,true);\n" +
  "                    }\n" +
  "                    ext.mergeToDocument(doc);\n" +
  "                }\n" +
  "                return doc;\n" +
  "            ]]>\n" +
  "            </source>\n" +
  "        </LoadMarkdown>\n" +
  "\n" +
  "        <LoadOrmModel>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                import io.nop.ai.coder.orm.AiOrmModel;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "\n" +
  "                return AiOrmModel.buildFromOrmModelPath(resource.path);\n" +
  "            ]]></source>\n" +
  "        </LoadOrmModel>\n" +
  "\n" +
  "        <LoadApiModel>\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                import io.nop.ai.coder.service.AiApiModel;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "\n" +
  "                return AiApiModel.buildFromApiModelPath(resource.path);\n" +
  "            ]]></source>\n" +
  "        </LoadApiModel>\n" +
  "\n" +
  "        <IncludeText outputMode=\"text\">\n" +
  "            <attr name=\"fileName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                const resource = ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "                \u{24}out.text(resource.location(), resource.readText(null));\n" +
  "            ]]></c:script>\n" +
  "            </source>\n" +
  "        </IncludeText>\n" +
  "\n" +
  "        <RunCodeGen>\n" +
  "            <attr name=\"template\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"args\" optional=\"true\"/>\n" +
  "            <attr name=\"outputDir\" stdDomain=\"string\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.codegen.XCodeGenerator;\n" +
  "\n" +
  "                const codeGen = new XCodeGenerator(template, outputDir);\n" +
  "                codeGen.execute(\"/\", args || {}, \u{24}scope);\n" +
  "            ]]></source>\n" +
  "        </RunCodeGen>\n" +
  "\n" +
  "        <ReadFileContents>\n" +
  "            <attr name=\"filePaths\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                import io.nop.commons.util.FileHelper;\n" +
  "                import io.nop.ai.core.file.LocalFileOperator;\n" +
  "\n" +
  "                const dir = FileHelper.resolveFile(inputDir.toString());\n" +
  "                const fileOperator = new LocalFileOperator(dir);\n" +
  "                return fileOperator.readFileContents(filePaths);\n" +
  "            ]]></c:script>\n" +
  "            </source>\n" +
  "        </ReadFileContents>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_1
let xlib_text_1 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <AiActionSupport>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const aiActions =\n" +
  "                    _dsl_root.childByTag('actions').findChildren(node=>node.attrText('ai:promptName'));\n" +
  "                </c:script>\n" +
  "                <biz xpl:if=\"!aiActions.empty\">\n" +
  "                    <c:script>\n" +
  "                        import io.nop.ai.core.utils.AiGenHelper\n" +
  "                        const promptTemplateManager = inject('nopPromptTemplateManager');\n" +
  "                    </c:script>\n" +
  "                    <actions>\n" +
  "                        <c:for var=\"aiAction\" items=\"\u{24}{aiActions}\">\n" +
  "                            <c:script>\n" +
  "                                const promptName = aiAction.attrText('ai:promptName');\n" +
  "                                const prompt = promptTemplateManager.getTemplate(promptName);\n" +
  "                            </c:script>\n" +
  "                            <c:out escape=\"none\"\n" +
  "                                   value=\"\u{24}{AiGenHelper.buildBizActionFromPromptTemplate(aiAction, prompt)}\"/>\n" +
  "                        </c:for>\n" +
  "                    </actions>\n" +
  "                </biz>\n" +
  "            </source>\n" +
  "        </AiActionSupport>\n" +
  "\n" +
  "        <TaskStep-generator>\n" +
  "            <attr name=\"node\" type=\"io.nop.core.lang.xml.XNode\" implicit=\"true\"/>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const optionsNode = node.removeChildByTag('ai:chatOptions');\n" +
  "\n" +
  "                    node.tagName = 'step';\n" +
  "\n" +
  "                    const sourceNode = node.makeChild('source');\n" +
  "                    const execNode = sourceNode.makeChild('ai:Execute');\n" +
  "                    execNode.loc(location());\n" +
  "\n" +
  "                    const options = {..._dsl_root?.childByTag('ai:chatOptions')?.attrValueLocs(), ...optionsNode?.attrValueLocs()};\n" +
  "                    execNode.attrValueLocs(options);\n" +
  "\n" +
  "                    const promptPath = node.hasAttr('ai:promptPath') ? node.attrValueLoc('ai:promptPath')\n" +
  "                              : node.attrValueLoc('ai:promptName').map(promptName=> '/nop/ai/prompts/'+promptName+'.prompt.yaml');\n" +
  "\n" +
  "                    const promptTemplateManager = inject('nopPromptTemplateManager');\n" +
  "                    const prompt = promptTemplateManager.loadPromptTemplateFromPath(promptPath.asString());\n" +
  "\n" +
  "                    const inputNames = node.childrenByTag('input').map(input=> {\n" +
  "                        const inputName = input.attrText('name');\n" +
  "                        if(prompt.getInput(inputName) == null){\n" +
  "                            throw new NopScriptError(\"nop.err.ai.prompt.undefined-input\").loc(location())\n" +
  "                                 .param('inputName',inputName).param('promptPath',promptPath.asString())\n" +
  "                                 .param('allowedNames', prompt.inputNames);\n" +
  "                        }\n" +
  "                        return inputName;\n" +
  "                    });\n" +
  "\n" +
  "                    node.childrenByTag('output').forEach(output=> {\n" +
  "                        if(output.attrText('value') == null && output.childByTag('source') == null){\n" +
  "                            const outputName = output.attrText('name');\n" +
  "                            if(prompt.getOutput(outputName) == null)\n" +
  "                                throw new NopScriptError(\"nop.err.ai.prompt.undefined-output\").loc(location())\n" +
  "                                     .param('outputName',outputName).param('promptPath',promptPath.asString())\n" +
  "                                     .param('allowedNames', prompt.outputNames);\n" +
  "                        }\n" +
  "                    });\n" +
  "\n" +
  "                    execNode.setAttr('promptPath', promptPath);\n" +
  "                    execNode.setAttr('asyncExec', true);\n" +
  "                    execNode.setAttr('inputs', \"\u{24}{{\"+inputNames.join(',')+\"}}\");\n" +
  "                    execNode.setAttr('retryTimesPerRequest', node.attrValueLoc('ai:retryTimesPerRequest'));\n" +
  "                    if(node.hasAttr('ai:useResponseCache'))\n" +
  "                        execNode.setAttr('useResponseCache', node.attrValueLoc('ai:useResponseCache'));\n" +
  "\n" +
  "                    if(node.hasAttr('ai:attachments'))\n" +
  "                        execNode.setAttr('attachments', node.attrValueLoc('ai:attachments'));\n" +
  "\n" +
  "                    if(node.hasAttr('ai:cancelToken')){\n" +
  "                        execNode.setAttr('cancelToken', node.attrValueLoc('ai:cancelToken'));\n" +
  "                    }else{\n" +
  "                        execNode.setAttr('cancelToken',\"\u{24}{taskRt}\");\n" +
  "                    }\n" +
  "                    execNode.setAttr('xpl:lib', '/nop/ai/xlib/ai.xlib');\n" +
  "                    execNode.setAttr('xpl:return', 'chatResponsePromise');\n" +
  "                    sourceNode.appendScript(location(), 'return chatResponsePromise.thenApply(res=> taskStepRt.RETURN(res.validate().outputs));');\n" +
  "\n" +
  "                    return node;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </TaskStep-generator>\n" +
  "\n" +
  "        <Execute>\n" +
  "            <attr name=\"promptName\" stdDomain=\"string\" optional=\"true\">\n" +
  "                <description>\n" +
  "                    如果没有设置promptPath，则可以根据promptName构造。\n" +
  "                    promptPath='/nop/ai/prompts/'+promptName+'.prompt.yaml'\n" +
  "                </description>\n" +
  "            </attr>\n" +
  "            <attr name=\"promptPath\" stdDomain=\"v-path\" optional=\"true\"/>\n" +
  "            <attr name=\"useResponseCache\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <attr name=\"provider\" stdDomain=\"string\" mandatory=\"true\"/>\n" +
  "            <attr name=\"model\" stdDomain=\"string\" mandatory=\"true\"/>\n" +
  "            <attr name=\"seed\" stdDomain=\"string\" optional=\"true\"/>\n" +
  "            <attr name=\"sessionId\" stdDomain=\"string\" optional=\"true\"/>\n" +
  "            <attr name=\"temperature\" stdDomain=\"float\" optional=\"true\"/>\n" +
  "            <attr name=\"topP\" stdDomain=\"float\" optional=\"true\"/>\n" +
  "            <attr name=\"topK\" stdDomain=\"int\" optional=\"true\"/>\n" +
  "            <attr name=\"maxTokens\" stdDomain=\"int\" optional=\"true\"/>\n" +
  "            <attr name=\"contextLength\" stdDomain=\"int\" optional=\"true\"/>\n" +
  "            <attr name=\"frequencyPenalty\" stdDomain=\"float\" optional=\"true\"/>\n" +
  "            <attr name=\"stop\" stdDomain=\"csv-list\" optional=\"true\"/>\n" +
  "            <attr name=\"requestTimeout\" stdDomain=\"long\" optional=\"true\"/>\n" +
  "            <attr name=\"stream\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"enableThinking\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"responseFormat\" stdDomain=\"string\" optional=\"true\"/>\n" +
  "            <attr name=\"workMode\" optional=\"true\"/>\n" +
  "\n" +
  "            <attr name=\"asyncExec\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"retryTimesPerRequest\" stdDomain=\"int\" optional=\"true\"/>\n" +
  "            <attr name=\"inputs\" type=\"Map\" optional=\"true\"/>\n" +
  "            <attr name=\"attachments\" optional=\"true\"/>\n" +
  "            <attr name=\"cancelToken\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.ai.core.command.AiCommand;\n" +
  "\n" +
  "                let chatOptions = {\n" +
  "                    provider, model, sessionId, temperature, topP, topK, maxTokens, responseFormat,\n" +
  "                    stop, requestTimeout, stream, frequencyPenalty, enableThinking\n" +
  "                };\n" +
  "\n" +
  "                const cmd = AiCommand.create();\n" +
  "                cmd.workMode(workMode);\n" +
  "                cmd.chatOptions(chatOptions).useResponseCache(useResponseCache);\n" +
  "                cmd.attachments(attachments);\n" +
  "\n" +
  "                if(promptName != null){\n" +
  "                    \u{24}.checkArgument(!promptName.startsWith('/') and !promptName.endsWith('.yaml'),\"invalid promptName\")\n" +
  "                }\n" +
  "                const fullPath = promptPath ||  \"/nop/ai/prompts/\" + promptName + \".prompt.yaml\";\n" +
  "                \u{24}.notEmpty(fullPath,\"promptPath\");\n" +
  "                cmd.promptPath(fullPath);\n" +
  "\n" +
  "                if(retryTimesPerRequest >= 0)\n" +
  "                    cmd.retryTimesPerRequest(retryTimesPerRequest);\n" +
  "\n" +
  "                return asyncExec ? cmd.executeAsync(inputs, cancelToken,\u{24}scope) : cmd.execute(inputs,cancelToken,\u{24}scope);\n" +
  "            ]]></source>\n" +
  "        </Execute>\n" +
  "\n" +
  "        <IncludeXDefForAi>\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.ai.core.xdef.AiXDefHelper;\n" +
  "\n" +
  "                    const xml = AiXDefHelper.loadXDefForAi(path).xml();\n" +
  "                    return xml;\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </IncludeXDefForAi>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_2
let xlib_text_2 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <PreParseFileModel>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.record.util.RecordModelParseHelper;\n" +
  "\n" +
  "                _dsl_root.children.removeIf(node=>{\n" +
  "                  if(!node.tagName.equals('record:file-model'))\n" +
  "                    return false;\n" +
  "\n" +
  "                  const name = node.attrText('name') || 'RecordFileMeta';\n" +
  "                  node.tagName = 'file';\n" +
  "                  node.removeAttr('name');\n" +
  "                  node.setAttrIfAbsent('x:schema', '/nop/schema/record/record-file.xdef');\n" +
  "                  node.setAttr('xmlns:x', '/nop/schema/xdsl.xdef');\n" +
  "\n" +
  "                  const model = RecordModelParseHelper.parseRecordFileMetaFromNode(node);\n" +
  "                  assign(name, model);\n" +
  "\n" +
  "                  return true;\n" +
  "                });\n" +
  "\n" +
  "                _dsl_root.forEachNode(node=>{\n" +
  "                   if(node.tagName == 'file-reader'){\n" +
  "                      const fileModel = node.attrText('record:file-model');\n" +
  "                      if(fileModel){\n" +
  "                         node.removeAttr('record:file-model');\n" +
  "                         node.makeChild('newRecordInputProvider')\n" +
  "                             .appendBodyXml(location(),'<batch-record:BuildRecordInputProviderFromFileModel fileModel=\"#{'\n" +
  "                                            +fileModel+'}\" xpl:lib=\"/nop/batch/xlib/batch-record.xlib\" />');\n" +
  "                      }\n" +
  "                   }else if(node.tagName == 'file-writer'){\n" +
  "                      const fileModel = node.attrText('record:file-model');\n" +
  "                      if(fileModel){\n" +
  "                         node.removeAttr('record:file-model');\n" +
  "                         node.makeChild('newRecordOutputProvider')\n" +
  "                             .appendBodyXml(location(),'<batch-record:BuildRecordOutputProviderFromFileModel fileModel=\"#{'\n" +
  "                                            +fileModel+'}\" xpl:lib=\"/nop/batch/xlib/batch-record.xlib\" />');\n" +
  "                      }\n" +
  "                   }\n" +
  "                })\n" +
  "            ]]></source>\n" +
  "        </PreParseFileModel>\n" +
  "\n" +
  "        <PostExtendsForTaskFlow>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\" />\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                _dsl_root.forEachNode(node=>{\n" +
  "                   if(node.tagName == 'processor' && node.attrText('task:taskModelPath')){\n" +
  "                      const modelPath = node.attrVPath('task:taskModelPath');\n" +
  "                      node.makeChild('source')\n" +
  "                         .appendBodyXml('<task:Execute taskModelPath=\"'+modelPath\n" +
  "                               +'\" inputs=\"\u{24}{{item,consume,batchChunkCtx}}\" xpl:lib=\"/nop/task/xlib/task.xlib\"/>');\n" +
  "                   }\n" +
  "                });\n" +
  "            ]]></source>\n" +
  "        </PostExtendsForTaskFlow>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_3
let xlib_text_3 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <BuildRecordInputProviderFromFileModel>\n" +
  "            <attr name=\"fileModel\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.record.resource.ModelBasedResourceRecordIO;\n" +
  "                return ModelBasedResourceRecordIO.fromFileModel(fileModel);\n" +
  "            </source>\n" +
  "        </BuildRecordInputProviderFromFileModel>\n" +
  "\n" +
  "        <BuildRecordOutputProviderFromFileModel x:prototype=\"BuildRecordInputProviderFromFileModel\"/>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_4
let xlib_text_4 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <!--\n" +
  "        通过名为task的slot传入批处理模型配置，然后执行宏标签函数，在编译器将其解析构造出IBatchTaskBuilder对象，然后传递到运行期。\n" +
  "        然后在运行期通过IBatchTaskBuilder.buildTask函数创建出IBatchTask并执行。\n" +
  "        -->\n" +
  "        <Execute ignoreUnknownAttrs=\"true\" macro=\"true\">\n" +
  "            <!--runtime标识是运行期存在的变量。这个属性仅当标签是宏标签的时候起作用-->\n" +
  "            <attr name=\"flowId\" runtime=\"true\" optional=\"true\"/>\n" +
  "            <attr name=\"flowStepId\" runtime=\"true\" optional=\"true\"/>\n" +
  "            <attr name=\"partitionRange\" runtime=\"true\" optional=\"true\"/>\n" +
  "            <attr name=\"params\" runtime=\"true\" optional=\"true\"/>\n" +
  "            <attr name=\"asyncExec\" runtime=\"true\" type=\"Boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <!-- slotType=node表示保持XNode节点内容传入到source段中。如果不设置这个属性，则会编译后传入 -->\n" +
  "            <slot name=\"task\" slotType=\"node\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                利用宏标签机制将XNode按照BatchTask模型解析，并转化为对BatchTask的调用。\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                   const node = slot_task.cloneInstance();\n" +
  "                   node.setAttrIfAbsent('x:schema','/nop/schema/task/batch.xdef');\n" +
  "                   node.setAttr('xmlns:x','/nop/schema/xdsl.xdef');\n" +
  "                   node.tagName = 'batch';\n" +
  "                   node.makeChild('x:config').appendBodyXml(`<c:import from=\"/nop/batch/xlib/batch.xlib\" />`);\n" +
  "\n" +
  "                   const batchTaskManager = inject('nopBatchTaskManager')\n" +
  "                   const batchTask = batchTaskManager.newBatchTaskFromModel(node,\u{24}beanProvider,\u{24}scope);\n" +
  "                    // 得到<c:script>对应的抽象语法树\n" +
  "                    let ast = xpl `\n" +
  "                         <c:ast>\n" +
  "                            <c:script>\n" +
  "                               const batchTaskManager = inject('nopBatchTaskManager');\n" +
  "                               const batchTaskContext = batchTaskManager.newBatchTaskContext(svcCtx,\u{24}scope);\n" +
  "                               const taskStepRt = get('taskStepRt');\n" +
  "                               batchTaskContext.setFlowId(taskStepRt?.taskInstanceId);\n" +
  "                               batchTaskContext.setFlowStepId(taskStepRt?.stepInstanceId);\n" +
  "                               batchTaskContext.setPartitionRange(partitionRange);\n" +
  "                               batchTaskContext.setParams(params);\n" +
  "                               if(asyncExec){\n" +
  "                                  return batchTask.executeAsync(batchTaskContext);\n" +
  "                               }else{\n" +
  "                                  return batchTask.execute(batchTaskContext);\n" +
  "                               }\n" +
  "                            </c:script>\n" +
  "                         </c:ast>\n" +
  "                     `\n" +
  "                    // 将抽象语法树中的标识名称替换为编译期解析得到的模型对象。这样在运行期就不需要动态加载模型并解析\n" +
  "                    return ast.replaceIdentifier(\"batchTask\",batchTask);\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "            </source>\n" +
  "        </Execute>\n" +
  "\n" +
  "        <Consume>\n" +
  "            <attr name=\"item\" mandatory=\"true\"/>\n" +
  "            <attr name=\"consume\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                consume(item);\n" +
  "            </source>\n" +
  "        </Consume>\n" +
  "\n" +
  "        <MapFields>\n" +
  "            <attr name=\"mapping\" type=\"Map\" mandatory=\"true\"/>\n" +
  "            <attr name=\"item\" mandatory=\"true\" implicit=\"true\"/>\n" +
  "            <attr name=\"consume\" mandatory=\"true\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                consume(_.mapFields(item,mapping));\n" +
  "            </source>\n" +
  "        </MapFields>\n" +
  "\n" +
  "        <ImportFromExcelLoader>\n" +
  "            <attr name=\"impModelPath\" stdDomain=\"v-path\" />\n" +
  "            <attr name=\"filePath\" stdDomain=\"v-path\" />\n" +
  "\n" +
  "            <attr name=\"resultVar\" optional=\"true\" />\n" +
  "\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "              import io.nop.ooxml.xlsx.util.ExcelHelper;\n" +
  "              import io.nop.core.resource.VirtualFileSystem;\n" +
  "\n" +
  "              const resource = VirtualFileSystem.instance().getResource(filePath);\n" +
  "              const entity = ExcelHelper.loadXlsxObject(impModelPath,resource);\n" +
  "              let list = entity;\n" +
  "              if(resultVar)\n" +
  "                  list = entity[resultVar];\n" +
  "              return list;\n" +
  "            ]]></source>\n" +
  "        </ImportFromExcelLoader>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_5
let xlib_text_5 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <invoke>\n" +
  "            <attr name=\"serviceName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"serviceMethod\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"confirmMethod\" type=\"String\" optional=\"true\" />\n" +
  "            <attr name=\"cancelMethod\" type=\"String\" optional=\"true\" />\n" +
  "            <attr name=\"data\" optional=\"true\"/>\n" +
  "            <attr name=\"headers\" type=\"Map\" optional=\"true\"/>\n" +
  "            <attr name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                  stdDomain=\"field-selection\" optional=\"true\"/>\n" +
  "            <attr name=\"cancelToken\" type=\"io.nop.api.core.util.ICancelToken\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const rpcInvoker = inject('nopRpcServiceInvoker');\n" +
  "                    const request = ApiRequest.build(data).withHeaders(headers).withSelection(selection);\n" +
  "                    if(confirmMethod)\n" +
  "                       request.setHeader('nop-tcc-confirm',confirmMethod);\n" +
  "                    if(cancelMethod)\n" +
  "                       request.setHeader('nop-tcc-cancel', cancelMethod)\n" +
  "\n" +
  "                    return rpcInvoker.invokeAsync(serviceName, serviceMethod,request, cancelToken);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </invoke>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_6
let xlib_text_6 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <GenComponents outputMode=\"text\">\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-gen/impl_GenComponents.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenComponents>\n" +
  "\n" +
  "        <GenFlowEditorSchema outputMode=\"text\">\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\"/>\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-gen/impl_GenFlowEditorSchema.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenFlowEditorSchema>\n" +
  "\n" +
  "        <GenFlowEditorPage outputMode=\"xjson\">\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\"/>\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-gen/impl_GenFlowEditorPage.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenFlowEditorPage>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_7
let xlib_text_7 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:thisLib=\"thisLib\" xmlns:c=\"c\" xmlns:j=\"j\" xmlns:xpl=\"xpl\">\n" +
  "    <tags>\n" +
  "        <InvokeCommand>\n" +
  "            <description>调用插件命令</description>\n" +
  "\n" +
  "            <attr name=\"pluginId\" type=\"String\" />\n" +
  "            <attr name=\"command\" type=\"String\" />\n" +
  "            <attr name=\"args\" type=\"Map\" optional=\"true\" />\n" +
  "            <attr name=\"fieldSelection\" type=\"String\" optional=\"true\" />\n" +
  "            <attr name=\"cancelToken\" type=\"io.nop.plugin.api.IPluginCancelToken\" optional=\"true\" />\n" +
  "            <attr name=\"asyncExec\" type=\"Boolean\" optional=\"true\" />\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const pluginManager = inject(\"nopPluginManager\");\n" +
  "                const plugin = pluginManager.loadPlugin(pluginId);\n" +
  "                return asyncExec ?\n" +
  "                        plugin.invokeCommandAsync(command, args, fieldSelection, cancelToken) :\n" +
  "                            plugin.invokeCommand(command, args, fieldSelection, cancelToken);\n" +
  "            ]]></source>\n" +
  "        </InvokeCommand>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_8
let xlib_text_8 : String = "<lib x:extends=\"super\" x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:xdsl=\"xdsl\" xmlns:xpl=\"xpl\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <DefaultMetaGenExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <xdsl:config xpl:ignoreTag=\"true\">\n" +
  "                        <c:import from=\"/nop/core/xlib/filter.xlib\"/>\n" +
  "                    </xdsl:config>\n" +
  "                </meta>\n" +
  "                <thisLib:DisablePropSortable/>\n" +
  "            </source>\n" +
  "        </DefaultMetaGenExtends>\n" +
  "\n" +
  "        <DisablePropSortable outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    _dsl_root.childByTag(\"props\").forEachChild(prop => {\n" +
  "                        prop.setAttr('sortable',false);\n" +
  "                        logInfo(\"prop sortable2 {},{}\", prop.getAttr('name'), prop.getAttr('sortable'));\n" +
  "                    })\n" +
  "                ]]>\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DisablePropSortable>\n" +
  "    </tags>\n" +
  "\n" +
  "</lib>"

///|
///文本常量 xlib_text_9
let xlib_text_9 : String = "<lib xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\"\n" +
  "     x:schema=\"/nop/schema/xlib.xdef\"\n" +
  ">\n" +
  "    <tags>\n" +
  "        <NewGet x:prototype=\"Get\"/>\n" +
  "        <Get>\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.commons.util.StringHelper;\n" +
  "\n" +
  "                StringHelper.escapeXml('abc');\n" +
  "            </source>\n" +
  "        </Get>\n" +
  "\n" +
  "        <Query>\n" +
  "            <source>\n" +
  "                <thisLib:Get path=\"/test/reference/default.xform\"/>\n" +
  "                <thisLib:DoFindByMdxQuery queryBuilder=\"\" method=\"post\"/>\n" +
  "            </source>\n" +
  "        </Query>\n" +
  "\n" +
  "        <DoFindByMdxQuery displayName=\"Find by MDX Query\">\n" +
  "            <attr name=\"disabled\" type=\"Boolean\" stdDomain=\"boolean\"/>\n" +
  "            <attr name=\"method\" type=\"String\"/>\n" +
  "            <attr name=\"queryBuilder\" displayName=\"Query Builder\">\n" +
  "                <description>This is description for queryBuilder</description>\n" +
  "            </attr>\n" +
  "            <attr name=\"rowType\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>This is description for DoFindByMdxQuery</description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.model.query.QueryBeanHelper;\n" +
  "                    import io.nop.idea.plugin.utils.PsiClassHelper;\n" +
  "\n" +
  "                    const queryNode = queryBuilder();\n" +
  "                    const query = QueryBeanHelper.buildQueryBeanFromTreeBean(queryNode);\n" +
  "                    const ormTemplate = inject('nopOrmTemplate');\n" +
  "                    const mapper = ormTemplate.getRowMapper(rowType,false);\n" +
  "                    const scanner = new io.nop.commons.text.tokenizer.TextScanner();\n" +
  "                    const c = new java.lang.StringBuffer();\n" +
  "                    const s = \"abc\".startsWith(\"a\");\n" +
  "                    const fn = (a: any, b: string) => a + b;\n" +
  "                    fn(1, 2);\n" +
  "                    Integer.valueOf;\n" +
  "                    Integer.valueOf('a');\n" +
  "                    PsiClassHelper.findClass();\n" +
  "                    scanner.col;\n" +
  "\n" +
  "                    while (true) {\n" +
  "                        let a = 's' instanceof string;\n" +
  "                        let b = #{'ab'};\n" +
  "                        break;\n" +
  "                    }\n" +
  "                    try {\n" +
  "                        for (let i = 0; i < 10; i++) {\n" +
  "                            const a = new A();\n" +
  "                            if (typeof a == 'boolean') {\n" +
  "                                continue;\n" +
  "                            }\n" +
  "                        }\n" +
  "                    } catch(e) {\n" +
  "                        throw e;\n" +
  "                    } finally {}\n" +
  "\n" +
  "                    // alskdfjlaksdf\n" +
  "                    /** asdfasdf */\n" +
  "                    let a = 12.3 + 0x234d + 0b101 + 123L + 'ab'; a.b?.c;\n" +
  "                    let b = ```\n" +
  "                    abcd efg\n" +
  "                    ```;\n" +
  "                    const ret = thisObj.invoke('doDeleteByQuery', {\n" +
  "                        query, authObjName, refNamesToCheck,\n" +
  "                        prepareQuery: (qry, ctx) => {\n" +
  "                            if (filter) {\n" +
  "                                query.addFilter(filter(query,svcCtx));\n" +
  "                            }\n" +
  "\n" +
  "                            if (orderBy) {\n" +
  "                                query.addOrderByNode(orderBy(svcCtx));\n" +
  "                            }\n" +
  "\n" +
  "                            if (prepareQuery != null) {\n" +
  "                                prepareQuery(query, svcCtx);\n" +
  "                            }\n" +
  "                        },\n" +
  "                        prepareDelete: (entity, ctx) => {\n" +
  "                           if (prepareDelete) {\n" +
  "                              prepareDelete(entity, svcCtx);\n" +
  "                           }\n" +
  "                        }\n" +
  "                    }, null, svcCtx);\n" +
  "\n" +
  "                    if (method == 'findListByQuery') {\n" +
  "                        return ormTemplate.findListByQuery(query,mapper);\n" +
  "                    }\n" +
  "                    return ormTemplate.findFirstByQuery(query, mapper);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DoFindByMdxQuery>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_10
let xlib_text_10 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <GenFromModules outputMode=\"node\">\n" +
  "            <attr name=\"excludeModuleNames\" optional=\"true\" stdDomain=\"csv-set\" displayName=\"排除的模块列表\">\n" +
  "            </attr>\n" +
  "\n" +
  "            <description>\n" +
  "                收集所有模块中的数据权限配置文件，自动引入。可以通过配置排除一些模块，忽略这些模块中的数据权限配置文件\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.module.ModuleManager;\n" +
  "                    import io.nop.core.resource.VirtualFileSystem;\n" +
  "\n" +
  "                    const moduleAuthFiles = [];\n" +
  "                    ModuleManager.instance().enabledModules.forEach(module=>{\n" +
  "                        const moduleId = module.moduleId\n" +
  "                        const moduleName = module.moduleName\n" +
  "                        if(!excludeModuleNames?.contains(moduleName)){\n" +
  "                            const path = '/' + moduleId + '/auth/' + moduleName + '.data-auth.xml';\n" +
  "                            const resource = VirtualFileSystem.instance().getResource(path);\n" +
  "                            if(resource.exists())\n" +
  "                              moduleAuthFiles.push(path)\n" +
  "                        }\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "                <data-auth xdsl:extends=\"\u{24}{_.join(moduleAuthFiles,',')}\"/>\n" +
  "            </source>\n" +
  "        </GenFromModules>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_11
let xlib_text_11 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdsl=\"xdsl\" xmlns:xpl=\"xpl\" xmlns:c=\"c\" xmlns:ui=\"ui\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <DefaultMetaPostExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    logInfo(\"DefaultM2222___{}\", _dsl_root)\n" +
  "                </c:script>\n" +
  "                <thisLib:GenDictLabelFields/>\n" +
  "            </source>\n" +
  "        </DefaultMetaPostExtends>\n" +
  "\n" +
  "\n" +
  "        <GenDictLabelFields outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                        let name = prop.attrText('name');\n" +
  "                        if(name.endsWith(\"_label\"))\n" +
  "                            continue;\n" +
  "\n" +
  "                        let dict = prop.childAttr('schema','dict');\n" +
  "                        if(!dict)\n" +
  "                            continue;\n" +
  "                    ]]></c:script>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{name}\" graphql:labelProp=\"\u{24}{name}_label\"\n" +
  "                                  xpl:if=\"!prop.hasAttr('graphql:labelProp')\">\n" +
  "                            </prop>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{name}_label\" displayName=\"\u{24}{prop.getAttr('displayName')}\" internal=\"true\"\n" +
  "                                  graphql:dictName=\"\u{24}{dict}\" graphql:dictValueProp=\"\u{24}{name}\">\n" +
  "                                <schema type=\"String\"/>\n" +
  "                            </prop>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenDictLabelFields>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_12
let xlib_text_12 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <TreeTableSupport outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <imp>\n" +
  "                    <sheets>\n" +
  "                        <c:for var=\"sheetNode\" items=\"\u{24}{_dsl_root.childByTag('sheets').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                                if(!sheetNode.attrText('imp:treeChildrenProp')\n" +
  "                                    or !sheetNode.attrText('imp:treeLevelProp'))\n" +
  "                                   continue;\n" +
  "                            ]]></c:script>\n" +
  "                            <sheet name=\"\u{24}{sheetNode.getAttr('name')}\">\n" +
  "                                <afterParse x:override=\"append\">\n" +
  "                                    import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "\n" +
  "                                    ImportDataHelper.normalizeTree(rootRecord.\u{24}{sheetNode.getAttr('field')},\n" +
  "                                          \"\u{24}{sheetNode.getAttr('imp:treeChildrenProp')}\",\"\u{24}{sheetNode.getAttr('imp:treeLevelProp')}\",\"\u{24}{sheetNode.getAttr('imp:treeChildKeyProp')}\");\n" +
  "                                </afterParse>\n" +
  "\n" +
  "                                <xpt:beforeExpand xpl:ignoreTag=\"true\">\n" +
  "                                    import io.nop.excel.imp.util.ImportDataHelper;\n" +
  "                                    entity.entities = ImportDataHelper.flattenTree(entity.entities, \"\u{24}{sheetNode.getAttr('imp:treeChildrenProp')}\",false);\n" +
  "                                </xpt:beforeExpand>\n" +
  "                            </sheet>\n" +
  "                        </c:for>\n" +
  "                    </sheets>\n" +
  "                </imp>\n" +
  "            </source>\n" +
  "        </TreeTableSupport>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_13
let xlib_text_13 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <Drawing outputMode=\"xml\">\n" +
  "            <attr name=\"resource\"/>\n" +
  "\n" +
  "            <attr name=\"ofcPkg\" implicit=\"true\">\n" +
  "                <description>\n" +
  "                    正在生成的word文件对象，类型为OfficePackage\"\n" +
  "                </description>\n" +
  "            </attr>\n" +
  "\n" +
  "            <slot name=\"default\">\n" +
  "                <arg name=\"rel\" implicit=\"true\">\n" +
  "                    <description>生成的图片文件的关联对象，OfficeRelationship类型</description>\n" +
  "                </arg>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:if test=\"\u{24}{resource.exists()}\">\n" +
  "                    <c:script>\n" +
  "                        let rel = ofcPkg.addImage(resource);\n" +
  "                    </c:script>\n" +
  "\n" +
  "                    <w:drawing xpl:disableNs=\"w\">\n" +
  "                        <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{rel}\"/>\n" +
  "                    </w:drawing>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </Drawing>\n" +
  "\n" +
  "        <r-br outputMode=\"xml\">\n" +
  "            <attr name=\"value\"/>\n" +
  "            <slot name=\"rPr\" slotType=\"node\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const list = value?.toString().\u{24}split('\\n');\n" +
  "                    const node = slot_rPr?.cloneInstance();\n" +
  "                    node?.setTagName('w:rPr');\n" +
  "                </c:script>\n" +
  "                <c:for var=\"item\" items=\"\u{24}{list}\" index=\"index\" xpl:allowUnknownTag=\"true\">\n" +
  "                    <c:if test=\"\u{24}{index > 0}\">\n" +
  "                        <w:br/>\n" +
  "                    </c:if>\n" +
  "                    <w:r>\n" +
  "                        <c:out escape=\"none\" value=\"\u{24}{node?.xml()}\"/>\n" +
  "                        <w:t>\u{24}{item}</w:t>\n" +
  "                    </w:r>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </r-br>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_14
let xlib_text_14 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <diagrams>\n" +
  "            <attr name=\"model\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "\n" +
  "            </source>\n" +
  "        </diagrams>\n" +
  "\n" +
  "        <for-each-table outputMode=\"xml\">\n" +
  "            <attr name=\"model\" implicit=\"true\"/>\n" +
  "            <slot name=\"default\">\n" +
  "                <arg name=\"table\"/>\n" +
  "                <arg name=\"index\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"table\" items=\"\u{24}{model.entities}\" index=\"index\">\n" +
  "                    <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{table,index}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </for-each-table>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_15
let xlib_text_15 : String = "<!--\n" +
  "OA Flow Designer Generator\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <GenerateBase x:abstract=\"true\">\n" +
  "            <attr name=\"codeGenModel\" optional=\"true\"/>\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\" optional=\"true\" />\n" +
  "            <attr name=\"designerId\" optional=\"true\" defaultValue=\"designer\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "                    codeGenModel = codeGenModel || ResourceComponentManager.instance().loadComponentModel(modelPath)\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </GenerateBase>\n" +
  "\n" +
  "        <GenerateJs outputMode=\"xjson\" x:prototype=\"GenerateBase\">\n" +
  "            <source x:prototype-override=\"append\">\n" +
  "                <c:include src=\"ofd-gen/impl_GenerateJs.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenerateJs>\n" +
  "\n" +
  "        <GenerateSchema outputMode=\"xjson\" x:prototype=\"GenerateBase\">\n" +
  "            <source x:prototype-override=\"append\">\n" +
  "                <c:include src=\"ofd-gen/impl_GenerateSchema.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenerateSchema>\n" +
  "\n" +
  "        <GenerateCss outputMode=\"text\" x:prototype=\"GenerateBase\">\n" +
  "            <source x:prototype-override=\"append\">\n" +
  "                <c:include src=\"ofd-gen/impl_GenerateCss.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenerateCss>\n" +
  "\n" +
  "        <GenerateForm outputMode=\"xjson\">\n" +
  "            <attr name=\"codeGenModel\"/>\n" +
  "            <attr name=\"formModel\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"ofd-gen/impl_GenerateForm.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenerateForm>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_16
let xlib_text_16 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:thisLib=\"thisLib\" xmlns:c=\"c\" xmlns:j=\"j\" xmlns:xpl=\"xpl\">\n" +
  "    <tags>\n" +
  "        <DefaultGenExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <thisLib:GenJsonResultPage/>\n" +
  "            </source>\n" +
  "        </DefaultGenExtends>\n" +
  "\n" +
  "        <GenJsonResultPage outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <view>\n" +
  "                    <forms>\n" +
  "                        <form id=\"json-result\" size=\"md\">\n" +
  "                            <layout>\n" +
  "                                __result\n" +
  "                            </layout>\n" +
  "                            <cells>\n" +
  "                                <cell id=\"__result\">\n" +
  "                                    <gen-control>\n" +
  "                                        <code language=\"json\"/>\n" +
  "                                    </gen-control>\n" +
  "                                </cell>\n" +
  "                            </cells>\n" +
  "                        </form>\n" +
  "                    </forms>\n" +
  "\n" +
  "                    <pages>\n" +
  "                        <simple name=\"json-result\" form=\"json-result\" title=\"服务返回结果\"/>\n" +
  "                    </pages>\n" +
  "                </view>\n" +
  "            </source>\n" +
  "        </GenJsonResultPage>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_17
let xlib_text_17 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "控件名格式为 {mode}-{type}\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "\n" +
  "        <edit-tree-parent outputMode=\"xjson\">\n" +
  "            <description>选择树形结构的父节点。要求meta文件中配置tree相关的属性</description>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"objMeta\" mandatory=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    function filter_cond(){\n" +
  "                        if(objMeta.tree.levelProp and objMeta.tree.rootLevelValue != null)\n" +
  "                            return 'filter_' + objMeta.tree.levelProp + '=' + (objMeta.tree.rootLevelValue );\n" +
  "                        return 'filter_' + objMeta.tree.parentProp + '=' + (objMeta.tree.rootParentValue ?? '__null');\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "                <!--\n" +
  "                支持五级菜单\n" +
  "                -->\n" +
  "                <tree-select clearable=\"@:true\">\n" +
  "                    <source>\n" +
  "                        <!--\n" +
  "                        Amis并不允许url中包含空格和回车。Nop平台为了简化代码编写，在后台通过WebPageHelper.fixPage函数进行了规范化处理\n" +
  "                        -->\n" +
  "                        <url>@query:\u{24}{bizObjName}__findList/value:id,label:\u{24}{objMeta.displayProp || 'id'},\n" +
  "                            \u{24}{objMeta.tree.childrenProp} @TreeChildren(max:5)?\u{24}{filter_cond()}\n" +
  "                        </url>\n" +
  "                    </source>\n" +
  "                </tree-select>\n" +
  "            </source>\n" +
  "        </edit-tree-parent>\n" +
  "\n" +
  "        <edit-double>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'native-number',\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue :null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-double>\n" +
  "\n" +
  "        <edit-decimal>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add'||editMode == 'list-edit') ? propMeta?.defaultValue :null),\n" +
  "                    precision: propMeta?.schema?.scale ?? 5\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-decimal>\n" +
  "\n" +
  "        <edit-short>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    validations: \"isInt\",\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue:null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-short>\n" +
  "\n" +
  "        <edit-byte>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    validations: \"isInt\",\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue:null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-byte>\n" +
  "\n" +
  "        <edit-int>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    validations: \"isInt\",\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-int>\n" +
  "\n" +
  "        <edit-long>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    validations: \"isInt\",\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-long>\n" +
  "\n" +
  "        <edit-email>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isEmail:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-email>\n" +
  "\n" +
  "        <edit-url>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isUrl: true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-url>\n" +
  "\n" +
  "        <edit-ascii>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isAlpha: true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? (editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null,\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-ascii>\n" +
  "\n" +
  "        <edit-asciiNum>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isAlphanumeric:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-asciiNum>\n" +
  "\n" +
  "        <edit-path>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isUrlPath:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? (editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null,\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-path>\n" +
  "\n" +
  "        <edit-phone>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isPhoneNumber:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-phone>\n" +
  "\n" +
  "        <edit-telephone>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isTelPhoneNumber:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-telephone>\n" +
  "\n" +
  "        <edit-date>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-date',\n" +
  "                    format:\"YYYY-MM-DD\",\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-date>\n" +
  "\n" +
  "        <edit-datetime>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-datetime',\n" +
  "                    format:\"YYYY-MM-DD HH:mm:ss\",\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-datetime>\n" +
  "\n" +
  "        <edit-timestamp x:prototype=\"edit-datetime\"/>\n" +
  "\n" +
  "        <!--\n" +
  "        可以支持图片\n" +
  "        -->\n" +
  "        <edit-list-select>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'list-select',\n" +
  "                    clearable: true,\n" +
  "                    selectFirst: dispMeta?.selectFirst,\n" +
  "                    dict: propMeta?.schema?.dict,\n" +
  "                    source: '@dict:' + propMeta?.schema?.dict,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-list-select>\n" +
  "\n" +
  "        <edit-radios>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'radios',\n" +
  "                    clearable: true,\n" +
  "                    dict: propMeta?.schema?.dict,\n" +
  "                    source: '@dict:' + propMeta?.schema?.dict,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-radios>\n" +
  "\n" +
  "        <edit-enum>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'select',\n" +
  "                    searchable: true,\n" +
  "                    clearable: true,\n" +
  "                    multiple: false,\n" +
  "                    selectFirst: dispMeta?.selectFirst,\n" +
  "                    dict: propMeta?.schema?.dict,\n" +
  "                    source: '@dict:' + propMeta?.schema?.dict,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-enum>\n" +
  "\n" +
  "        <view-enum x:prototype=\"view-labelProp\"/>\n" +
  "\n" +
  "        <view-labelProp>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const labelProp = propMeta?.['graphql:labelProp']\n" +
  "                if(labelProp){\n" +
  "                    return {\n" +
  "                        type:\"static\",\n" +
  "                        name: labelProp\n" +
  "                    }\n" +
  "                }else{\n" +
  "                    return {\n" +
  "                        type:\"static\"\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-labelProp>\n" +
  "\n" +
  "\n" +
  "        <edit-textarea>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: \"textarea\",\n" +
  "                    minRows: dispMeta?.minRows || 3,\n" +
  "                    maxLength: dispMeta?.maxLength,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-textarea>\n" +
  "\n" +
  "        <edit-html>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: \"input-rich-text\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-html>\n" +
  "\n" +
  "        <view-html>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: \"tpl\",\n" +
  "                    tpl: \"\u{24}{\" + (dispMeta?.id || propMeta.name) + \"|raw}\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-html>\n" +
  "\n" +
  "        <edit-longtext x:prototype=\"edit-textarea\"/>\n" +
  "\n" +
  "        <edit-remark x:prototype=\"edit-textarea\"/>\n" +
  "\n" +
  "        <!--        <view-image>-->\n" +
  "        <!--            <attr name=\"dispMeta\"/>-->\n" +
  "        <!--            <attr name=\"propMeta\"/>-->\n" +
  "\n" +
  "        <!--            <source><![CDATA[-->\n" +
  "        <!--                return {-->\n" +
  "        <!--                    \"type\": \"image\"-->\n" +
  "        <!--                }-->\n" +
  "        <!--            ]]></source>-->\n" +
  "        <!--        </view-image>-->\n" +
  "\n" +
  "        <!--        <edit-image>-->\n" +
  "        <!--            <attr name=\"dispMeta\"/>-->\n" +
  "        <!--            <attr name=\"propMeta\"/>-->\n" +
  "\n" +
  "        <!--            <source><![CDATA[-->\n" +
  "        <!--                return {-->\n" +
  "        <!--                    \"type\": \"input-image\",-->\n" +
  "        <!--                    \"receiver\": dispMeta?.uploadUrl || '/upload/image'-->\n" +
  "        <!--                }-->\n" +
  "        <!--            ]]></source>-->\n" +
  "        <!--        </edit-image>-->\n" +
  "\n" +
  "        <edit-tag-list>\n" +
  "            <description>json数组类型的标签列表</description>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "           return {\n" +
  "              type: \"input-tag\",\n" +
  "              clearable:true\n" +
  "            }\n" +
  "        ]]></source>\n" +
  "        </edit-tag-list>\n" +
  "\n" +
  "        <view-tag-list>\n" +
  "            <description>json数组类型的标签列表</description>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "           return {\n" +
  "              type: \"input-tag\",\n" +
  "              disabled:true\n" +
  "            }\n" +
  "        ]]></source>\n" +
  "        </view-tag-list>\n" +
  "\n" +
  "        <view-image>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"objMeta\" mandatory=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'static-image',\n" +
  "                  enlargeAble: true,\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-image>\n" +
  "\n" +
  "        <list-view-image>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'static-image',\n" +
  "                  enlargeAble: true,\n" +
  "                  width: 40,\n" +
  "                  height: 40\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </list-view-image>\n" +
  "\n" +
  "        <edit-image>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <source>\n" +
  "                <!-- 在移动端下要求accept=image/*，否则选择不了图片 -->\n" +
  "                <thisLib:edit-file dispMeta=\"\u{24}{dispMeta}\" propMeta=\"\u{24}{propMeta}\" bizObjName=\"\u{24}{bizObjName}\"\n" +
  "                                   accept=\"image/*\"/>\n" +
  "            </source>\n" +
  "        </edit-image>\n" +
  "\n" +
  "        <edit-file>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"accept\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "              import io.nop.xui.utils.XuiHelper;\n" +
  "              const name = propMeta?.name || dispMeta.id\n" +
  "              const maxSize = XuiHelper.getMaxUploadSize(propMeta,dispMeta);\n" +
  "              const uploadUrl = dispMeta?.uploadUrl || propMeta?.['ui:uploadUrl']\n" +
  "                  || (\u{24}config.var('nop.file.upload-url','/f/upload') + '?bizObjName='+bizObjName.\u{24}encodeURL()+'&fieldName='+name.\u{24}encodeURL())\n" +
  "              const supportFileLink = dispMeta?.['ui:supportFileLink'] ?? propMeta?.['ui:supportFileLink'] ?? false\n" +
  "              accept = propMeta?.['ui:uploadAccept'] || dispMeta?.['ui:uploadAccept'] || accept\n" +
  "\n" +
  "              if(supportFileLink){\n" +
  "              return {\n" +
  "                        \"type\": \"input-group\",\n" +
  "                        \"name\": \"__group_\" + name,\n" +
  "                        \"body\": [\n" +
  "                          {\n" +
  "                            \"type\": \"checkbox\",\n" +
  "                            \"name\": \"__switch_\" + name\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-text\",\n" +
  "                            \"name\": name,\n" +
  "                            \"visibleOn\": '\u{24}{__switch_' + name + '}',\n" +
  "                            placeholder: \"输入文件链接\"\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"name\": name,\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"visibleOn\": '\u{24}{!__switch_' + name + '}',\n" +
  "                            \"accept\":accept,\n" +
  "                            \"receiver\": uploadUrl,\n" +
  "                            \"useChunk\":false\n" +
  "                          }\n" +
  "                        ]\n" +
  "                      }\n" +
  "              }else{\n" +
  "                 return {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"accept\":accept,\n" +
  "                            \"receiver\": uploadUrl,\n" +
  "                            \"useChunk\":false\n" +
  "                          }\n" +
  "              }\n" +
  "            ]]></source>\n" +
  "        </edit-file>\n" +
  "\n" +
  "\n" +
  "        <edit-file-list>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"accept\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "              import io.nop.xui.utils.XuiHelper;\n" +
  "              const name = propMeta?.name || dispMeta.id\n" +
  "              const maxSize = XuiHelper.getMaxUploadSize(propMeta,dispMeta);\n" +
  "              const uploadUrl = dispMeta?.uploadUrl || propMeta?.['ui:uploadUrl']\n" +
  "                  || (\u{24}config.var('nop.file.upload-url','/f/upload') + '?bizObjName='+bizObjName.\u{24}encodeURL()+'&fieldName='+name.\u{24}encodeURL())\n" +
  "              const supportFileLink = dispMeta?.['ui:supportFileLink'] ?? propMeta?.['ui:supportFileLink'] ?? false\n" +
  "              accept = propMeta?.['ui:uploadAccept'] || dispMeta?.['ui:uploadAccept'] || accept\n" +
  "\n" +
  "              if(supportFileLink){\n" +
  "              return {\n" +
  "                        \"type\": \"input-group\",\n" +
  "                        \"name\": \"__group_\" + name,\n" +
  "                        \"body\": [\n" +
  "                          {\n" +
  "                            \"type\": \"checkbox\",\n" +
  "                            \"name\": \"__switch_\" + name\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-text\",\n" +
  "                            \"name\": name,\n" +
  "                            \"visibleOn\": '\u{24}{__switch_' + name + '}',\n" +
  "                            placeholder: \"输入文件链接\"\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"name\": name,\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"visibleOn\": '\u{24}{!__switch_' + name + '}',\n" +
  "                            \"accept\":accept,\n" +
  "                            \"receiver\": uploadUrl,\n" +
  "                            \"useChunk\":false\n" +
  "                          }\n" +
  "                        ]\n" +
  "                      }\n" +
  "              }else{\n" +
  "                 return {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"accept\":accept,\n" +
  "                            \"multiple\":true,\n" +
  "                            \"receiver\": uploadUrl,\n" +
  "                            \"useChunk\":false\n" +
  "                          }\n" +
  "              }\n" +
  "            ]]></source>\n" +
  "        </edit-file-list>\n" +
  "\n" +
  "        <view-file>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"accept\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name ?? dispMeta.id\n" +
  "                return {\n" +
  "                    \"type\": \"group\",\n" +
  "                    \"body\" : {\n" +
  "                        \"type\": \"action\",\n" +
  "                        \"visibleOn\": \"\u{24}{\" + name+\" != null}\",\n" +
  "                        \"actionType\": \"download\",\n" +
  "                        \"label\": \"\u{24}{\"+name+\"ComponentFileStatus?.name}(\u{24}{\"+name+\"ComponentFileStatus?.fileSize})\",\n" +
  "                        \"leve\": \"link\",\n" +
  "                        \"api\": {\n" +
  "                            method: \"get\",\n" +
  "                            url: \"\u{24}{\" + name+\"}\",\n" +
  "                            data: {},\n" +
  "                            responseType: \"blob\"\n" +
  "                        }\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-file>\n" +
  "\n" +
  "        <view-file-list>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                return {\n" +
  "                    \"type\": \"group\",\n" +
  "                    \"body\" : {\n" +
  "                        \"type\": \"action\",\n" +
  "                        \"visibleOn\": \"\u{24}{\" + name+\" != null}\",\n" +
  "                        \"actionType\": \"dialog\",\n" +
  "                        \"label\": \"查看下载列表\",\n" +
  "                        \"dialog\": {\n" +
  "                          \"title\": \"文件列表\",\n" +
  "                          \"body\": {\n" +
  "                            \"type\": \"table\",\n" +
  "                            \"source\": \"\u{24}{\"+name+\"ComponentFileStatusList || []}\",\n" +
  "\n" +
  "                            \"columns\": [\n" +
  "                              {\n" +
  "                                \"name\": \"name\",\n" +
  "                                \"label\": \"文件名称\",\n" +
  "                                \"level\": \"link\"\n" +
  "                              },\n" +
  "                              {\n" +
  "                                \"name\": \"fileSize\",\n" +
  "                                \"label\": \"文件大小\"\n" +
  "                              },\n" +
  "                              {\n" +
  "                                \"label\": \"下载\",\n" +
  "                                \"type\": \"operation\",\n" +
  "                                \"buttons\": [\n" +
  "                                  {\n" +
  "                                    \"label\": \"下载\",\n" +
  "                                    \"type\": \"action\",\n" +
  "                                    \"actionType\": \"download\",\n" +
  "                                    \"api\": {\n" +
  "                                        method: \"get\",\n" +
  "                                        url: \"/f/download/\" + '\u{24}' + '{fileId}',\n" +
  "                                        data: {},\n" +
  "                                        responseType: \"blob\"\n" +
  "                                    }\n" +
  "                                  }\n" +
  "                                ]\n" +
  "                              }\n" +
  "                            ]\n" +
  "                          }\n" +
  "                        }\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-file-list>\n" +
  "\n" +
  "        <view-images>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                return {\n" +
  "                    \"type\": \"static-images\",\n" +
  "                    \"name\": name,\n" +
  "                    \"enlargeAble\": true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-images>\n" +
  "\n" +
  "        <edit-images x:prototype=\"edit-file-list\"/>\n" +
  "\n" +
  "        <edit-string-array>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'input-array',\n" +
  "                    \"name\": propMeta ? propMeta.name + 'Component' : (dispMeta.id || propMeta.name),\n" +
  "                    items:{\n" +
  "                       type: 'input-text',\n" +
  "                       required:true,\n" +
  "                       validations:{\n" +
  "                         maxLength: ((dispMeta?.maxLength ?? propMeta?.schema?.precision)/2).\u{24}toInt()\n" +
  "                       }\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-string-array>\n" +
  "\n" +
  "        <edit-deptId outputMode=\"xjson\">\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <tree-select clearable=\"@:true\">\n" +
  "                    <source>\n" +
  "                        <!--\n" +
  "                        Amis并不允许url中包含空格和回车。Nop平台为了简化代码编写，在后台通过WebPageHelper.fixPage函数进行了规范化处理\n" +
  "                        -->\n" +
  "                        <url>@query:NopAuthDept__findList/value:id,label:deptName,\n" +
  "                            children @TreeChildren(max:5)?filter_parentId=__null\n" +
  "                        </url>\n" +
  "                    </source>\n" +
  "                </tree-select>\n" +
  "            </source>\n" +
  "        </edit-deptId>\n" +
  "\n" +
  "        <view-boolean x:prototype=\"view-boolFlag\"/>\n" +
  "\n" +
  "        <edit-boolean x:prototype=\"edit-boolFlag\"/>\n" +
  "\n" +
  "        <view-boolFlag>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <!--            <source><![CDATA[-->\n" +
  "            <!--                return {-->\n" +
  "            <!--                    \"type\": \"switch\",-->\n" +
  "            <!--                    \"trueValue\": 1,-->\n" +
  "            <!--                    \"falseValue\": 0,-->\n" +
  "            <!--                    \"disabled\": true-->\n" +
  "            <!--                }-->\n" +
  "            <!--            ]]></source>-->\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                        \"type\": \"static-mapping\",\n" +
  "                        \"map\": {\n" +
  "                            \"1\": \"<span class='label label-success'>{@i18n:common.yes}</span>\",\n" +
  "                            \"0\": \"<span class='label label-warning'>{@i18n:common.no}</span>\",\n" +
  "                            \"true\": \"<span class='label label-success'>{@i18n:common.yes}</span>\",\n" +
  "                            \"false\": \"<span class='label label-warning'>{@i18n:common.no}</span>\",\n" +
  "                            \"\" : \"\",\n" +
  "                        }\n" +
  "                    }\n" +
  "            ]]></source>\n" +
  "        </view-boolFlag>\n" +
  "\n" +
  "        <edit-boolFlag>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                let defaultValue =  dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null);\n" +
  "                if(mandatory && defaultValue == null)\n" +
  "                   defaultValue = 0;\n" +
  "\n" +
  "                return {\n" +
  "                    \"type\": \"switch\",\n" +
  "                    \"trueValue\": 1,\n" +
  "                    \"falseValue\": 0,\n" +
  "                     value: defaultValue,\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-boolFlag>\n" +
  "\n" +
  "        <view-pre>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'pre-static'\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-pre>\n" +
  "\n" +
  "        <edit-string>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? (editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue : null,\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-string>\n" +
  "\n" +
  "        <query-string>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </query-string>\n" +
  "\n" +
  "        <query-datetime>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                const shortcuts = dispMeta?.['ui:shortcuts'] || propMeta?.['ui:shortcuts']\n" +
  "                return {\n" +
  "                    name: \"filter_\"+name + \"__dateTimeBetween\",\n" +
  "                    \"type\": \"input-datetime-range\",\n" +
  "                     \"timeFormat\": \"HH:mm:ss\",\n" +
  "                     \"inputFormat\": \"YYYY-MM-DD HH:mm:ss\",\n" +
  "                     \"valueFormat\": \"YYYY-MM-DD HH:mm:ss\",\n" +
  "                     \"shortcuts\": shortcuts || \"today,yesterday,1dayago,7daysago\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </query-datetime>\n" +
  "\n" +
  "        <query-date>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                const shortcuts = dispMeta?.['ui:shortcuts'] || propMeta?.['ui:shortcuts']\n" +
  "                return {\n" +
  "                    name: \"filter_\"+name + \"__dateBetween\",\n" +
  "                    \"type\": \"input-date-range\",\n" +
  "                    \"inputFormat\": \"YYYY-MM-DD\",\n" +
  "                    \"valueFormat\": \"YYYY-MM-DD\",\n" +
  "                    \"shortcuts\": shortcuts || \"today,yesterday,1dayago,7daysago\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </query-date>\n" +
  "\n" +
  "        <query-timestamp x:prototype=\"query-datetime\"/>\n" +
  "\n" +
  "        <edit-relation>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.xui.utils.XuiHelper;\n" +
  "                const relProp = XuiHelper.getRelationProp(propMeta,objMeta);\n" +
  "\n" +
  "                return _.filterNull({\n" +
  "                    type: 'picker',\n" +
  "                    'x:extends': XuiHelper.getRelationPickerUrl(dispMeta,propMeta,objMeta),\n" +
  "                    valueField: relProp['ext:joinRightProp'],\n" +
  "                    labelField: relProp['ext:joinRightDisplayProp'] || relProp['ext:joinRightProp'],\n" +
  "                    source: _.filterNull({\n" +
  "                       // 前端AMIS控件在初始化数据的时候会把source转换成loadOptions调用，\n" +
  "                       // 但此时无法自动获取到外层的valueField配置，所以这里只能重复设置一下。\n" +
  "                       valueField: relProp['ext:joinRightProp'],\n" +
  "                       labelField: relProp['ext:joinRightDisplayProp'] || relProp['ext:joinRightProp']\n" +
  "                    }),\n" +
  "                    joinValues: false,\n" +
  "                    extractValue:true,\n" +
  "                    multiple: propMeta.type?.collectionLike || propMeta.listSchema,\n" +
  "                })\n" +
  "            ]]></source>\n" +
  "        </edit-relation>\n" +
  "\n" +
  "        <edit-roleId>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'picker',\n" +
  "                    'x:extends': '/nop/auth/pages/NopAuthRole/picker.page.yaml',\n" +
  "                    valueField: 'roleId',\n" +
  "                    labelField: 'roleName',\n" +
  "                    source: {\n" +
  "                       // 前端AMIS控件在初始化数据的时候会把source转换成loadOptions调用，\n" +
  "                       // 但此时无法自动获取到外层的valueField配置，所以这里只能重复设置一下。\n" +
  "                       valueField: 'roleId',\n" +
  "                       labelField: 'roleName',\n" +
  "                    },\n" +
  "                    joinValues: false,\n" +
  "                    extractValue:true,\n" +
  "                    multiple: false\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-roleId>\n" +
  "\n" +
  "        <edit-userId>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'picker',\n" +
  "                    'x:extends': '/nop/auth/pages/NopAuthUser/picker.page.yaml',\n" +
  "                    valueField: 'userId',\n" +
  "                    labelField: 'userName',\n" +
  "                    source: {\n" +
  "                       // 前端AMIS控件在初始化数据的时候会把source转换成loadOptions调用，\n" +
  "                       // 但此时无法自动获取到外层的valueField配置，所以这里只能重复设置一下。\n" +
  "                       valueField: 'userId',\n" +
  "                       labelField: 'userName',\n" +
  "                    },\n" +
  "                    joinValues: false,\n" +
  "                    extractValue:true,\n" +
  "                    multiple: false\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-userId>\n" +
  "\n" +
  "        <view-relation>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.xui.utils.XuiHelper;\n" +
  "                const relProp = XuiHelper.getRelationProp(propMeta,objMeta);\n" +
  "\n" +
  "                const labelProp = propMeta['graphql:labelProp'] || relProp['ext:joinRightDisplayProp'];\n" +
  "\n" +
  "                if(labelProp){\n" +
  "                    return {\n" +
  "                       type: 'static',\n" +
  "                       name: propMeta['graphql:labelProp'] || relProp.name+'.'+relProp['ext:joinRightDisplayProp']\n" +
  "                    }\n" +
  "                }else{\n" +
  "                    return { type: 'static'}\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-relation>\n" +
  "\n" +
  "        <view-ref-ids x:prototype=\"view-ref-id\" />\n" +
  "\n" +
  "        <view-ref-id>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'static',\n" +
  "                  name: propMeta['graphql:labelProp']\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-ref-id>\n" +
  "\n" +
  "        <edit-ref-ids>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'picker',\n" +
  "                  'x:extends': propMeta['ui:pickerUrl'],\n" +
  "                  valueField:'id',\n" +
  "                  labelField: propMeta['ui:refLabelProp'] || 'id',\n" +
  "                  source: {\n" +
  "                     valueField:'id',\n" +
  "                     labelField: propMeta['ui:refLabelProp'] || 'id'\n" +
  "                  },\n" +
  "                  joinValues: false,\n" +
  "                  extractValue:true,\n" +
  "                  multiple: true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </edit-ref-ids>\n" +
  "\n" +
  "        <edit-ref-id>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'picker',\n" +
  "                  'x:extends': propMeta['ui:pickerUrl'],\n" +
  "                  valueField:'id',\n" +
  "                  labelField: propMeta['ui:refLabelProp'] || 'id',\n" +
  "                  source: {\n" +
  "                     valueField:'id',\n" +
  "                     labelField: propMeta['ui:refLabelProp'] || 'id'\n" +
  "                  },\n" +
  "                  joinValues: false,\n" +
  "                  extractValue:true,\n" +
  "                  multiple: false\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </edit-ref-id>\n" +
  "\n" +
  "        <edit-to-one x:prototype=\"edit-relation\"/>\n" +
  "\n" +
  "        <view-to-one x:prototype=\"view-relation\"/>\n" +
  "\n" +
  "        <!-- userId这样的关联属性如果不配置查询控件，缺省会执行这个控件 -->\n" +
  "        <query-to-one x:prototype=\"edit-to-one\" />\n" +
  "        <query-to-many x:prototype=\"edit-to-one\" />\n" +
  "\n" +
  "        <edit-to-many>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{propMeta?.containsTag('grid') and propMeta['ui:editGrid']}\">\n" +
  "                        <c:script>\n" +
  "                            import io.nop.xui.utils.XuiHelper;\n" +
  "                            const viewPath = XuiHelper.getRelationViewUrl(propMeta,objMeta);\n" +
  "                        </c:script>\n" +
  "                        <web:GenInputTable grid=\"\u{24}{propMeta['ui:editGrid']}\" view=\"\u{24}{viewPath}\"\n" +
  "                                           xpl:lib=\"/nop/web/xlib/web.xlib\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <thisLib:edit-relation dispMeta=\"\u{24}{dispMeta}\" propMeta=\"\u{24}{propMeta}\"\n" +
  "                                               objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "\n" +
  "            </source>\n" +
  "        </edit-to-many>\n" +
  "\n" +
  "        <view-to-many>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{propMeta?.containsTag('grid') and propMeta['ui:viewGrid']}\">\n" +
  "                        <c:script>\n" +
  "                            import io.nop.xui.utils.XuiHelper;\n" +
  "                            const viewPath = XuiHelper.getRelationViewUrl(propMeta,objMeta);\n" +
  "                        </c:script>\n" +
  "                        <web:GenTable grid=\"\u{24}{propMeta['ui:viewGrid']}\" view=\"\u{24}{viewPath}\"\n" +
  "                                      xpl:lib=\"/nop/web/xlib/web.xlib\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <thisLib:view-relation dispMeta=\"\u{24}{dispMeta}\" propMeta=\"\u{24}{propMeta}\"\n" +
  "                                               objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </view-to-many>\n" +
  "\n" +
  "        <edit-password>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'input-password'\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-password>\n" +
  "\n" +
  "        <view-password>\n" +
  "            <source><![CDATA[\n" +
  "                return { type:'static', value: '***'}\n" +
  "            ]]></source>\n" +
  "        </view-password>\n" +
  "\n" +
  "        <edit-hidden>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'hidden'\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-hidden>\n" +
  "\n" +
  "        <view-hidden x:prototype=\"edit-hidden\"/>\n" +
  "\n" +
  "        <edit-any x:prototype=\"edit-string\"/>\n" +
  "\n" +
  "        <view-any x:prototype=\"view-labelProp\">\n" +
  "        </view-any>\n" +
  "\n" +
  "        <view-xml>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'code',\n" +
  "                    language: \"xml\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-xml>\n" +
  "\n" +
  "        <edit-xml>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'editor',\n" +
  "                    language: \"xml\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-xml>\n" +
  "\n" +
  "        <view-xpl x:prototype=\"view-xml\"/>\n" +
  "\n" +
  "        <edit-xpl x:prototype=\"edit-xml\"/>\n" +
  "\n" +
  "        <edit-select>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'select',\n" +
  "                    searchable: true,\n" +
  "                    clearable: true,\n" +
  "                    multiple: false,\n" +
  "                    selectFirst: dispMeta?.selectFirst,\n" +
  "                    source: dispMeta?.sourceUrl,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode=='list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-select>\n" +
  "\n" +
  "        <edit-icon>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'vue-form-item',\n" +
  "                    vueComponent: 'icon-picker'\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-icon>\n" +
  "\n" +
  "        <view-icon>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'vue-renderer',\n" +
  "                    vueComponent: 'icon',\n" +
  "                    props: {\n" +
  "                        icon: '\u{24}{' + (dispMeta?.id || propMeta.name) + '}'\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-icon>\n" +
  "\n" +
  "        <list-view-icon x:prototype=\"view-icon\"/>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_18
let xlib_text_18 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "Flux 控件映射库。控件名格式为 {mode}-{type}，与 control.xlib 保持一致。\n" +
  "每个标签返回 Flux JSON 控件对象（替代 AMIS 控件类型）。\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:thisLib=\"thisLib\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "\n" +
  "        <edit-tree-parent outputMode=\"xjson\">\n" +
  "            <description>选择树形结构的父节点。要求meta文件中配置tree相关的属性</description>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"objMeta\" mandatory=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    function filter_cond(){\n" +
  "                        if(objMeta.tree.levelProp and objMeta.tree.rootLevelValue != null)\n" +
  "                            return 'filter_' + objMeta.tree.levelProp + '=' + (objMeta.tree.rootLevelValue );\n" +
  "                        return 'filter_' + objMeta.tree.parentProp + '=' + (objMeta.tree.rootParentValue ?? '__null');\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "                <tree-select clearable=\"@:true\">\n" +
  "                    <source>\n" +
  "                        <url>@query:\u{24}{bizObjName}__findList/value:id,label:\u{24}{objMeta.displayProp || 'id'},\n" +
  "                            \u{24}{objMeta.tree.childrenProp} @TreeChildren(max:5)?\u{24}{filter_cond()}\n" +
  "                        </url>\n" +
  "                    </source>\n" +
  "                </tree-select>\n" +
  "            </source>\n" +
  "        </edit-tree-parent>\n" +
  "\n" +
  "        <edit-double>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue :null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-double>\n" +
  "\n" +
  "        <edit-decimal>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add'||editMode == 'list-edit') ? propMeta?.defaultValue :null),\n" +
  "                    precision: propMeta?.schema?.scale ?? 5\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-decimal>\n" +
  "\n" +
  "        <edit-short>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    validations: { isInt: true },\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue:null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-short>\n" +
  "\n" +
  "        <edit-byte>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    validations: { isInt: true },\n" +
  "                    value: propMeta?.stdDataType?.convert(dispMeta?.defaultValue) ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue:null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-byte>\n" +
  "\n" +
  "        <edit-int>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    validations: { isInt: true },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-int>\n" +
  "\n" +
  "        <edit-long>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-number',\n" +
  "                    validations: { isInt: true },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-long>\n" +
  "\n" +
  "        <edit-email>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isEmail:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-email>\n" +
  "\n" +
  "        <edit-url>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isUrl: true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null),\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-url>\n" +
  "\n" +
  "        <edit-ascii>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isAlpha: true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? (editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null,\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-ascii>\n" +
  "\n" +
  "        <edit-asciiNum>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isAlphanumeric:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-asciiNum>\n" +
  "\n" +
  "        <edit-path>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isUrlPath:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? (editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null,\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-path>\n" +
  "\n" +
  "        <edit-phone>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isPhoneNumber:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-phone>\n" +
  "\n" +
  "        <edit-telephone>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        isTelPhoneNumber:true,\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-telephone>\n" +
  "\n" +
  "        <edit-date>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-date',\n" +
  "                    format:\"YYYY-MM-DD\",\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-date>\n" +
  "\n" +
  "        <edit-datetime>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-datetime',\n" +
  "                    format:\"YYYY-MM-DD HH:mm:ss\",\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-datetime>\n" +
  "\n" +
  "        <edit-timestamp x:prototype=\"edit-datetime\"/>\n" +
  "\n" +
  "        <edit-list-select>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'list-select',\n" +
  "                    clearable: true,\n" +
  "                    selectFirst: dispMeta?.selectFirst,\n" +
  "                    dict: propMeta?.schema?.dict,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-list-select>\n" +
  "\n" +
  "        <edit-radios>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'radio-group',\n" +
  "                    clearable: true,\n" +
  "                    dict: propMeta?.schema?.dict,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-radios>\n" +
  "\n" +
  "        <edit-enum>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'select',\n" +
  "                    searchable: true,\n" +
  "                    clearable: true,\n" +
  "                    multiple: false,\n" +
  "                    selectFirst: dispMeta?.selectFirst,\n" +
  "                    dict: propMeta?.schema?.dict,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-enum>\n" +
  "\n" +
  "        <view-enum x:prototype=\"view-labelProp\"/>\n" +
  "\n" +
  "        <view-labelProp>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const labelProp = propMeta?.['graphql:labelProp']\n" +
  "                if(labelProp){\n" +
  "                    return {\n" +
  "                        type:\"text\",\n" +
  "                        name: labelProp\n" +
  "                    }\n" +
  "                }else{\n" +
  "                    return {\n" +
  "                        type:\"text\"\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-labelProp>\n" +
  "\n" +
  "\n" +
  "        <edit-textarea>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: \"textarea\",\n" +
  "                    minRows: dispMeta?.minRows || 3,\n" +
  "                    maxLength: dispMeta?.maxLength,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-textarea>\n" +
  "\n" +
  "        <edit-html>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: \"markdown-editor\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-html>\n" +
  "\n" +
  "        <view-html>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: \"html\",\n" +
  "                    html: \"\u{24}{\" + (dispMeta?.id || propMeta.name) + \"}\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-html>\n" +
  "\n" +
  "        <edit-longtext x:prototype=\"edit-textarea\"/>\n" +
  "\n" +
  "        <edit-remark x:prototype=\"edit-textarea\"/>\n" +
  "\n" +
  "        <edit-tag-list>\n" +
  "            <description>json数组类型的标签列表</description>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "           return {\n" +
  "             type: \"tag-list\",\n" +
  "             clearable:true\n" +
  "           }\n" +
  "       ]]></source>\n" +
  "        </edit-tag-list>\n" +
  "\n" +
  "        <view-tag-list>\n" +
  "            <description>json数组类型的标签列表</description>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "           return {\n" +
  "             type: \"tag-list\",\n" +
  "             disabled:true\n" +
  "           }\n" +
  "       ]]></source>\n" +
  "        </view-tag-list>\n" +
  "\n" +
  "        <view-image>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"objMeta\" mandatory=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'image',\n" +
  "                  enlargeAble: true,\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-image>\n" +
  "\n" +
  "        <list-view-image>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'image',\n" +
  "                  enlargeAble: true,\n" +
  "                  width: 40,\n" +
  "                  height: 40\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </list-view-image>\n" +
  "\n" +
  "        <edit-image>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <source>\n" +
  "                <thisLib:edit-file dispMeta=\"\u{24}{dispMeta}\" propMeta=\"\u{24}{propMeta}\" bizObjName=\"\u{24}{bizObjName}\"\n" +
  "                                   accept=\"image/*\"/>\n" +
  "            </source>\n" +
  "        </edit-image>\n" +
  "\n" +
  "        <edit-file>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"accept\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "              import io.nop.xui.utils.XuiHelper;\n" +
  "              const name = propMeta?.name || dispMeta.id\n" +
  "              const maxSize = XuiHelper.getMaxUploadSize(propMeta,dispMeta);\n" +
  "              const uploadUrl = dispMeta?.uploadUrl || propMeta?.['ui:uploadUrl']\n" +
  "                  || (\u{24}config.var('nop.file.upload-url','/f/upload') + '?bizObjName='+bizObjName.\u{24}encodeURL()+'&fieldName='+name.\u{24}encodeURL())\n" +
  "              const supportFileLink = dispMeta?.['ui:supportFileLink'] ?? propMeta?.['ui:supportFileLink'] ?? false\n" +
  "              accept = propMeta?.['ui:uploadAccept'] || dispMeta?.['ui:uploadAccept'] || accept\n" +
  "              // flux input-file/image 无 receiver（AMIS 语义），实际上传靠字段级 uploadAction：\n" +
  "              // 宿主 fetcher 从 action scope 的 __uploadFileRef 读取文件并发 multipart。\n" +
  "              const uploadAction = { action:'ajax', args:{ url: uploadUrl, method:'post' } }\n" +
  "\n" +
  "              if(supportFileLink){\n" +
  "              return {\n" +
  "                        \"type\": \"container\",\n" +
  "                        \"name\": \"__group_\" + name,\n" +
  "                        \"body\": [\n" +
  "                          {\n" +
  "                            \"type\": \"switch\",\n" +
  "                            \"name\": \"__switch_\" + name\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-text\",\n" +
  "                            \"name\": name,\n" +
  "                            \"visible\": '\u{24}{__switch_' + name + '}',\n" +
  "                            placeholder: \"输入文件链接\"\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"name\": name,\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"visible\": '\u{24}{!__switch_' + name + '}',\n" +
  "                            \"accept\":accept,\n" +
  "                            \"uploadAction\": uploadAction\n" +
  "                          }\n" +
  "                        ]\n" +
  "                      }\n" +
  "              }else{\n" +
  "                 return {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"accept\":accept,\n" +
  "                            \"uploadAction\": uploadAction\n" +
  "                          }\n" +
  "              }\n" +
  "            ]]></source>\n" +
  "        </edit-file>\n" +
  "\n" +
  "\n" +
  "        <edit-file-list>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"accept\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "              import io.nop.xui.utils.XuiHelper;\n" +
  "              const name = propMeta?.name || dispMeta.id\n" +
  "              const maxSize = XuiHelper.getMaxUploadSize(propMeta,dispMeta);\n" +
  "              const uploadUrl = dispMeta?.uploadUrl || propMeta?.['ui:uploadUrl']\n" +
  "                  || (\u{24}config.var('nop.file.upload-url','/f/upload') + '?bizObjName='+bizObjName.\u{24}encodeURL()+'&fieldName='+name.\u{24}encodeURL())\n" +
  "              const supportFileLink = dispMeta?.['ui:supportFileLink'] ?? propMeta?.['ui:supportFileLink'] ?? false\n" +
  "              accept = propMeta?.['ui:uploadAccept'] || dispMeta?.['ui:uploadAccept'] || accept\n" +
  "              const uploadAction = { action:'ajax', args:{ url: uploadUrl, method:'post' } }\n" +
  "\n" +
  "              if(supportFileLink){\n" +
  "              return {\n" +
  "                        \"type\": \"container\",\n" +
  "                        \"name\": \"__group_\" + name,\n" +
  "                        \"body\": [\n" +
  "                          {\n" +
  "                            \"type\": \"switch\",\n" +
  "                            \"name\": \"__switch_\" + name\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-text\",\n" +
  "                            \"name\": name,\n" +
  "                            \"visible\": '\u{24}{__switch_' + name + '}',\n" +
  "                            placeholder: \"输入文件链接\"\n" +
  "                          },\n" +
  "                          {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"name\": name,\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"visible\": '\u{24}{!__switch_' + name + '}',\n" +
  "                            \"accept\":accept,\n" +
  "                            \"uploadAction\": uploadAction\n" +
  "                          }\n" +
  "                        ]\n" +
  "                      }\n" +
  "              }else{\n" +
  "                 return {\n" +
  "                            \"type\": \"input-file\",\n" +
  "                            \"maxSize\":maxSize,\n" +
  "                            \"accept\":accept,\n" +
  "                            \"multiple\":true,\n" +
  "                            \"uploadAction\": uploadAction\n" +
  "                          }\n" +
  "              }\n" +
  "            ]]></source>\n" +
  "        </edit-file-list>\n" +
  "\n" +
  "        <view-file>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"accept\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name ?? dispMeta.id\n" +
  "                return {\n" +
  "                    \"type\": \"container\",\n" +
  "                    \"body\" : {\n" +
  "                        \"type\": \"button\",\n" +
  "                        \"visible\": \"\u{24}{\" + name+\" != null}\",\n" +
  "                        \"label\": \"\u{24}{\"+name+\"ComponentFileStatus?.name}(\u{24}{\"+name+\"ComponentFileStatus?.fileSize})\",\n" +
  "                        \"level\": \"link\",\n" +
  "                        \"onClick\": {\n" +
  "                            \"action\": \"ajax\",\n" +
  "                            \"args\": {\n" +
  "                                \"url\": \"\u{24}{\" + name+\"}\",\n" +
  "                                \"method\": \"get\",\n" +
  "                                \"responseType\": \"blob\"\n" +
  "                            }\n" +
  "                        }\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-file>\n" +
  "\n" +
  "        <view-file-list>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                return {\n" +
  "                    \"type\": \"container\",\n" +
  "                    \"body\" : {\n" +
  "                        \"type\": \"button\",\n" +
  "                        \"visible\": \"\u{24}{\" + name+\" != null}\",\n" +
  "                        \"label\": \"查看下载列表\",\n" +
  "                        \"onClick\": {\n" +
  "                            \"type\": \"dialog\",\n" +
  "                            \"title\": \"文件列表\",\n" +
  "                            \"body\": {\n" +
  "                                \"type\": \"table\",\n" +
  "                                \"source\": \"\u{24}{\"+name+\"ComponentFileStatusList || []}\",\n" +
  "                                \"columns\": [\n" +
  "                                  {\n" +
  "                                    \"name\": \"name\",\n" +
  "                                    \"label\": \"文件名称\"\n" +
  "                                  },\n" +
  "                                  {\n" +
  "                                    \"name\": \"fileSize\",\n" +
  "                                    \"label\": \"文件大小\"\n" +
  "                                  },\n" +
  "                                  {\n" +
  "                                    \"label\": \"下载\",\n" +
  "                                    \"type\": \"operation\",\n" +
  "                                    \"buttons\": [\n" +
  "                                      {\n" +
  "                                        \"label\": \"下载\",\n" +
  "                                        \"type\": \"button\",\n" +
  "                                        \"onClick\": {\n" +
  "                                            \"action\": \"ajax\",\n" +
  "                                            \"args\": {\n" +
  "                                                \"url\": \"/f/download/\" + '\u{24}' + '{fileId}',\n" +
  "                                                \"method\": \"get\",\n" +
  "                                                \"responseType\": \"blob\"\n" +
  "                                            }\n" +
  "                                        }\n" +
  "                                      }\n" +
  "                                    ]\n" +
  "                                  }\n" +
  "                                ]\n" +
  "                            }\n" +
  "                        }\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-file-list>\n" +
  "\n" +
  "        <view-images>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                return {\n" +
  "                    \"type\": \"images\",\n" +
  "                    \"name\": name,\n" +
  "                    \"enlargeAble\": true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-images>\n" +
  "\n" +
  "        <edit-images x:prototype=\"edit-file-list\"/>\n" +
  "\n" +
  "        <edit-string-array>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'array-editor',\n" +
  "                    \"name\": propMeta ? propMeta.name + 'Component' : (dispMeta.id || propMeta.name),\n" +
  "                    items:{\n" +
  "                       type: 'input-text',\n" +
  "                       required:true,\n" +
  "                       validations:{\n" +
  "                         maxLength: ((dispMeta?.maxLength ?? propMeta?.schema?.precision)/2).\u{24}toInt()\n" +
  "                       }\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-string-array>\n" +
  "\n" +
  "        <edit-deptId outputMode=\"xjson\">\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <tree-select clearable=\"@:true\">\n" +
  "                    <source>\n" +
  "                        <url>@query:NopAuthDept__findList/value:id,label:deptName,\n" +
  "                            children @TreeChildren(max:5)?filter_parentId=__null\n" +
  "                        </url>\n" +
  "                    </source>\n" +
  "                </tree-select>\n" +
  "            </source>\n" +
  "        </edit-deptId>\n" +
  "\n" +
  "        <view-boolean x:prototype=\"view-boolFlag\"/>\n" +
  "\n" +
  "        <edit-boolean x:prototype=\"edit-boolFlag\"/>\n" +
  "\n" +
  "        <view-boolFlag>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                        \"type\": \"mapping\",\n" +
  "                        \"map\": {\n" +
  "                            \"1\": \"<span class='label label-success'>{@i18n:common.yes}</span>\",\n" +
  "                            \"0\": \"<span class='label label-warning'>{@i18n:common.no}</span>\",\n" +
  "                            \"true\": \"<span class='label label-success'>{@i18n:common.yes}</span>\",\n" +
  "                            \"false\": \"<span class='label label-warning'>{@i18n:common.no}</span>\",\n" +
  "                            \"\" : \"\",\n" +
  "                        }\n" +
  "                    }\n" +
  "            ]]></source>\n" +
  "        </view-boolFlag>\n" +
  "\n" +
  "        <edit-boolFlag>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                let defaultValue =  dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null);\n" +
  "                if(mandatory && defaultValue == null)\n" +
  "                   defaultValue = 0;\n" +
  "\n" +
  "                return {\n" +
  "                    \"type\": \"switch\",\n" +
  "                    \"trueValue\": 1,\n" +
  "                    \"falseValue\": 0,\n" +
  "                     value: defaultValue,\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-boolFlag>\n" +
  "\n" +
  "        <view-pre>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'text',\n" +
  "                    pre: true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-pre>\n" +
  "\n" +
  "        <edit-string>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true,\n" +
  "                    validations: {\n" +
  "                        maxLength: dispMeta?.maxLength ?? propMeta?.schema?.precision,\n" +
  "                        minLength: dispMeta?.minLength,\n" +
  "                        matchRegexp: dispMeta?.matchRegexp,\n" +
  "                    },\n" +
  "                    value: dispMeta?.defaultValue ?? (editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue : null,\n" +
  "                    transform: {\n" +
  "                        upperCase: dispMeta?.charCase == 'upper'? true:null,\n" +
  "                        lowerCase: dispMeta?.charCase == 'lower'? true:null\n" +
  "                    }\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-string>\n" +
  "\n" +
  "        <query-string>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type:'input-text',\n" +
  "                    clearable:true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </query-string>\n" +
  "\n" +
  "        <query-datetime>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                const shortcuts = dispMeta?.['ui:shortcuts'] || propMeta?.['ui:shortcuts']\n" +
  "                return {\n" +
  "                    name: \"filter_\"+name + \"__dateTimeBetween\",\n" +
  "                    \"type\": \"date-range\",\n" +
  "                     \"showTime\": true,\n" +
  "                     \"timeFormat\": \"HH:mm:ss\",\n" +
  "                     \"inputFormat\": \"YYYY-MM-DD HH:mm:ss\",\n" +
  "                     \"valueFormat\": \"YYYY-MM-DD HH:mm:ss\",\n" +
  "                     \"shortcuts\": shortcuts || \"today,yesterday,1dayago,7daysago\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </query-datetime>\n" +
  "\n" +
  "        <query-date>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const name = propMeta?.name || dispMeta.id\n" +
  "                const shortcuts = dispMeta?.['ui:shortcuts'] || propMeta?.['ui:shortcuts']\n" +
  "                return {\n" +
  "                    name: \"filter_\"+name + \"__dateBetween\",\n" +
  "                    \"type\": \"date-range\",\n" +
  "                    \"inputFormat\": \"YYYY-MM-DD\",\n" +
  "                    \"valueFormat\": \"YYYY-MM-DD\",\n" +
  "                    \"shortcuts\": shortcuts || \"today,yesterday,1dayago,7daysago\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </query-date>\n" +
  "\n" +
  "        <query-timestamp x:prototype=\"query-datetime\"/>\n" +
  "\n" +
  "        <edit-relation>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.xui.utils.XuiHelper;\n" +
  "                const relProp = XuiHelper.getRelationProp(propMeta,objMeta);\n" +
  "\n" +
  "                const valueField = relProp['ext:joinRightProp'];\n" +
  "                const labelField = relProp['ext:joinRightDisplayProp'] || relProp['ext:joinRightProp'];\n" +
  "                const refBizObjName = relProp ? XuiHelper.getRefBizObjName(relProp) : null;\n" +
  "                // 编辑/查看时表单只有关联 id，picker 需据此解析出 label（dispProp，如名称），\n" +
  "                // 否则已选项显示原始 id。labelResolveAction 接收 evaluationBindings.value（当前选中 id），\n" +
  "                // 按关联实体 PK 过滤取回 {valueField,labelField}。\n" +
  "                const labelResolveAction = refBizObjName ? {\n" +
  "                    action: 'ajax',\n" +
  "                    args: _.filterNull({\n" +
  "                        url: '@query:' + refBizObjName + '__findList',\n" +
  "                        method: 'get',\n" +
  "                        data: _.filterNull({ ['filter_' + valueField]: '\u{24}{value}' }),\n" +
  "                        selection: valueField + ',' + labelField\n" +
  "                    })\n" +
  "                } : null;\n" +
  "\n" +
  "                return _.filterNull({\n" +
  "                    type: 'picker',\n" +
  "                    'x:extends': XuiHelper.getRelationPickerUrl(dispMeta,propMeta,objMeta),\n" +
  "                    valueField: valueField,\n" +
  "                    labelField: labelField,\n" +
  "                    labelResolveAction: labelResolveAction,\n" +
  "                    source: _.filterNull({\n" +
  "                       valueField: relProp['ext:joinRightProp'],\n" +
  "                       labelField: relProp['ext:joinRightDisplayProp'] || relProp['ext:joinRightProp']\n" +
  "                    }),\n" +
  "                    joinValues: false,\n" +
  "                    extractValue:true,\n" +
  "                    multiple: propMeta.type?.collectionLike || propMeta.listSchema,\n" +
  "                })\n" +
  "            ]]></source>\n" +
  "        </edit-relation>\n" +
  "\n" +
  "        <edit-roleId>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'picker',\n" +
  "                    'x:extends': '/nop/auth/pages/NopAuthRole/picker.page.yaml',\n" +
  "                    valueField: 'roleId',\n" +
  "                    labelField: 'roleName',\n" +
  "                    source: {\n" +
  "                       valueField: 'roleId',\n" +
  "                       labelField: 'roleName',\n" +
  "                    },\n" +
  "                    joinValues: false,\n" +
  "                    extractValue:true,\n" +
  "                    multiple: false\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-roleId>\n" +
  "\n" +
  "        <edit-userId>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'picker',\n" +
  "                    'x:extends': '/nop/auth/pages/NopAuthUser/picker.page.yaml',\n" +
  "                    valueField: 'userId',\n" +
  "                    labelField: 'userName',\n" +
  "                    source: {\n" +
  "                       valueField: 'userId',\n" +
  "                       labelField: 'userName',\n" +
  "                    },\n" +
  "                    joinValues: false,\n" +
  "                    extractValue:true,\n" +
  "                    multiple: false\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-userId>\n" +
  "\n" +
  "        <view-relation>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.xui.utils.XuiHelper;\n" +
  "                const relProp = XuiHelper.getRelationProp(propMeta,objMeta);\n" +
  "\n" +
  "                const labelProp = propMeta['graphql:labelProp'] || relProp['ext:joinRightDisplayProp'];\n" +
  "\n" +
  "                if(labelProp){\n" +
  "                    return {\n" +
  "                       type: 'text',\n" +
  "                       name: propMeta['graphql:labelProp'] || relProp.name+'.'+relProp['ext:joinRightDisplayProp']\n" +
  "                    }\n" +
  "                }else{\n" +
  "                    return { type: 'text'}\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-relation>\n" +
  "\n" +
  "        <view-ref-ids x:prototype=\"view-ref-id\" />\n" +
  "\n" +
  "        <view-ref-id>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'text',\n" +
  "                  name: propMeta['graphql:labelProp']\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-ref-id>\n" +
  "\n" +
  "        <edit-ref-ids>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'picker',\n" +
  "                  'x:extends': propMeta['ui:pickerUrl'],\n" +
  "                  valueField:'id',\n" +
  "                  labelField: propMeta['ui:refLabelProp'] || 'id',\n" +
  "                  source: {\n" +
  "                     valueField:'id',\n" +
  "                     labelField: propMeta['ui:refLabelProp'] || 'id'\n" +
  "                  },\n" +
  "                  joinValues: false,\n" +
  "                  extractValue:true,\n" +
  "                  multiple: true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </edit-ref-ids>\n" +
  "\n" +
  "        <edit-ref-id>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                  type: 'picker',\n" +
  "                  'x:extends': propMeta['ui:pickerUrl'],\n" +
  "                  valueField:'id',\n" +
  "                  labelField: propMeta['ui:refLabelProp'] || 'id',\n" +
  "                  source: {\n" +
  "                     valueField:'id',\n" +
  "                     labelField: propMeta['ui:refLabelProp'] || 'id'\n" +
  "                  },\n" +
  "                  joinValues: false,\n" +
  "                  extractValue:true,\n" +
  "                  multiple: false\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "\n" +
  "        </edit-ref-id>\n" +
  "\n" +
  "        <edit-to-one x:prototype=\"edit-relation\"/>\n" +
  "\n" +
  "        <view-to-one x:prototype=\"view-relation\"/>\n" +
  "\n" +
  "        <query-to-one x:prototype=\"edit-to-one\" />\n" +
  "        <query-to-many x:prototype=\"edit-to-one\" />\n" +
  "\n" +
  "        <edit-to-many>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{propMeta?.containsTag('grid') and propMeta['ui:editGrid']}\">\n" +
  "                        <c:script>\n" +
  "                            import io.nop.xui.utils.XuiHelper;\n" +
  "                            const viewPath = XuiHelper.getRelationViewUrl(propMeta,objMeta);\n" +
  "                        </c:script>\n" +
  "                        <flux-web:GenInputTable grid=\"\u{24}{propMeta['ui:editGrid']}\" view=\"\u{24}{viewPath}\"\n" +
  "                                                xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <thisLib:edit-relation dispMeta=\"\u{24}{dispMeta}\" propMeta=\"\u{24}{propMeta}\"\n" +
  "                                               objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </edit-to-many>\n" +
  "\n" +
  "        <view-to-many>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{propMeta?.containsTag('grid') and propMeta['ui:viewGrid']}\">\n" +
  "                        <c:script>\n" +
  "                            import io.nop.xui.utils.XuiHelper;\n" +
  "                            const viewPath = XuiHelper.getRelationViewUrl(propMeta,objMeta);\n" +
  "                        </c:script>\n" +
  "                        <flux-web:GenTable grid=\"\u{24}{propMeta['ui:viewGrid']}\" view=\"\u{24}{viewPath}\"\n" +
  "                                           xpl:lib=\"/nop/web/xlib/flux-web.xlib\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <thisLib:view-relation dispMeta=\"\u{24}{dispMeta}\" propMeta=\"\u{24}{propMeta}\"\n" +
  "                                               objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </view-to-many>\n" +
  "\n" +
  "        <edit-password>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'input-password',\n" +
  "                    showRevealToggle: true\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-password>\n" +
  "\n" +
  "        <view-password>\n" +
  "            <source><![CDATA[\n" +
  "                return { type:'text', text: '***'}\n" +
  "            ]]></source>\n" +
  "        </view-password>\n" +
  "\n" +
  "        <edit-hidden>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: '_hidden'\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-hidden>\n" +
  "\n" +
  "        <view-hidden x:prototype=\"edit-hidden\"/>\n" +
  "\n" +
  "        <edit-any x:prototype=\"edit-string\"/>\n" +
  "\n" +
  "        <view-any x:prototype=\"view-labelProp\">\n" +
  "        </view-any>\n" +
  "\n" +
  "        <view-xml>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'json-view',\n" +
  "                    language: \"xml\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-xml>\n" +
  "\n" +
  "        <edit-xml>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'editor',\n" +
  "                    language: \"xml\"\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-xml>\n" +
  "\n" +
  "        <view-xpl x:prototype=\"view-xml\"/>\n" +
  "\n" +
  "        <edit-xpl x:prototype=\"edit-xml\"/>\n" +
  "\n" +
  "        <edit-select>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                 return {\n" +
  "                    type: 'select',\n" +
  "                    searchable: true,\n" +
  "                    clearable: true,\n" +
  "                    multiple: false,\n" +
  "                    selectFirst: dispMeta?.selectFirst,\n" +
  "                    source: dispMeta?.sourceUrl,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode=='list-edit') ? propMeta?.defaultValue: null)\n" +
  "                 }\n" +
  "            ]]></source>\n" +
  "        </edit-select>\n" +
  "\n" +
  "        <edit-icon>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'icon-picker',\n" +
  "                    clearable: true,\n" +
  "                    value: dispMeta?.defaultValue ?? ((editMode == 'add' || editMode == 'list-edit') ? propMeta?.defaultValue: null)\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </edit-icon>\n" +
  "\n" +
  "        <view-icon>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                return {\n" +
  "                    type: 'icon'\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </view-icon>\n" +
  "\n" +
  "        <list-view-icon x:prototype=\"view-icon\"/>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_19
let xlib_text_19 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:thisLib=\"thisLib\" xmlns:c=\"c\" xmlns:j=\"j\" xmlns:xpl=\"xpl\">\n" +
  "    <tags>\n" +
  "        <GenPage outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"page\" mandatory=\"true\" type=\"String\"/>\n" +
  "            <attr name=\"forPicker\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"flux-web/impl_GenPage.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenPage>\n" +
  "\n" +
  "        <GenPageDefault outputMode=\"xjson\">\n" +
  "            <attr name=\"viewModel\" mandatory=\"true\" implicit=\"true\"/>\n" +
  "            <attr name=\"pageModel\" mandatory=\"true\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\" />\n" +
  "            <attr name=\"controlLib\" implicit=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:throw errorCode=\"nop.err.web.unknown-page-type\" params=\"\u{24}{{type:pageModel.type}}\"/>\n" +
  "            </source>\n" +
  "        </GenPageDefault>\n" +
  "\n" +
  "        <!--\n" +
  "        @containerModel 页面级与 body 级共用的容器分派标签：按 UiContainerModel.type 分派到\n" +
  "        crud/simple/tabs/wizard/group 五类容器渲染，均不包 page 外壳。\n" +
  "        UiContainerModel 的子元素共六类（crud/picker/simple/tabs/wizard/group，见 xview.xdef），\n" +
  "        其中 picker 不在分派之列（Flux 无页面级 picker schema），配置 picker 落入 otherwise 抛 nop.err.web.unknown-page-type。\n" +
  "        -->\n" +
  "        <GenContainerModel outputMode=\"xjson\">\n" +
  "            <attr name=\"containerModel\" mandatory=\"true\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{containerModel.type == 'crud'}\">\n" +
  "                        <c:include src=\"flux-web/container_crud.xpl\"/>\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{containerModel.type == 'simple'}\">\n" +
  "                        <c:include src=\"flux-web/container_simple.xpl\"/>\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{containerModel.type == 'tabs'}\">\n" +
  "                        <c:include src=\"flux-web/container_tabs.xpl\"/>\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{containerModel.type == 'wizard'}\">\n" +
  "                        <c:include src=\"flux-web/container_wizard.xpl\"/>\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{containerModel.type == 'group'}\">\n" +
  "                        <c:include src=\"flux-web/container_group.xpl\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <c:throw errorCode=\"nop.err.web.unknown-page-type\" params=\"\u{24}{{type:containerModel.type}}\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenContainerModel>\n" +
  "\n" +
  "        <GenForm outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"form\" mandatory=\"true\" type=\"string\"/>\n" +
  "            <attr name=\"skipForm\" optional=\"true\" type=\"boolean\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <slot name=\"default\" outputMode=\"xjson\">\n" +
  "                <arg name=\"objMeta\"/>\n" +
  "                <arg name=\"formModel\"/>\n" +
  "                <arg name=\"formSelection\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"flux-web/impl_GenForm.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenForm>\n" +
  "\n" +
  "        <GenFormImpl outputMode=\"xjson\">\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"skipForm\" optional=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <form name=\"\u{24}{formModel.id}\" xpl:attrs=\"xpl('thisLib:FluxFormDefaultAttrs',formModel)\"\n" +
  "                      xpl:skipIf=\"skipForm\">\n" +
  "\n" +
  "                    <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "                </form>\n" +
  "            </source>\n" +
  "        </GenFormImpl>\n" +
  "\n" +
  "        <GenGrid outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"grid\" mandatory=\"true\" type=\"string\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"flux-web/impl_GenGrid.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenGrid>\n" +
  "\n" +
  "        <GenGridImpl outputMode=\"xjson\">\n" +
  "            <attr name=\"gridModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"ignoreCols\" implicit=\"true\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    // flux crud 没有 api 字段，取数走 loadAction（ActionSchema）\n" +
  "                    const _crudApi = gridModel.api || gridModel.initApi;\n" +
  "                    const _loadApi = _crudApi != null ? xpl('thisLib:NormalizeApi', _crudApi, genScope) : null;\n" +
  "                    const loadAction = _loadApi != null ? {action:'ajax', args: _loadApi, dependsOn: ['__crud_load__']} : null; // 惰性哨兵根，同 grid_crud.xpl\n" +
  "                ]]></c:script>\n" +
  "                <crud xpl:attrs=\"xpl('thisLib:FluxGridDefaultAttrs', gridModel)\">\n" +
  "                    <loadAction xpl:attrs=\"loadAction\" xpl:if=\"loadAction\"/>\n" +
  "\n" +
  "                    <saveOrderApi xpl:attrs=\"xpl('thisLib:NormalizeApi',gridModel.saveOrderApi,genScope)\"\n" +
  "                                  xpl:if=\"gridModel.saveOrderApi\"/>\n" +
  "\n" +
  "                    <columns j:list=\"true\">\n" +
  "                        <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" ignoreCols=\"\u{24}{ignoreCols}\"/>\n" +
  "                    </columns>\n" +
  "                </crud>\n" +
  "            </source>\n" +
  "        </GenGridImpl>\n" +
  "\n" +
  "        <!-- Form Body -->\n" +
  "        <GenFormBody outputMode=\"xjson\">\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <body j:list=\"true\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{formModel.layoutControl=='tabs'}\">\n" +
  "                            <thisLib:GenLayoutTabs layoutGroups=\"\u{24}{formModel?.layout?.groups}\" id=\"\u{24}{formModel.id}-tabs\"/>\n" +
  "                        </when>\n" +
  "                        <when test=\"\u{24}{formModel?.layout?.simpleTable}\">\n" +
  "                            <thisLib:GenFormTable formTable=\"\u{24}{formModel?.layout?.firstTable}\"/>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <thisLib:GenLayoutGroups layoutGroups=\"\u{24}{formModel?.layout?.groups}\"/>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </body>\n" +
  "            </source>\n" +
  "        </GenFormBody>\n" +
  "\n" +
  "        <GenAccordion outputMode=\"xjson\">\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "            <source>\n" +
  "                <collapse accordion=\"@:true\" activeKey=\"\u{24}{['1']}\" id=\"\u{24}{formModel.id}\">\n" +
  "                    <thisLib:GenAccordionBody layoutGroups=\"\u{24}{formModel?.layout?.groups}\"/>\n" +
  "                </collapse>\n" +
  "            </source>\n" +
  "        </GenAccordion>\n" +
  "\n" +
  "        <GenAccordionBody outputMode=\"xjson\">\n" +
  "            <attr name=\"layoutGroups\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <body>\n" +
  "                    <c:for var=\"formTable\" items=\"\u{24}{layoutGroups}\" index=\"index\">\n" +
  "                        <collapse key=\"\u{24}{index}\" header=\"\u{24}{formTable.label}\" id=\"\u{24}{formTable.id || 'collapse-'+index}\">\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                    <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </collapse>\n" +
  "                    </c:for>\n" +
  "                </body>\n" +
  "            </source>\n" +
  "        </GenAccordionBody>\n" +
  "\n" +
  "        <GenLayoutGroups outputMode=\"xjson\">\n" +
  "            <attr name=\"layoutGroups\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"group\" items=\"\u{24}{layoutGroups}\">\n" +
  "                    <thisLib:GenFormTable formTable=\"\u{24}{group}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </GenLayoutGroups>\n" +
  "\n" +
  "        <GenLayoutTabs outputMode=\"xjson\">\n" +
  "            <attr name=\"layoutGroups\"/>\n" +
  "            <attr name=\"id\" optional=\"true\" />\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <tabs id=\"\u{24}{id}\">\n" +
  "                    <items j:list=\"true\">\n" +
  "                        <c:for var=\"formTable\" items=\"\u{24}{layoutGroups}\">\n" +
  "                            <c:script>\n" +
  "                                const groupModel = formModel.getCell(formTable.id);\n" +
  "                            </c:script>\n" +
  "\n" +
  "                            <_ title=\"@i18n:forms.\u{24}{i18nRoot}.\u{24}{formModel.id}.\u{24}{formTable.id}|\u{24}{formTable.label}\" name=\"\u{24}{formTable.id}\">\n" +
  "                                <key>\u{24}{formTable.id}</key>\n" +
  "                                <visible>\u{24}{groupModel?.visibleOn}</visible>\n" +
  "                                <body j:list=\"true\">\n" +
  "                                    <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                        <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                    </c:for>\n" +
  "                                </body>\n" +
  "                            </_>\n" +
  "                        </c:for>\n" +
  "                    </items>\n" +
  "                </tabs>\n" +
  "            </source>\n" +
  "        </GenLayoutTabs>\n" +
  "\n" +
  "        <GenFormTable outputMode=\"xjson\">\n" +
  "            <attr name=\"formTable\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{formTable.label}\">\n" +
  "                        <c:script>\n" +
  "                            const groupModel = formModel.getCell(formTable.id);\n" +
  "                        </c:script>\n" +
  "                        <fieldset id=\"\u{24}{formTable.id}\" collapsable=\"\u{24}{formTable.foldable}\"\n" +
  "                                  collapsed=\"\u{24}{formTable.folded}\">\n" +
  "                            <title>@i18n:forms.\u{24}{i18nRoot}.\u{24}{formModel.id}.\u{24}{formTable.id}|\u{24}{formTable.label}</title>\n" +
  "                            <visible>\u{24}{groupModel?.visibleOn}</visible>\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                    <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </fieldset>\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{formTable.id and !formTable.autoId}\">\n" +
  "                        <c:script>\n" +
  "                            const groupModel = formModel.getCell(formTable.id);\n" +
  "                        </c:script>\n" +
  "                        <container id=\"\u{24}{formTable.id}\" direction=\"vertical\">\n" +
  "                            <visible>\u{24}{groupModel?.visibleOn}</visible>\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                    <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </container>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                            <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                        </c:for>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenFormTable>\n" +
  "\n" +
  "        <GenFormRow outputMode=\"xjson\">\n" +
  "            <attr name=\"formRow\"/>\n" +
  "            <attr name=\"rowIndex\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{formRow.colCount == 0}\">\n" +
  "                        <separator name=\"row-\u{24}{rowIndex}\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <!-- flex 行容器：gap-sm 让字段间留出视觉间距；items-stretch 让多列同高；\n" +
  "                             wrapClassName 让行底 margin 与相邻行一致，避免行间过挤。\n" +
  "                             兼容之前 flex 不带 className 的旧写法（_gen 文件）。 -->\n" +
  "                        <flex id=\"row-\u{24}{_.pluck(formRow.cells,'id').join('-')}\"\n" +
  "                              className=\"gap-sm items-stretch erp-form-row\">\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formCell\" items=\"\u{24}{formRow.cells}\">\n" +
  "                                    <thisLib:GenFormCell formCell=\"\u{24}{formCell}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </flex>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenFormRow>\n" +
  "\n" +
  "        <GenFormCell outputMode=\"xjson\">\n" +
  "            <attr name=\"formCell\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{formCell.proxyCell}\">\n" +
  "                        <!-- do nothing-->\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{formCell.type == 'group'}\">\n" +
  "                        <thisLib:GenFormTable formTable=\"\u{24}{formCell.table}\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <thisLib:GenFormSimpleCell formCell=\"\u{24}{formCell}\" xpl:return=\"cell\"/>\n" +
  "                        <c:script>\n" +
  "                            \u{24}out.appendChild(location(),\"_\",cell)\n" +
  "                        </c:script>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenFormCell>\n" +
  "\n" +
  "        <GenFormSimpleCell outputMode=\"none\">\n" +
  "            <attr name=\"formCell\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let cellModel = formModel.getCell(formCell.id);\n" +
  "                    let propMeta = objMeta?.getProp(cellModel?.prop || formCell.id);\n" +
  "                    let rd = formCell.readonly || cellModel?.readonly\n" +
  "                                 || (!cellModel?.custom  and (formModel.editMode == 'update' or formModel.editMode == 'edit') && propMeta && !propMeta?.updatable)\n" +
  "                                 || (!cellModel?.custom and formModel.editMode == 'add' && propMeta && !propMeta?.insertable);\n" +
  "\n" +
  "                    if(!rd and fixedProps?.contains(formCell.id)){\n" +
  "                       rd = true;\n" +
  "                       \u{24}out.appendChild(location(),\"hidden\",{name:formCell.id})\n" +
  "                    }\n" +
  "\n" +
  "                    let mode = cellModel?.editMode || (rd? 'view' : formModel.editMode) || 'view'\n" +
  "                    const labelKey = '@i18n:cell.'+i18nRoot+\".\"+formCell.id+(cellModel?.label ? '' : ',prop.label.'\n" +
  "                           +bizObjName+'.'+propMeta?.name);\n" +
  "                    let label =  labelKey.\u{24}i18n(cellModel?.label || propMeta?.displayName);\n" +
  "\n" +
  "                    let mandatory = formCell.mandatory || cellModel?.mandatory ?? propMeta?.mandatory;\n" +
  "                    if(mode.startsWith('query'))\n" +
  "                        mandatory = formCell.mandatory || cellModel?.mandatory ?? propMeta?.['ui:queryMandatory']\n" +
  "\n" +
  "                    let filterOp = cellModel?.filterOp || propMeta?.['ui:filterOp']\n" +
  "                              || cellModel?.['ui:filterOp'] || propMeta?.['xui:defaultFilterOp']\n" +
  "\n" +
  "                    const placeholderKey = '@i18n:cells.'+i18nRoot+'.'+formCell.id + \".\u{24}placeholder\";\n" +
  "                    let placeholder = cellModel?.placeholder\n" +
  "                    let hint = cellModel?.hint\n" +
  "\n" +
  "                    let cell = {\n" +
  "                        name: (mode.startsWith('query') and !formCell.id.startsWith('v_')?\n" +
  "                                    'filter_' + formCell.id + (filterOp ? '__'+filterOp:'')\n" +
  "                                    : formCell.id),\n" +
  "                        placeholder: placeholder ? placeholderKey.\u{24}i18n(placeholder) :\n" +
  "                            (formCell.hideLabel ? label : null) ,\n" +
  "                        label: formCell.hideLabel? '' : label,\n" +
  "                        required: cellModel?.requiredOn || (mandatory ?  true : null),\n" +
  "                        readOnly: cellModel?.readonlyOn || (rd ? true : null),\n" +
  "                        hint: hint && ('@i18n:cells.'+i18nRoot+\".\"+formCell.id + \".\u{24}hint\").\u{24}i18n(hint),\n" +
  "                        disabled: cellModel?.disabledOn,\n" +
  "                        visible: cellModel?.visibleOn,\n" +
  "                        hiddenFieldPolicy: cellModel?.clearValueOnHidden != null ? { clearValueWhenHidden: cellModel.clearValueOnHidden } : null,\n" +
  "                        flex: cellModel?.columnRatio ?? formModel?.defaultColumnRatio,\n" +
  "                        submitOnChange: cellModel?.submitOnChange ?? formModel?.submitOnChange,\n" +
  "                        desc: cellModel?.desc && ('@i18n:cells.'+i18nRoot+\".\"+formCell.id + \".\u{24}desc\").\u{24}i18n(cellModel.desc)\n" +
  "                    };\n" +
  "\n" +
  "                    if(cellModel){\n" +
  "                        if(cellModel['xui:permissions'])\n" +
  "                           cell['xui:permissions'] = cellModel['xui:permissions'];\n" +
  "                        if(cellModel['xui:roles'])\n" +
  "                           cell['xui:roles'] = cellModel['xui:roles'];\n" +
  "                    }\n" +
  "\n" +
  "                    let cellXpl = cellModel?.genControl;\n" +
  "                    let control = null;\n" +
  "\n" +
  "                    if(cellXpl != null){\n" +
  "                        control = eval(cellXpl,{dispMeta:cellModel,propMeta,bizObjName, objMeta,editMode:mode,mandatory});\n" +
  "                    }else if(cellModel?.view){\n" +
  "                        control = xpl `<thisLib:GenDispView dispMeta=\"\u{24}{cellModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                           mandatory=\"\u{24}{mandatory}\" />`\n" +
  "                    }else{\n" +
  "                        control = xpl `<thisLib:DefaultControl dispMeta=\"\u{24}{cellModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                            mandatory=\"\u{24}{mandatory}\" /> `;\n" +
  "                    }\n" +
  "                    if(control != null){\n" +
  "                        cell.putAll(control);\n" +
  "                        // AMIS → Flux 属性转换\n" +
  "                        if(cell.level != null) {\n" +
  "                            cell.variant = cell.level;\n" +
  "                            cell.level = null;\n" +
  "                        }\n" +
  "                        if(cell.visibleOn != null) {\n" +
  "                            cell.visible = cell.visibleOn;\n" +
  "                            cell.visibleOn = null;\n" +
  "                        }\n" +
  "                        // valueField/labelField 即 flux PickerSchema v3 契约字段（picker-transfer.md），\n" +
  "                        // 不再重命名为 v1 的 valueKey/labelKey（flux 渲染器已移除旧字段）\n" +
  "                        // AMIS validations → Flux 字段级属性\n" +
  "                        if(cell.validations != null) {\n" +
  "                            const v = cell.validations;\n" +
  "                            // AMIS validations 既可以是对象形式也可以是字符串形式（如 \"isRequired\"），\n" +
  "                            // 字符串形态直接按对象取属性会抛 unknown-prop\n" +
  "                                                        try {\n" +
  "                                if(v.isRequired) cell.required = true;\n" +
  "                                if(v.maxLength != null) cell.maxLength = v.maxLength;\n" +
  "                                if(v.minLength != null) cell.minLength = v.minLength;\n" +
  "                                if(v.minimum != null) cell.min = v.minimum;\n" +
  "                                if(v.maximum != null) cell.max = v.maximum;\n" +
  "                                if(v.pattern != null) cell.pattern = v.pattern;\n" +
  "                                if(v.isEmail) cell.format = 'email';\n" +
  "                                if(v.isUrl) cell.format = 'url';\n" +
  "                                if(v.isInt) cell.format = 'integer';\n" +
  "                            } catch (e) {\n" +
  "                                // AMIS 字符串形式 validations（如 \"isRequired\"）：对象属性访问在 String 上会抛错\n" +
  "                                if((v + '').indexOf('isRequired') >= 0) cell.required = true;\n" +
  "                                if((v + '').indexOf('isEmail') >= 0) cell.format = 'email';\n" +
  "                            }\n" +
  "                            cell.validations = null;\n" +
  "                        }\n" +
  "                    }else{\n" +
  "                        cell.type = 'hidden';\n" +
  "                    }\n" +
  "                    return cell;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenFormSimpleCell>\n" +
  "\n" +
  "        <GenGridCols outputMode=\"xjson\">\n" +
  "            <attr name=\"gridModel\" mandatory=\"true\"/>\n" +
  "            <attr name=\"objMeta\" optional=\"true\"/>\n" +
  "            <attr name=\"ignoreCols\" optional=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "            <attr name=\"filterForm\" optional=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"col\" items=\"\u{24}{gridModel.cols}\" index=\"colIndex\">\n" +
  "                    <c:script>\n" +
  "                        if(col.hidden) continue;\n" +
  "                        if(ignoreCols and ignoreCols.contains(col.id)) continue;\n" +
  "                    </c:script>\n" +
  "                    <thisLib:GenGridCol colModel=\"\u{24}{col}\" objMeta=\"\u{24}{objMeta}\" colIndex=\"\u{24}{colIndex}\"\n" +
  "                                        editMode=\"\u{24}{editMode}\" filterForm=\"\u{24}{filterForm}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </GenGridCols>\n" +
  "\n" +
  "        <GenGridCol outputMode=\"xjson\">\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"colModel\"/>\n" +
  "            <attr name=\"colIndex\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "            <attr name=\"filterForm\" optional=\"true\" />\n" +
  "            <attr name=\"gridModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let propMeta = objMeta?.getProp(colModel.prop || colModel.id);\n" +
  "\n" +
  "                    let searchable = null;\n" +
  "                    if(filterForm and propMeta){\n" +
  "                        let formCell = filterForm.getLayoutCellById(propMeta.name);\n" +
  "                        if(formCell)\n" +
  "                           searchable = xpl('thisLib:GenFormSimpleCell',{formCell,formModel:filterForm,fixedProps:null})\n" +
  "                    }\n" +
  "\n" +
  "                    let col = {\n" +
  "                        name:colModel.id,\n" +
  "                        label: '@i18n:col.'+i18nRoot+\".\"+colModel.id+(colModel.label ? '|'+colModel.label : \",prop.label.\"+bizObjName+\".\"+propMeta?.name+\"|\"+propMeta?.displayName),\n" +
  "                        sortable: gridModel.sortable != false and colModel.sortable,\n" +
  "                        width: (colModel.width?.\u{24}isNumber() ? colModel.width.\u{24}parseNumber(): colModel.width) || xpl('thisLib:GetColDefaultWidth',colModel,propMeta),\n" +
  "                        toggled:true,\n" +
  "                        align: colModel.align || xpl('thisLib:GetColDefaultAlign',colModel,propMeta),\n" +
  "                        fixed: colModel.fixed || (colIndex == 0?'left':null),\n" +
  "                        groupName: colModel.groupName,\n" +
  "                        className: colModel.className,\n" +
  "                        labelClassName: colModel.labelClassName,\n" +
  "                        classNameExpr:colModel.classNameExpr,\n" +
  "                        visible: colModel.visibleOn,\n" +
  "                        disabled: colModel.disabledOn,\n" +
  "                        breakpoint: colModel.breakpoint,\n" +
  "                        backgroundScale: colModel['xui:backgroundScale'],\n" +
  "                        searchable: searchable,\n" +
  "                        remark: colModel.desc && ('@i18n:col.'+i18nRoot+\".\"+colModel.id + \".\u{24}desc\").\u{24}i18n(colModel.desc),\n" +
  "                        hint: colModel.hint && ('@i18n:col.'+i18nRoot+\".\"+colModel.id + \".\u{24}hint\").\u{24}i18n(colModel.hint)\n" +
  "                    };\n" +
  "                    if(colModel['xui:permissions'])\n" +
  "                       col['xui:permissions'] = colModel['xui:permissions'];\n" +
  "                    if(colModel['xui:roles'])\n" +
  "                       col['xui:roles'] = colModel['xui:roles'];\n" +
  "\n" +
  "                    let colXpl = colModel.genControl;\n" +
  "                    let control = null;\n" +
  "                    let mode = editMode || colModel.editMode || gridModel.editMode || 'list-view'\n" +
  "                    if(colXpl != null){\n" +
  "                        control = eval(colXpl,{ dispMeta:colModel,objMeta, propMeta,\n" +
  "                              mandatory: colModel.mandatory ?? propMeta?.mandatory,\n" +
  "                            editMode:mode,bizObjName,objMeta});\n" +
  "                    }else if(colModel.view){\n" +
  "                        control = xpl `<thisLib:GenDispView dispMeta=\"\u{24}{colModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                           mandatory=\"\u{24}{colModel.mandatory ?? propMeta.mandatory}\" />`\n" +
  "                    }else{\n" +
  "                        control = xpl `<thisLib:DefaultControl dispMeta=\"\u{24}{colModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                           mandatory=\"\u{24}{colModel.mandatory ?? propMeta.mandatory}\" />`\n" +
  "                    }\n" +
  "                    if(control != null){\n" +
  "                        col.putAll(control);\n" +
  "                    }\n" +
  "                    \u{24}out.appendChild(location(),\"_\",col)\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenGridCol>\n" +
  "\n" +
  "        <GenDispView outputMode=\"none\">\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.web.page.WebPageHelper;\n" +
  "\n" +
  "                    let refView = dispMeta.view;\n" +
  "                </c:script>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{refView.path.endsWith('.view.xml')}\">\n" +
  "                        <c:choose>\n" +
  "                            <when test=\"\u{24}{refView.page}\">\n" +
  "                                <c:collect outputMode=\"xjson\" xpl:return=\"genPage\">\n" +
  "                                    <thisLib:GenPage view=\"\u{24}{refView.path}\" page=\"\u{24}{refView.page}\"/>\n" +
  "                                </c:collect>\n" +
  "                                <c:script>\n" +
  "                                    return WebPageHelper.applyViewOverride(genPage, refView.override);\n" +
  "                                </c:script>\n" +
  "                            </when>\n" +
  "                            <when test=\"\u{24}{refView.grid}\">\n" +
  "                                <c:script>\n" +
  "                                    let genPage;\n" +
  "                                </c:script>\n" +
  "                                <c:choose>\n" +
  "                                    <when test=\"\u{24}{editMode?.endsWith('view')}\">\n" +
  "                                        <thisLib:GenTable view=\"\u{24}{refView.path}\" grid=\"\u{24}{refView.grid}\"\n" +
  "                                                          editMode=\"\u{24}{editMode}\"\n" +
  "                                                          xpl:return=\"genPage\"/>\n" +
  "                                    </when>\n" +
  "                                    <otherwise>\n" +
  "                                        <thisLib:GenInputTable view=\"\u{24}{refView.path}\" grid=\"\u{24}{refView.grid}\"\n" +
  "                                                               editMode=\"\u{24}{editMode}\"\n" +
  "                                                               addable=\"\u{24}{refView.addable}\"\n" +
  "                                                               removable=\"\u{24}{refView.removable}\"\n" +
  "                                                               editable=\"\u{24}{refView.editable}\"\n" +
  "                                                               xpl:return=\"genPage\"/>\n" +
  "                                    </otherwise>\n" +
  "                                </c:choose>\n" +
  "\n" +
  "                                <c:script>\n" +
  "                                    return WebPageHelper.applyViewOverride(genPage, refView.override);\n" +
  "                                </c:script>\n" +
  "                            </when>\n" +
  "                            <when test=\"\u{24}{refView.form}\">\n" +
  "                                <c:throw errorCode=\"nop.err.not-impl\"/>\n" +
  "                            </when>\n" +
  "                            <otherwise>\n" +
  "                                <c:throw errorCode=\"nop.err.invalid-ref-view-config\"/>\n" +
  "                            </otherwise>\n" +
  "                        </c:choose>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <c:script>\n" +
  "                            let basePage = WebPageHelper.internalLoadPage(refView.path);\n" +
  "                            return WebPageHelper.applyViewOverride(basePage, refView.override);\n" +
  "                        </c:script>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenDispView>\n" +
  "\n" +
  "        <GetColDefaultWidth>\n" +
  "            <attr name=\"colModel\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const dataType = propMeta?.stdDataType?.toString();\n" +
  "                if(dataType == 'timestamp')\n" +
  "                    return \"160px\"\n" +
  "            ]]></source>\n" +
  "        </GetColDefaultWidth>\n" +
  "\n" +
  "        <GetColDefaultAlign>\n" +
  "            <attr name=\"colModel\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                if(propMeta?.schema?.domain == 'boolFlag')\n" +
  "                    return \"center\"\n" +
  "            ]]></source>\n" +
  "        </GetColDefaultAlign>\n" +
  "\n" +
  "        <DefaultControl>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.xui.utils.XuiHelper;\n" +
  "                    const tag = XuiHelper.getControlTag(controlLib, dispMeta, propMeta, objMeta,editMode);\n" +
  "                    tag.generateXjson({bizObjName,dispMeta,objMeta,propMeta,editMode,controlLib,mandatory})\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DefaultControl>\n" +
  "\n" +
  "        <NormalizeApi>\n" +
  "            <attr name=\"api\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                if(!api) return null;\n" +
  "\n" +
  "                const _selection = api['gql:selection']?.\u{24}renderTemplateForScope('{@','}',genScope);\n" +
  "                const data = api.withFormData ? genScope.formData : api.data;\n" +
  "                return _.filterNull({...api,\n" +
  "                    url:api.url.\u{24}renderTemplateForScope(\"{@\",\"}\",genScope),\n" +
  "                    selection: _selection,\n" +
  "                    data,\n" +
  "                    includeScope: api['includeScope'] || (data == null ? '*' : null)\n" +
  "                })\n" +
  "            ]]></source>\n" +
  "        </NormalizeApi>\n" +
  "\n" +
  "        <FluxFormDefaultAttrs>\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                const attrs = _.pickNotNull(formModel, [\"className\",\"bodyClassName\",\n" +
  "                    \"submitOnChange\",\"submitOnInit\",\n" +
  "                    \"resetAfterSubmit\",\"reload\",\"target\",\"persistData\",\n" +
  "                    \"persistDataKeys\", \"preventEnterSubmit\",\n" +
  "                    \"labelWidth\", \"submitText\",\n" +
  "                    \"inheritData\", \"promptPageLeave\",\n" +
  "                    \"interval\",\"checkInterval\", \"initCheckInterval\",\n" +
  "                    \"initFetchOn\",\"stopAutoRefreshWhen\",\n" +
  "                     \"rules\"]);\n" +
  "                if(formModel.initFetch != null)\n" +
  "                   attrs.put('autoInit', formModel.initFetch);\n" +
  "                // 默认给所有 flux 表单加 erp-form 标识 class（视觉调试与全局样式覆盖用），\n" +
  "                // 以及 default bodyClassName 移除内边距（在 panel 容器中更紧凑）。\n" +
  "                attrs.put('className', (attrs.className || '') + ' erp-form');\n" +
  "                // 【G-001 + 视觉修复】查询类表单（editMode='query'）缺省水平布局：\n" +
  "                // 让 label 与控件同行，避免上方堆叠；queryForm 的 mode 由 grid_crud.xpl 显式传入，\n" +
  "                // asideFilter 没有显式 mode 时使用此默认。view.xml 可通过 layoutMode 字段覆盖。\n" +
  "                if(formModel.editMode === 'query' && !formModel.layoutMode) {\n" +
  "                    attrs.put('mode', 'horizontal');\n" +
  "                }\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </FluxFormDefaultAttrs>\n" +
  "\n" +
  "        <GetFormDefaultSize>\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                const cellCount = formModel.cellCount;\n" +
  "                if(cellCount < 5)\n" +
  "                   return 'sm';\n" +
  "                return cellCount >= 20 ? 'lg' : 'md'\n" +
  "            ]]></source>\n" +
  "        </GetFormDefaultSize>\n" +
  "\n" +
  "        <FluxPageDefaultAttrs>\n" +
  "            <attr name=\"pageModel\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const attrs = _.pickNotNull(pageModel,[\n" +
  "                    \"name\",\"className\",\n" +
  "                    \"headerClassName\",\"bodyClassName\",\n" +
  "                    \"asideMinWidth\",\"asideMaxWidth\",\n" +
  "                    \"asideSticky\",\"asideClassName\",\n" +
  "                    \"initFetch\",\"interval\",\"silentPolling\",\n" +
  "                    \"stopAutoRefreshWhen\",\"data\"\n" +
  "                ]);\n" +
  "\n" +
  "                function i18n_key(key){\n" +
  "                   return ('@i18n:pages.'+i18nRoot+'.'+pageModel.name+'.'+key).\u{24}i18n(pageModel[key])\n" +
  "                }\n" +
  "                if(pageModel.title)\n" +
  "                    attrs.put('title', i18n_key('title'));\n" +
  "                if(pageModel.subTitle)\n" +
  "                    attrs.put('subTitle', i18n_key('subTitle'));\n" +
  "                if(pageModel.remark)\n" +
  "                    attrs.put('remark',i18n_key('remark'));\n" +
  "                if(pageModel.asideResizor != null)\n" +
  "                    attrs.put('asideResizable', pageModel.asideResizor);\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </FluxPageDefaultAttrs>\n" +
  "\n" +
  "        <FluxGridDefaultAttrs>\n" +
  "            <attr name=\"gridModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                // 仅保留 CrudSchema/BaseSchema 支持的字段，其余 AMIS 残留字段（affixHeader/combineNum/selectable 等）flux 不识别\n" +
  "                const attrs = _.pickNotNull(gridModel, [\"className\"]);\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </FluxGridDefaultAttrs>\n" +
  "\n" +
  "        <GenValidator>\n" +
  "            <attr name=\"metaPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"std/impl_GenValidator.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenValidator>\n" +
  "\n" +
  "        <HiddenAndLabel>\n" +
  "            <attr name=\"hiddenProp\"/>\n" +
  "            <attr name=\"labelProp\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <container>\n" +
  "                    <body>\n" +
  "                        <_hidden name=\"\u{24}{hiddenProp}\"/>\n" +
  "                        <text text=\"\u{24}{'\u{24}'}{\u{24}{labelProp}}\"/>\n" +
  "                    </body>\n" +
  "                </container>\n" +
  "            </source>\n" +
  "        </HiddenAndLabel>\n" +
  "\n" +
  "        <AutoGenerateFilter outputMode=\"xjson\">\n" +
  "            <attr name=\"pageModel\" implicit=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <autoGenerateFilter xpl:if=\"pageModel.autoGenerateFilter\"\n" +
  "                                    columnsNum=\"\u{24}{pageModel.autoGenerateFilter.columnsNum || \u{24}config.var('nop.xui.crud.auto-filter-col-num') || 4}\"\n" +
  "                                    showBtnToolbar=\"\u{24}{pageModel.autoGenerateFilter.showBtnToolbar ?? false}\"\n" +
  "                                    defaultCollapsed=\"\u{24}{pageModel.autoGenerateFilter.defaultCollapsed}\" />\n" +
  "            </source>\n" +
  "        </AutoGenerateFilter>\n" +
  "\n" +
  "        <NormalizeAction outputMode=\"none\">\n" +
  "            <attr name=\"action\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.api.core.exceptions.NopException;\n" +
  "\n" +
  "                let result = _.delete({...action}, ['actionType','type','actions','api','dialog','drawer','feedback','confirmText','messages','initApi','onEvent','content','link','url','blank','copyFormat','target','iconOnly','level','visibleOn']);\n" +
  "\n" +
  "                const iconOnly = action.iconOnly && action.icon;\n" +
  "                result.label = iconOnly ? null : action.label;\n" +
  "                result.icon = action.icon;\n" +
  "                // AMIS level → Flux variant\n" +
  "                result.variant = iconOnly ? null : action.level;\n" +
  "                result.tooltip = iconOnly ? action.label : null;\n" +
  "                // AMIS visibleOn → Flux visible (表达式，控制是否渲染)\n" +
  "                if(action.visibleOn != null) {\n" +
  "                    result.visible = action.visibleOn;\n" +
  "                }\n" +
  "\n" +
  "                if(action.onClick != null){\n" +
  "                    result.onClick = action.onClick;\n" +
  "                    return _.filterNull(result);\n" +
  "                }\n" +
  "\n" +
  "                let actionType = action.actionType;\n" +
  "                if(!actionType){\n" +
  "                    if(action.dialog) actionType = 'dialog';\n" +
  "                    else if(action.drawer) actionType = 'drawer';\n" +
  "                    else actionType = 'ajax';\n" +
  "                }\n" +
  "\n" +
  "                let scope = genScope || {};\n" +
  "                let then = [];\n" +
  "\n" +
  "                let whenGuard = null;\n" +
  "                if(action.confirmText && actionType != 'ajax' && !action.api){\n" +
  "                    whenGuard = { message: action.confirmText };\n" +
  "                }\n" +
  "\n" +
  "                if(actionType == 'ajax' || action.api){\n" +
  "                    let api = action.api;\n" +
  "                    if(api){\n" +
  "                        const data = api.withFormData ? scope.formData : api.data;\n" +
  "                        const includeScope = api['includeScope'] || (data == null ? '*' : null);\n" +
  "                        then.push(_.filterNull({\n" +
  "                            action: 'ajax',\n" +
  "                            args: _.filterNull({\n" +
  "                                url: api.url.\u{24}renderTemplateForScope('{@','}',scope),\n" +
  "                                \"selection\": api['gql:selection']?.\u{24}renderTemplateForScope('{@','}',scope),\n" +
  "                                method: api.method,\n" +
  "                                data,\n" +
  "                                includeScope\n" +
  "                            }),\n" +
  "                            // flux 原生支持：confirmText 执行前确认；messages 自动成功/失败 toast\n" +
  "                            confirmText: action.confirmText,\n" +
  "                            messages: action.messages?.success || action.messages?.failed\n" +
  "                                        ? _.pickNotNull(action.messages, ['success','failed']) : null,\n" +
  "                            then:[{action: 'refreshNearest'}]\n" +
  "                        }));\n" +
  "                    }\n" +
  "                } else if(actionType == 'dialog'){\n" +
  "                    let dialog = xpl('thisLib:LoadPage', action.dialog.page, action.dialog, scope.fixedProps);\n" +
  "                    let args = _.delete({...dialog}, ['page','name']);\n" +
  "                    if (!args.onSubmitSuccess) {\n" +
  "                        args.onSubmitSuccess = [{ action: 'refreshNearest' }];\n" +
  "                    }\n" +
  "                    then.push({ action: 'openDialog', args });\n" +
  "                } else if(actionType == 'drawer'){\n" +
  "                    let drawer = xpl('thisLib:LoadPage', (action.drawer||action.dialog).page,\n" +
  "                                    action.drawer||action.dialog, scope.fixedProps);\n" +
  "                    let args = _.delete({...drawer}, ['page','name']);\n" +
  "                    if (args.onSubmitSuccess) {\n" +
  "                        if (!args.onSubmitSuccess.some(a => a?.action == 'refreshNearest')) {\n" +
  "                            args.onSubmitSuccess.push({ action: 'refreshNearest' });\n" +
  "                        }\n" +
  "                    } else {\n" +
  "                        args.onSubmitSuccess = [{ action: 'refreshNearest' }];\n" +
  "                    }\n" +
  "                    then.push({ action: 'openDrawer', args });\n" +
  "                } else if(actionType == 'reload'){\n" +
  "                    then.push({ action: 'refreshNearest' });\n" +
  "                } else if(actionType == 'close' || actionType == 'cancel'){\n" +
  "                    then.push({ action: 'closeSurface' });\n" +
  "                } else if(actionType == 'copy'){\n" +
  "                    then.push({ action: 'setValue', args: _.filterNull({ path: action.copyFormat, value: action.content }) });\n" +
  "                } else if(actionType == 'toast'){\n" +
  "                    then.push({ action: 'showToast', args: _.filterNull({ message: action.content, level: action.level }) });\n" +
  "                } else if(actionType == 'link'){\n" +
  "                    then.push({ action: 'navigate', args: { url: action.link } });\n" +
  "                } else if(actionType == 'url'){\n" +
  "                    then.push({ action: 'navigate', args: _.filterNull({ url: action.url, replace: action.blank, back: action.back }) });\n" +
  "                } else if(actionType == 'submit'){\n" +
  "                    then.push({ action: 'submitForm' });\n" +
  "                } else if(actionType == 'custom'){\n" +
  "                    // custom action: skip if no onClick, otherwise pass through existing onClick\n" +
  "                    if(!action.onClick){\n" +
  "                        // no-op, silently skip\n" +
  "                    }\n" +
  "                } else {\n" +
  "                    throw new NopScriptError(\"nop.err.web.unsupported-action-type\").param(\"actionType\", actionType);\n" +
  "                }\n" +
  "\n" +
  "                if(action.feedback?.page){\n" +
  "                    let fb = xpl('thisLib:LoadPage', action.feedback.page, action.feedback);\n" +
  "                    let args = _.delete({...fb}, ['page','name']);\n" +
  "                    then.push({ action: 'openDialog', args });\n" +
  "                }\n" +
  "\n" +
  "                if(whenGuard){\n" +
  "                    result.onClick = { action: 'confirm', args: { message: whenGuard.message }, then };\n" +
  "                } else {\n" +
  "                    result.onClick = then.length == 1 ? then[0] : { then };\n" +
  "                }\n" +
  "\n" +
  "                return _.filterNull(result);\n" +
  "            ]]></source>\n" +
  "        </NormalizeAction>\n" +
  "\n" +
  "        <GenAction outputMode=\"xjson\" ignoreUnknownAttrs=\"true\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"genScope\" optional=\"true\"/>\n" +
  "            <slot name=\"default\" slotType=\"node\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "                    const node = slot_default.cloneInstance();\n" +
  "                    node.removeAttr('view');\n" +
  "                    node.removeAttr('genScope');\n" +
  "                    node.setTagName('action');\n" +
  "\n" +
  "                    const xdef = SchemaLoader.loadXDefinition('/nop/schema/xui/action.xdef');\n" +
  "                    SchemaLoader.validateNode(node,xdef,true);\n" +
  "                </c:script>\n" +
  "                <action xpl:attrs=\"\u{24}{xpl('thisLib:NormalizeAction',node.toXJson(),null)}\"/>\n" +
  "            </source>\n" +
  "        </GenAction>\n" +
  "\n" +
  "        <GenActions outputMode=\"xjson\">\n" +
  "            <attr name=\"actions\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"action\" items=\"\u{24}{actions}\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{action.type == 'actionGroup'}\">\n" +
  "                            <dropdown-button id=\"\u{24}{action.id}\"\n" +
  "                                             xpl:attrs=\"_.delete({...action,\n" +
  "                                             variant:action.level,\n" +
  "                                             items:action.actions.map(a=>{...xpl('thisLib:NormalizeAction',a,genScope),type:'button'})},\n" +
  "                                             ['type','actions','level'])\"/>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <button id=\"\u{24}{action.id}\" xpl:attrs=\"xpl('thisLib:NormalizeAction',action,genScope)\"/>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </GenActions>\n" +
  "\n" +
  "        <LoadPage outputMode=\"none\">\n" +
  "            <attr name=\"page\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dialog\" optional=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "               import io.nop.core.resource.ResourceHelper;\n" +
  "               import io.nop.web.page.WebPageHelper;\n" +
  "\n" +
  "               const fluxMode = WebPageHelper.isFluxMode();\n" +
  "\n" +
  "               const dlgProps = _.pickNotNull(dialog,[\"closeOnEsc\",\"closeOnOutside\",\"size\",\"height\",\n" +
  "                    \"width\",\"showCloseButton\",\"actions\",\"title\",\"closeOnSubmit\"]) || {};\n" +
  "               // 对话框/抽屉/feedback 默认提交成功后自动关闭（AMIS closeOnSubmit 语义，flux runtime\n" +
  "               // 在 surface 的 submit:success hook 后自动 closeSurface，Enter 提交与按钮提交统一生效）；\n" +
  "               // 显式 closeOnSubmit=false 可覆盖为提交后保持打开。\n" +
  "               if(dlgProps.closeOnSubmit == null)\n" +
  "                   dlgProps.closeOnSubmit = true;\n" +
  "               if(dlgProps?.actions?.length > 0){\n" +
  "                   dlgProps.actions = dlgProps.actions.map(a=>xpl('thisLib:NormalizeAction',a,{}));\n" +
  "               }else{\n" +
  "                   dlgProps.remove('actions');\n" +
  "               }\n" +
  "               if(dialog?.noActions)\n" +
  "                   dlgProps.actions = []\n" +
  "\n" +
  "               if(page.endsWith('.page.yaml')){\n" +
  "                  let absPath = viewModel.resourcePath().\u{24}absolutePath(page);\n" +
  "                  // Flux 模式优先回退到同目录同名 flux.yaml\n" +
  "                  if(fluxMode){\n" +
  "                     let fluxPath = WebPageHelper.toFluxPagePath(absPath);\n" +
  "                     if(fluxPath && ResourceHelper.resolve(fluxPath).exists())\n" +
  "                        absPath = fluxPath;\n" +
  "                  }\n" +
  "                  const pageJson = { 'x:extends': absPath,...dlgProps};\n" +
  "                  if(dialog?.data){\n" +
  "                     pageJson.data = dialog.data\n" +
  "                  }\n" +
  "                  return pageJson;\n" +
  "               }\n" +
  "\n" +
  "               let path = viewModel.resourcePath().\u{24}filePath().\u{24}appendPath(page+'.page.yaml')\n" +
  "               // Flux 模式优先回退到同目录同名 flux.yaml\n" +
  "               if(fluxMode){\n" +
  "                  let fluxPath = WebPageHelper.toFluxPagePath(path);\n" +
  "                  if(fluxPath && ResourceHelper.resolve(fluxPath).exists())\n" +
  "                     return { 'x:extends': fluxPath, ...dlgProps}\n" +
  "               }\n" +
  "               const resource = ResourceHelper.resolve(path);\n" +
  "               if(resource.exists()){\n" +
  "                  return  { 'x:extends': path, ...dlgProps}\n" +
  "               }\n" +
  "\n" +
  "               const gen = xpl `<c:collect outputMode=\"xjson\">\n" +
  "                                  <thisLib:GenPage view=\"\u{24}{viewModel.resourcePath()}\" page=\"\u{24}{page}\" fixedProps=\"\u{24}{fixedProps}\" />\n" +
  "                               </c:collect>`\n" +
  "               if(dlgProps != null)\n" +
  "                   gen.putAll(dlgProps);\n" +
  "               if(dialog?.data){\n" +
  "                   gen.put('data',{...gen.data,...dialog.data})\n" +
  "               }\n" +
  "               return gen;\n" +
  "            ]]></source>\n" +
  "        </LoadPage>\n" +
  "\n" +
  "        <GenInputTable outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\"/>\n" +
  "            <attr name=\"grid\" mandatory=\"true\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "            <attr name=\"removable\" optional=\"true\"/>\n" +
  "            <attr name=\"addable\" optional=\"true\"/>\n" +
  "            <attr name=\"editable\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"flux-web/init_grid_gen_scope.xpl\"/>\n" +
  "                <array-editor removable=\"\u{24}{removable ?? gridModel['ui:removable']?.\u{24}toBoolean() ?? true}\"\n" +
  "                             addable=\"\u{24}{addable ?? gridModel['ui:addable']?.\u{24}toBoolean() ?? true}\"\n" +
  "                             editable=\"\u{24}{editable ?? gridModel['ui:editable']?.\u{24}toBoolean() ?? true}\"\n" +
  "                             showIndex=\"@:true\">\n" +
  "                    <columns j:list=\"true\">\n" +
  "                        <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                    </columns>\n" +
  "                </array-editor>\n" +
  "            </source>\n" +
  "        </GenInputTable>\n" +
  "\n" +
  "        <GenTable outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\"/>\n" +
  "            <attr name=\"grid\" mandatory=\"true\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"flux-web/init_grid_gen_scope.xpl\"/>\n" +
  "                <table>\n" +
  "                    <columns j:list=\"true\">\n" +
  "                        <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                    </columns>\n" +
  "                </table>\n" +
  "            </source>\n" +
  "        </GenTable>\n" +
  "\n" +
  "        <FluxTabsDefaultAttrs outputMode=\"none\">\n" +
  "            <attr name=\"pageModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return _.pickNotNull(pageModel,[\"tabsMode\", \"tabsClassName\",\n" +
  "                \"closeable\", \"draggable\", \"mountOnEnter\",\"unmountOnExit\"])\n" +
  "            ]]></source>\n" +
  "        </FluxTabsDefaultAttrs>\n" +
  "\n" +
  "        <FluxTabDefaultAttrs outputMode=\"none\">\n" +
  "            <attr name=\"tabModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                const attrs = _.pickNotNull(tabModel,[\"icon\", \"title\",\"iconPosition\",\"name\",\n" +
  "                    \"unmountOnExit\", \"hash\",\"reload\", \"className\", \"disabled\"]);\n" +
  "                // Flux TabsItemSchema 用 key/value 定位激活 tab；key 来自 tab 的 name\n" +
  "                attrs.key = tabModel.name;\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </FluxTabDefaultAttrs>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_20
let xlib_text_20 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "\n" +
  "        <GenValidator>\n" +
  "            <attr name=\"metaPath\" stdDomain=\"v-path\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"std/impl_GenValidator.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenValidator>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_21
let xlib_text_21 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "\n" +
  "        <DefaultViewGenExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "            </source>\n" +
  "        </DefaultViewGenExtends>\n" +
  "\n" +
  "        <DefaultViewPostExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    let renderMode = \u{24}config.var('nop.web.render-mode', 'amis');\n" +
  "                    if (renderMode == 'flux') {\n" +
  "                        let child = _dsl_root.childByTag('controlLib');\n" +
  "                        if (child != null) {\n" +
  "                            child.content('/nop/web/xlib/flux-control.xlib');\n" +
  "                        }\n" +
  "                    }\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DefaultViewPostExtends>\n" +
  "\n" +
  "        <GenViewFromMeta outputMode=\"node\">\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                根据XDef元模型定义自动生成编辑所用的XView模型\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"view-gen/impl_GenFromMeta.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenViewFromMeta>\n" +
  "\n" +
  "        <GenForm outputMode=\"node\">\n" +
  "            <attr name=\"schema\" mandatory=\"true\"/>\n" +
  "            <attr name=\"formId\" mandatory=\"true\"/>\n" +
  "            <description>\n" +
  "                根据schema元模型定义自动生成编辑所用的表单模型\n" +
  "            </description>\n" +
  "\n" +
  "\n" +
  "            <source>\n" +
  "                <form id=\"\u{24}{formId}\" editMode=\"edit\">\n" +
  "                    <layout>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{schema.props}\">\n" +
  "                            <c:script>\n" +
  "                                if(prop.internal) continue;\n" +
  "                                if(prop.name == 'id' &amp;&amp; prop.tagSet?.contains('seq-default')) continue;\n" +
  "                            </c:script>\n" +
  "                            \u{24}{prop.name}[\u{24}{prop.displayName || prop.name}]\n" +
  "                        </c:for>\n" +
  "                    </layout>\n" +
  "\n" +
  "                    <cells>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{schema.props}\">\n" +
  "                            <cell id=\"\u{24}{prop.name}\" label=\"\u{24}{prop.displayName || prop.name}\"\n" +
  "                                  mandatory=\"\u{24}{prop.mandatory?true:null}\" stdDomain=\"\u{24}{prop.schema.stdDomain}\" dict=\"\u{24}{prop.schema.dict}\">\n" +
  "                            </cell>\n" +
  "                        </c:for>\n" +
  "                    </cells>\n" +
  "                </form>\n" +
  "            </source>\n" +
  "        </GenForm>\n" +
  "\n" +
  "        <GenGrid outputMode=\"node\">\n" +
  "            <attr name=\"schema\" mandatory=\"true\"/>\n" +
  "            <attr name=\"gridId\" mandatory=\"true\"/>\n" +
  "            <description>\n" +
  "                根据schema元模型定义自动生成编辑所用的表格模型\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <grid id=\"\u{24}{gridId}\" editMode=\"edit\">\n" +
  "                    <cols>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{schema.props}\">\n" +
  "                            <col id=\"\u{24}{prop.name}\" label=\"\u{24}{prop.displayName || prop.name}\" xdsl:abstract=\"\u{24}{prop.internal?true:null}\"\n" +
  "                                 mandatory=\"\u{24}{prop.mandatory?true:null}\" stdDomain=\"\u{24}{prop.schema.stdDomain}\" dict=\"\u{24}{prop.schema.dict}\">\n" +
  "                            </col>\n" +
  "                        </c:for>\n" +
  "                    </cols>\n" +
  "                </grid>\n" +
  "            </source>\n" +
  "        </GenGrid>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_22
let xlib_text_22 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "      xmlns:thisLib=\"thisLib\" xmlns:c=\"c\" xmlns:j=\"j\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "    <x:post-extends>\n" +
  "        <c:include src=\"web/impl_flux_mode.xpl\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <tags>\n" +
  "        <GenPage outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"page\" mandatory=\"true\" type=\"String\"/>\n" +
  "            <attr name=\"forPicker\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"web/impl_GenPage.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenPage>\n" +
  "\n" +
  "        <GenPageDefault outputMode=\"xjson\">\n" +
  "            <attr name=\"viewModel\" mandatory=\"true\" implicit=\"true\"/>\n" +
  "            <attr name=\"pageModel\" mandatory=\"true\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\" />\n" +
  "            <attr name=\"controlLib\" implicit=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:throw errorCode=\"nop.err.web.unknown-page-type\" params=\"\u{24}{{type:pageModel.type}}\"/>\n" +
  "            </source>\n" +
  "        </GenPageDefault>\n" +
  "\n" +
  "        <GenForm outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"form\" mandatory=\"true\" type=\"string\"/>\n" +
  "            <attr name=\"skipForm\" optional=\"true\" type=\"boolean\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <slot name=\"default\" outputMode=\"xjson\">\n" +
  "                <arg name=\"objMeta\"/>\n" +
  "                <arg name=\"formModel\"/>\n" +
  "                <arg name=\"formSelection\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"web/impl_GenForm.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenForm>\n" +
  "\n" +
  "        <GenFormImpl outputMode=\"xjson\">\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"skipForm\" optional=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <form name=\"\u{24}{formModel.id}\" xpl:attrs=\"xpl('thisLib:FormDefaultAttrs',formModel)\"\n" +
  "                      xpl:skipIf=\"skipForm\">\n" +
  "\n" +
  "                    <thisLib:GenFormBody formModel=\"\u{24}{formModel}\" objMeta=\"\u{24}{objMeta}\"/>\n" +
  "                </form>\n" +
  "            </source>\n" +
  "        </GenFormImpl>\n" +
  "\n" +
  "        <GenGrid outputMode=\"xjson\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"grid\" mandatory=\"true\" type=\"string\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"web/impl_GenGrid.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenGrid>\n" +
  "\n" +
  "        <GenGridImpl outputMode=\"xjson\">\n" +
  "            <attr name=\"gridModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"ignoreCols\" implicit=\"true\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <crud xpl:attrs=\"xpl('thisLib:GridDefaultAttrs', gridModel)\"\n" +
  "                      syncLocation=\"@:false\">\n" +
  "                    <initApi xpl:attrs=\"xpl('thisLib:NormalizeApi',gridModel.initApi,genScope)\"\n" +
  "                             xpl:if=\"gridModel.initApi\"/>\n" +
  "                    <api xpl:attrs=\"xpl('thisLib:NormalizeApi',gridModel.api,genScope)\"/>\n" +
  "\n" +
  "                    <saveOrderApi xpl:attrs=\"xpl('thisLib:NormalizeApi',gridModel.saveOrderApi,genScope)\"\n" +
  "                                  xpl:if=\"gridModel.saveOrderApi\"/>\n" +
  "\n" +
  "\n" +
  "                    <columns j:list=\"true\">\n" +
  "                        <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" ignoreCols=\"\u{24}{ignoreCols}\"/>\n" +
  "                    </columns>\n" +
  "                </crud>\n" +
  "            </source>\n" +
  "        </GenGridImpl>\n" +
  "\n" +
  "        <GenAction outputMode=\"xjson\" ignoreUnknownAttrs=\"true\">\n" +
  "            <attr name=\"view\" mandatory=\"true\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"genScope\" optional=\"true\"/>\n" +
  "            <slot name=\"default\" slotType=\"node\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "\n" +
  "                    const node = slot_default.cloneInstance();\n" +
  "                    node.removeAttr('view');\n" +
  "                    node.removeAttr('genScope');\n" +
  "                    node.setTagName('action');\n" +
  "\n" +
  "                    const xdef = SchemaLoader.loadXDefinition('/nop/schema/xui/action.xdef');\n" +
  "                    SchemaLoader.validateNode(node,xdef,true);\n" +
  "                </c:script>\n" +
  "                <action xpl:attrs=\"\u{24}{xpl('thisLib:NormalizeAction',node.toXJson(),null)}\"/>\n" +
  "            </source>\n" +
  "        </GenAction>\n" +
  "\n" +
  "        <!--\n" +
  "        根据layout配置生成form的body部分\n" +
  "        -->\n" +
  "        <GenFormBody outputMode=\"xjson\">\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <body j:list=\"true\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{formModel.layoutControl=='tabs'}\">\n" +
  "                            <thisLib:GenLayoutTabs layoutGroups=\"\u{24}{formModel?.layout?.groups}\" id=\"\u{24}{formModel.id}-tabs\"/>\n" +
  "                        </when>\n" +
  "                        <when test=\"\u{24}{formModel?.layout?.simpleTable}\">\n" +
  "                            <thisLib:GenFormTable formTable=\"\u{24}{formModel?.layout?.firstTable}\"/>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <thisLib:GenLayoutGroups layoutGroups=\"\u{24}{formModel?.layout?.groups}\"/>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </body>\n" +
  "            </source>\n" +
  "        </GenFormBody>\n" +
  "\n" +
  "        <GenAccordion outputMode=\"xjson\">\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "            <source>\n" +
  "                <collapse-group activeKey=\"\u{24}{['1']}\" id=\"\u{24}{formModel.id}\">\n" +
  "                    <thisLib:GenAccordionBody layoutGroups=\"\u{24}{formModel?.layout?.groups}\"/>\n" +
  "                </collapse-group>\n" +
  "            </source>\n" +
  "        </GenAccordion>\n" +
  "\n" +
  "        <GenAccordionBody outputMode=\"xjson\">\n" +
  "            <attr name=\"layoutGroups\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <body>\n" +
  "                    <c:for var=\"formTable\" items=\"\u{24}{layoutGroups}\" index=\"index\">\n" +
  "                        <collapse key=\"\u{24}{index}\" header=\"\u{24}{formTable.label}\" id=\"\u{24}{formTable.id || 'collapse-'+index}\">\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                    <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </collapse>\n" +
  "                    </c:for>\n" +
  "                </body>\n" +
  "            </source>\n" +
  "        </GenAccordionBody>\n" +
  "\n" +
  "        <GenLayoutGroups outputMode=\"xjson\">\n" +
  "            <attr name=\"layoutGroups\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"group\" items=\"\u{24}{layoutGroups}\">\n" +
  "                    <thisLib:GenFormTable formTable=\"\u{24}{group}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "\n" +
  "        </GenLayoutGroups>\n" +
  "\n" +
  "        <GenLayoutTabs outputMode=\"xjson\">\n" +
  "            <attr name=\"layoutGroups\"/>\n" +
  "            <attr name=\"id\" optional=\"true\" />\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <tabs id=\"\u{24}{id}\">\n" +
  "                    <tabs j:list=\"true\">\n" +
  "                        <c:for var=\"formTable\" items=\"\u{24}{layoutGroups}\">\n" +
  "                            <c:script>\n" +
  "                                const groupModel = formModel.getCell(formTable.id);\n" +
  "                            </c:script>\n" +
  "\n" +
  "                            <_ title=\"@i18n:forms.\u{24}{i18nRoot}.\u{24}{formModel.id}.\u{24}{formTable.id}|\u{24}{formTable.label}\" name=\"\u{24}{formTable.id}\">\n" +
  "                                <visibleOn>\u{24}{groupModel?.visibleOn}</visibleOn>\n" +
  "                                <tab j:list=\"true\">\n" +
  "                                    <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                        <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                    </c:for>\n" +
  "                                </tab>\n" +
  "                            </_>\n" +
  "                        </c:for>\n" +
  "                    </tabs>\n" +
  "                </tabs>\n" +
  "            </source>\n" +
  "\n" +
  "        </GenLayoutTabs>\n" +
  "\n" +
  "        <GenFormTable outputMode=\"xjson\">\n" +
  "            <attr name=\"formTable\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{formTable.label}\">\n" +
  "                        <c:script>\n" +
  "                            const groupModel = formModel.getCell(formTable.id);\n" +
  "                        </c:script>\n" +
  "                        <fieldSet id=\"\u{24}{formTable.id}\" collapsable=\"\u{24}{formTable.foldable}\"\n" +
  "                                  collapsed=\"\u{24}{formTable.folded}\">\n" +
  "                            <title>@i18n:forms.\u{24}{i18nRoot}.\u{24}{formModel.id}.\u{24}{formTable.id}|\u{24}{formTable.label}</title>\n" +
  "                            <visibleOn>\u{24}{groupModel?.visibleOn}</visibleOn>\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                    <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </fieldSet>\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{formTable.id and !formTable.autoId}\">\n" +
  "                        <c:script>\n" +
  "                            const groupModel = formModel.getCell(formTable.id);\n" +
  "                        </c:script>\n" +
  "                        <group id=\"\u{24}{formTable.id}\" direction=\"vertical\">\n" +
  "                            <visibleOn>\u{24}{groupModel?.visibleOn}</visibleOn>\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                                    <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </group>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <c:for var=\"formRow\" items=\"\u{24}{formTable.rows}\" index=\"rowIndex\">\n" +
  "                            <thisLib:GenFormRow formRow=\"\u{24}{formRow}\" rowIndex=\"\u{24}{rowIndex}\"/>\n" +
  "                        </c:for>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenFormTable>\n" +
  "\n" +
  "        <GenFormRow outputMode=\"xjson\">\n" +
  "            <attr name=\"formRow\"/>\n" +
  "            <attr name=\"rowIndex\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{formRow.colCount == 0}\">\n" +
  "                        <divider name=\"row-\u{24}{rowIndex}\"/>\n" +
  "                    </when>\n" +
  "<!--                    <when test=\"\u{24}{formRow.colCount == 1}\">-->\n" +
  "<!--                        <thisLib:GenFormCell formCell=\"\u{24}{formRow.getCell(0)}\"/>-->\n" +
  "<!--                    </when>-->\n" +
  "                    <otherwise>\n" +
  "                        <group id=\"row-\u{24}{_.pluck(formRow.cells,'id').join('-')}\">\n" +
  "                            <body>\n" +
  "                                <c:for var=\"formCell\" items=\"\u{24}{formRow.cells}\">\n" +
  "                                    <thisLib:GenFormCell formCell=\"\u{24}{formCell}\"/>\n" +
  "                                </c:for>\n" +
  "                            </body>\n" +
  "                        </group>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenFormRow>\n" +
  "\n" +
  "        <GenFormCell outputMode=\"xjson\">\n" +
  "            <attr name=\"formCell\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{formCell.proxyCell}\">\n" +
  "                        <!-- do nothing-->\n" +
  "                    </when>\n" +
  "                    <when test=\"\u{24}{formCell.type == 'group'}\">\n" +
  "                        <thisLib:GenFormTable formTable=\"\u{24}{formCell.table}\"/>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <thisLib:GenFormSimpleCell formCell=\"\u{24}{formCell}\" xpl:return=\"cell\"/>\n" +
  "                        <c:script>\n" +
  "                            \u{24}out.appendChild(location(),\"_\",cell)\n" +
  "                        </c:script>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenFormCell>\n" +
  "\n" +
  "        <GenFormSimpleCell outputMode=\"none\">\n" +
  "            <attr name=\"formCell\"/>\n" +
  "            <attr name=\"formModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" implicit=\"true\" optional=\"true\" stdDomain=\"csv-set\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let cellModel = formModel.getCell(formCell.id);\n" +
  "                    let propMeta = objMeta?.getProp(cellModel?.prop || formCell.id);\n" +
  "                    let rd = formCell.readonly || cellModel?.readonly\n" +
  "                                 || (!cellModel?.custom  and (formModel.editMode == 'update' or formModel.editMode == 'edit') && propMeta && !propMeta?.updatable)\n" +
  "                                 || (!cellModel?.custom and formModel.editMode == 'add' && propMeta && !propMeta?.insertable);\n" +
  "\n" +
  "                    // 在编辑关联表时会明确指定字段的值固定，此时自动输出hidden字段\n" +
  "                    if(!rd and fixedProps?.contains(formCell.id)){\n" +
  "                       rd = true;\n" +
  "                       \u{24}out.appendChild(location(),\"hidden\",{name:formCell.id})\n" +
  "                    }\n" +
  "\n" +
  "                    let mode = cellModel?.editMode || (rd? 'view' : formModel.editMode) || 'view'\n" +
  "                    const labelKey = '@i18n:cell.'+i18nRoot+\".\"+formCell.id+(cellModel?.label ? '' : ',prop.label.'\n" +
  "                           +bizObjName+'.'+propMeta?.name);\n" +
  "                    let label =  labelKey.\u{24}i18n(cellModel?.label || propMeta?.displayName);\n" +
  "\n" +
  "                    let mandatory = formCell.mandatory || cellModel?.mandatory ?? propMeta?.mandatory;\n" +
  "                    if(mode.startsWith('query'))\n" +
  "                        mandatory = formCell.mandatory || cellModel?.mandatory ?? propMeta?.['ui:queryMandatory']\n" +
  "\n" +
  "                    let filterOp = cellModel?.filterOp || propMeta?.['ui:filterOp']\n" +
  "                              || cellModel?.['ui:filterOp'] || propMeta?.['xui:defaultFilterOp']\n" +
  "\n" +
  "                    const placeholderKey = '@i18n:cells.'+i18nRoot+'.'+formCell.id + \".\u{24}placeholder\";\n" +
  "                    let placeholder = cellModel?.placeholder\n" +
  "                    let hint = cellModel?.hint\n" +
  "\n" +
  "                    let cell = {\n" +
  "                        name: (mode.startsWith('query') and !formCell.id.startsWith('v_')?\n" +
  "                                    'filter_' + formCell.id + (filterOp ? '__'+filterOp:'')\n" +
  "                                    : formCell.id),\n" +
  "                        // 不显示label的时候，以label为placeholder\n" +
  "                        placeholder: placeholder ? placeholderKey.\u{24}i18n(placeholder) :\n" +
  "                            (formCell.hideLabel ? label : null) ,\n" +
  "                        label: formCell.hideLabel? false : label,\n" +
  "                        required: mandatory ?  true : null,\n" +
  "                        hint: hint && ('@i18n:cells.'+i18nRoot+\".\"+formCell.id + \".\u{24}hint\").\u{24}i18n(hint),\n" +
  "                        disabledOn: cellModel?.disabledOn,\n" +
  "                        visibleOn: cellModel?.visibleOn,\n" +
  "                        staticOn: cellModel?.readonlyOn,\n" +
  "                        requiredOn: cellModel?.requiredOn,\n" +
  "                        clearValueOnHidden: cellModel?.clearValueOnHidden,\n" +
  "                        columnRatio: cellModel?.columnRatio ?? formModel?.defaultColumnRatio,\n" +
  "                        submitOnChange: cellModel?.submitOnChange ?? formModel?.submitOnChange,\n" +
  "                        desc: cellModel?.desc && ('@i18n:cells.'+i18nRoot+\".\"+formCell.id + \".\u{24}desc\").\u{24}i18n(cellModel.desc)\n" +
  "                    };\n" +
  "\n" +
  "                    if(cellModel){\n" +
  "                        if(cellModel['xui:permissions'])\n" +
  "                           cell['xui:permissions'] = cellModel['xui:permissions'];\n" +
  "                        if(cellModel['xui:roles'])\n" +
  "                           cell['xui:roles'] = cellModel['xui:roles'];\n" +
  "                    }\n" +
  "\n" +
  "                    let cellXpl = cellModel?.genControl;\n" +
  "                    let control = null;\n" +
  "\n" +
  "                    if(cellXpl != null){\n" +
  "                        control = eval(cellXpl,{dispMeta:cellModel,propMeta,bizObjName, objMeta,editMode:mode,mandatory});\n" +
  "                    }else if(cellModel?.view){\n" +
  "                        control = xpl `<thisLib:GenDispView dispMeta=\"\u{24}{cellModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                           mandatory=\"\u{24}{mandatory}\" />`\n" +
  "                    }else{\n" +
  "                        control = xpl `<thisLib:DefaultControl dispMeta=\"\u{24}{cellModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                            mandatory=\"\u{24}{mandatory}\" /> `;\n" +
  "                    }\n" +
  "                    if(control != null){\n" +
  "                        cell.putAll(control);\n" +
  "                    }\n" +
  "                    return cell;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenFormSimpleCell>\n" +
  "\n" +
  "        <GenGridCols outputMode=\"xjson\">\n" +
  "            <attr name=\"gridModel\" mandatory=\"true\"/>\n" +
  "            <attr name=\"objMeta\" optional=\"true\"/>\n" +
  "            <attr name=\"ignoreCols\" optional=\"true\"/>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "            <attr name=\"filterForm\" optional=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"col\" items=\"\u{24}{gridModel.cols}\" index=\"colIndex\">\n" +
  "                    <c:script>\n" +
  "                        if(col.hidden) continue;\n" +
  "                        if(ignoreCols and ignoreCols.contains(col.id)) continue;\n" +
  "                    </c:script>\n" +
  "                    <thisLib:GenGridCol colModel=\"\u{24}{col}\" objMeta=\"\u{24}{objMeta}\" colIndex=\"\u{24}{colIndex}\"\n" +
  "                                        editMode=\"\u{24}{editMode}\" filterForm=\"\u{24}{filterForm}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </GenGridCols>\n" +
  "\n" +
  "        <GenGridCol outputMode=\"xjson\">\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "            <attr name=\"colModel\"/>\n" +
  "            <attr name=\"colIndex\"/>\n" +
  "            <attr name=\"objMeta\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "            <attr name=\"filterForm\" optional=\"true\" />\n" +
  "            <attr name=\"gridModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let propMeta = objMeta?.getProp(colModel.prop || colModel.id);\n" +
  "\n" +
  "                    let searchable = null;\n" +
  "                    if(filterForm and propMeta){\n" +
  "                        let formCell = filterForm.getLayoutCellById(propMeta.name);\n" +
  "                        if(formCell)\n" +
  "                           searchable = xpl('thisLib:GenFormSimpleCell',{formCell,formModel:filterForm,fixedProps:null})\n" +
  "                    }\n" +
  "\n" +
  "                    let col = {\n" +
  "                        name:colModel.id,\n" +
  "                        label: '@i18n:col.'+i18nRoot+\".\"+colModel.id+(colModel.label ? '|'+colModel.label : \",prop.label.\"+bizObjName+\".\"+propMeta?.name+\"|\"+propMeta?.displayName),\n" +
  "                        sortable: gridModel.sortable != false and colModel.sortable,\n" +
  "                        width: (colModel.width?.\u{24}isNumber() ? colModel.width.\u{24}parseNumber(): colModel.width) || xpl('thisLib:GetColDefaultWidth',colModel,propMeta),\n" +
  "                        toggled: colModel.toggled,\n" +
  "                        align: colModel.align || xpl('thisLib:GetColDefaultAlign',colModel,propMeta),\n" +
  "                        fixed: colModel.fixed || (colIndex == 0?'left':null),\n" +
  "                        groupName: colModel.groupName,\n" +
  "                        className: colModel.className,\n" +
  "                        labelClassName: colModel.labelClassName,\n" +
  "                        classNameExpr:colModel.classNameExpr,\n" +
  "                        visibleOn: colModel.visibleOn,  // 这是整列是否显示\n" +
  "                        disabledOn: colModel.disabledOn,\n" +
  "                        breakpoint: colModel.breakpoint,\n" +
  "                        backgroundScale: colModel['xui:backgroundScale'],\n" +
  "                        searchable: searchable,\n" +
  "                        remark: colModel.desc && ('@i18n:col.'+i18nRoot+\".\"+colModel.id + \".\u{24}desc\").\u{24}i18n(colModel.desc),\n" +
  "                        hint: colModel.hint && ('@i18n:col.'+i18nRoot+\".\"+colModel.id + \".\u{24}hint\").\u{24}i18n(colModel.hint)\n" +
  "                    };\n" +
  "                    if(colModel['xui:permissions'])\n" +
  "                       col['xui:permissions'] = colModel['xui:permissions'];\n" +
  "                    if(colModel['xui:roles'])\n" +
  "                       col['xui:roles'] = colModel['xui:roles'];\n" +
  "\n" +
  "                    let colXpl = colModel.genControl;\n" +
  "                    let control = null;\n" +
  "                    let mode = editMode || colModel.editMode || gridModel.editMode || 'list-view'\n" +
  "                    if(colXpl != null){\n" +
  "                        control = eval(colXpl,{ dispMeta:colModel,objMeta, propMeta,\n" +
  "                              mandatory: colModel.mandatory ?? propMeta?.mandatory,\n" +
  "                            editMode:mode,bizObjName,objMeta});\n" +
  "                    }else if(colModel.view){\n" +
  "                        control = xpl `<thisLib:GenDispView dispMeta=\"\u{24}{colModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                           mandatory=\"\u{24}{colModel.mandatory ?? propMeta.mandatory}\" />`\n" +
  "                    }else{\n" +
  "                        control = xpl `<thisLib:DefaultControl dispMeta=\"\u{24}{colModel}\" editMode=\"\u{24}{mode}\"\n" +
  "                                           mandatory=\"\u{24}{colModel.mandatory ?? propMeta.mandatory}\" />`\n" +
  "                    }\n" +
  "                    if(control != null){\n" +
  "                        col.putAll(control);\n" +
  "                    }\n" +
  "                    \u{24}out.appendChild(location(),\"_\",col)\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenGridCol>\n" +
  "\n" +
  "        <GenDispView outputMode=\"none\">\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.web.page.WebPageHelper;\n" +
  "\n" +
  "                    let refView = dispMeta.view;\n" +
  "                </c:script>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{refView.path.endsWith('.view.xml')}\">\n" +
  "                        <c:choose>\n" +
  "                            <when test=\"\u{24}{refView.page}\">\n" +
  "                                <c:collect outputMode=\"xjson\" xpl:return=\"genPage\">\n" +
  "                                    <thisLib:GenPage view=\"\u{24}{refView.path}\" page=\"\u{24}{refView.page}\"/>\n" +
  "                                </c:collect>\n" +
  "                                <c:script>\n" +
  "                                    return WebPageHelper.applyViewOverride(genPage, refView.override);\n" +
  "                                </c:script>\n" +
  "                            </when>\n" +
  "                            <when test=\"\u{24}{refView.grid}\">\n" +
  "                                <c:script>\n" +
  "                                    let genPage;\n" +
  "                                </c:script>\n" +
  "                                <c:choose>\n" +
  "                                    <when test=\"\u{24}{editMode?.endsWith('view')}\">\n" +
  "                                        <thisLib:GenTable view=\"\u{24}{refView.path}\" grid=\"\u{24}{refView.grid}\"\n" +
  "                                                          editMode=\"\u{24}{editMode}\"\n" +
  "                                                          xpl:return=\"genPage\"/>\n" +
  "                                    </when>\n" +
  "                                    <otherwise>\n" +
  "                                        <thisLib:GenInputTable view=\"\u{24}{refView.path}\" grid=\"\u{24}{refView.grid}\"\n" +
  "                                                               editMode=\"\u{24}{editMode}\"\n" +
  "                                                               addable=\"\u{24}{refView.addable}\"\n" +
  "                                                               removable=\"\u{24}{refView.removable}\"\n" +
  "                                                               editable=\"\u{24}{refView.editable}\"\n" +
  "                                                               xpl:return=\"genPage\"/>\n" +
  "                                    </otherwise>\n" +
  "                                </c:choose>\n" +
  "\n" +
  "                                <c:script>\n" +
  "                                    return WebPageHelper.applyViewOverride(genPage, refView.override);\n" +
  "                                </c:script>\n" +
  "                            </when>\n" +
  "                            <when test=\"\u{24}{refView.form}\">\n" +
  "                                <c:throw errorCode=\"nop.err.not-impl\"/>\n" +
  "                            </when>\n" +
  "                            <otherwise>\n" +
  "                                <c:throw errorCode=\"nop.err.invalid-ref-view-config\"/>\n" +
  "                            </otherwise>\n" +
  "                        </c:choose>\n" +
  "                    </when>\n" +
  "                    <otherwise>\n" +
  "                        <c:script>\n" +
  "                            let basePage = WebPageHelper.internalLoadPage(refView.path);\n" +
  "                            return WebPageHelper.applyViewOverride(basePage, refView.override);\n" +
  "                        </c:script>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </GenDispView>\n" +
  "\n" +
  "        <GenInputTable>\n" +
  "            <attr name=\"view\" mandatory=\"true\"/>\n" +
  "            <attr name=\"grid\" mandatory=\"true\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "            <attr name=\"removable\" optional=\"true\" />\n" +
  "            <attr name=\"addable\" optional=\"true\" />\n" +
  "            <attr name=\"editable\" optional=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"/nop/web/xlib/web/init_grid_gen_scope.xpl\"/>\n" +
  "                <c:collect outputMode=\"xjson\">\n" +
  "                    <input-table removable=\"\u{24}{removable ?? gridModel['ui:removable'].\u{24}toBoolean() ?? true}\"\n" +
  "                                 addable=\"\u{24}{addable ?? gridModel['ui:addable'].\u{24}toBoolean() ?? true}\"\n" +
  "                                 editable=\"\u{24}{editable?? gridModel['ui:editable'].\u{24}toBoolean() ?? true}\"\n" +
  "                                 needConfirm=\"@:false\" showIndex=\"@:true\" affixRow=\"\u{24}{gridModel.affixRow}\">\n" +
  "                        <columns j:list=\"true\">\n" +
  "                            <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                        </columns>\n" +
  "                    </input-table>\n" +
  "                </c:collect>\n" +
  "            </source>\n" +
  "        </GenInputTable>\n" +
  "\n" +
  "        <GenTable>\n" +
  "            <attr name=\"view\" mandatory=\"true\"/>\n" +
  "            <attr name=\"grid\" mandatory=\"true\"/>\n" +
  "            <attr name=\"editMode\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"/nop/web/xlib/web/init_grid_gen_scope.xpl\"/>\n" +
  "                <c:collect outputMode=\"xjson\">\n" +
  "                    <!-- table控件显示roleId不正常，暂时先使用input-table -->\n" +
  "                    <input-table removeable=\"@:false\" addable=\"@:false\" editable=\"@:false\">\n" +
  "                        <columns j:list=\"true\">\n" +
  "                            <thisLib:GenGridCols gridModel=\"\u{24}{gridModel}\" objMeta=\"\u{24}{objMeta}\" editMode=\"\u{24}{editMode}\"/>\n" +
  "                        </columns>\n" +
  "                    </input-table>\n" +
  "                </c:collect>\n" +
  "            </source>\n" +
  "        </GenTable>\n" +
  "\n" +
  "        <GetColDefaultWidth>\n" +
  "            <attr name=\"colModel\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const dataType = propMeta?.stdDataType?.toString();\n" +
  "                if(dataType == 'timestamp')\n" +
  "                    return \"160px\"\n" +
  "            ]]></source>\n" +
  "        </GetColDefaultWidth>\n" +
  "\n" +
  "        <GetColDefaultAlign>\n" +
  "            <attr name=\"colModel\"/>\n" +
  "            <attr name=\"propMeta\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                if(propMeta?.schema?.domain == 'boolFlag')\n" +
  "                    return \"center\"\n" +
  "            ]]></source>\n" +
  "        </GetColDefaultAlign>\n" +
  "\n" +
  "        <DefaultControl>\n" +
  "            <attr name=\"bizObjName\" implicit=\"true\"/>\n" +
  "            <attr name=\"dispMeta\"/>\n" +
  "            <attr name=\"propMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "            <attr name=\"editMode\"/>\n" +
  "            <attr name=\"controlLib\" implicit=\"true\"/>\n" +
  "            <attr name=\"mandatory\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.xui.utils.XuiHelper;\n" +
  "                    const tag = XuiHelper.getControlTag(controlLib, dispMeta, propMeta, objMeta,editMode);\n" +
  "                    tag.generateXjson({bizObjName,dispMeta,objMeta,propMeta,editMode,controlLib,mandatory})\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DefaultControl>\n" +
  "\n" +
  "        <GenActions outputMode=\"xjson\">\n" +
  "            <attr name=\"actions\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"action\" items=\"\u{24}{actions}\">\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{action.type == 'actionGroup'}\">\n" +
  "                            <dropdown-button id=\"\u{24}{action.id}\"\n" +
  "                                             xpl:attrs=\"_.delete({...action,\n" +
  "                                             buttons:action.actions.map(a=>{...xpl('thisLib:NormalizeAction',a,genScope),type:'button'})},\n" +
  "                                             ['type','actions'])\"/>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <button id=\"\u{24}{action.id}\" xpl:attrs=\"xpl('thisLib:NormalizeAction',action,genScope)\"/>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </GenActions>\n" +
  "\n" +
  "        <FormDefaultAttrs>\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                const attrs = _.pickNotNull(formModel, [\"className\",\"bodyClassName\",\n" +
  "                    \"submitOnChange\",\"submitOnInit\",\n" +
  "                    \"resetAfterSubmit\",\"reload\",\"target\",\"persistData\",\n" +
  "                    \"persistDataKeys\", \"preventEnterSubmit\",\n" +
  "                    \"labelWidth\", \"submitText\", \"wrapWithPanel\",\n" +
  "                    \"inheritData\", \"promptPageLeave\",\n" +
  "                    \"interval\",\"checkInterval\", \"initCheckInterval\",\n" +
  "                    \"initFetch\", \"silentPolling\", \"canAccessSuperData\",\n" +
  "                    \"initFetchOn\",\"stopAutoRefreshWhen\",\n" +
  "                     \"rules\"]);\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </FormDefaultAttrs>\n" +
  "\n" +
  "        <GetFormDefaultSize>\n" +
  "            <attr name=\"formModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                const cellCount = formModel.cellCount;\n" +
  "                if(cellCount < 5)\n" +
  "                   return 'sm';\n" +
  "                return cellCount >= 20 ? 'lg' : 'md'\n" +
  "            ]]></source>\n" +
  "        </GetFormDefaultSize>\n" +
  "\n" +
  "        <PageDefaultAttrs>\n" +
  "            <attr name=\"pageModel\"/>\n" +
  "            <attr name=\"i18nRoot\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const attrs = _.pickNotNull(pageModel,[\n" +
  "                    \"name\",\"asideResizor\",\"asideMinWidth\",\n" +
  "                    \"asideMaxWidth\",\"asideClassName\",\n" +
  "                    \"asideSticky\",\"className\",\n" +
  "                    \"headerClassName\",\"bodyClassName\",\n" +
  "                    \"initFetch\",\"interval\",\"silentPolling\",\n" +
  "                    \"stopAutoRefreshWhen\",\"data\"\n" +
  "                ]);\n" +
  "\n" +
  "                function i18n_key(key){\n" +
  "                   return ('@i18n:pages.'+i18nRoot+'.'+pageModel.name+'.'+key).\u{24}i18n(pageModel[key])\n" +
  "                }\n" +
  "                if(pageModel.title)\n" +
  "                    attrs.put('title', i18n_key('title'));\n" +
  "                if(pageModel.subTitle)\n" +
  "                    attrs.put('subTitle', i18n_key('subTitle'));\n" +
  "                if(pageModel.remark)\n" +
  "                    attrs.put('remark',i18n_key('remark'));\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </PageDefaultAttrs>\n" +
  "\n" +
  "        <GridDefaultAttrs>\n" +
  "            <attr name=\"gridModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                const attrs = _.pickNotNull(gridModel, [\"className\",\n" +
  "                     \"columnNum\", \"affixHeader\",\"checkOnItemClick\",\n" +
  "                     \"selectable\", \"multiple\", \"combineNum\",\n" +
  "                     \"combineFromIndex\", \"placeholder\", \"rowClassName\",\n" +
  "                     \"headerClassName\", \"footerClassName\",\"toolbarClassName\",\n" +
  "                     \"stopAutoRefreshWhen\",\"itemCheckableOn\",\n" +
  "                     \"prefixRow\", \"affixRow\", \"affixRowClassName\",\n" +
  "                     \"affixRowClassNameExpr\", \"prefixRowClassName\",\"prefixRowClassNameExpr\",\n" +
  "                    ]);\n" +
  "                return attrs;\n" +
  "            ]]></source>\n" +
  "        </GridDefaultAttrs>\n" +
  "\n" +
  "        <NormalizeAction>\n" +
  "            <attr name=\"action\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                import io.nop.core.resource.ResourceHelper\n" +
  "\n" +
  "                let actionType = action.actionType;\n" +
  "                if(!actionType){\n" +
  "                    if(action.dialog){\n" +
  "                        actionType = 'dialog'\n" +
  "                    }else if(action.drawer){\n" +
  "                        actionType = 'drawer'\n" +
  "                    }else{\n" +
  "                        actionType = 'ajax'\n" +
  "                    }\n" +
  "                }\n" +
  "\n" +
  "                let api = null;\n" +
  "                let dialog = null;\n" +
  "                let drawer = null;\n" +
  "                let feedback = null;\n" +
  "\n" +
  "                const iconOnly = action.iconOnly && action.icon;\n" +
  "\n" +
  "                if(action.api){\n" +
  "                   api = _.filterNull({...action.api, url: action.api.url.\u{24}renderTemplateForScope('{@','}',genScope),\n" +
  "                      \"gql:selection\": action.api['gql:selection']?.\u{24}renderTemplateForScope('{@','}',genScope)\n" +
  "                   })\n" +
  "                }\n" +
  "\n" +
  "\n" +
  "                if(actionType == 'dialog'){\n" +
  "                    dialog = xpl('thisLib:LoadPage',action.dialog.page, action.dialog,genScope?.fixedProps)\n" +
  "                }else if(actionType == 'drawer'){\n" +
  "                    dialog = null;\n" +
  "                    drawer = xpl('thisLib:LoadPage',(action.drawer || action.dialog).page,\n" +
  "                                action.drawer||action.dialog,genScope?.fixedProps)\n" +
  "                }\n" +
  "\n" +
  "                if(action.feedback?.page){\n" +
  "                    feedback = xpl('thisLib:LoadPage',action.feedback.page,action.feedback)\n" +
  "                }\n" +
  "\n" +
  "                return _.filterNull({\n" +
  "                    ...action,\n" +
  "                    actionType,\n" +
  "                    icon: action.icon,\n" +
  "                    label: iconOnly? null : action.label,\n" +
  "                    tooltip: iconOnly ? action.label: null,  // 如果只显示icon，则以label作为tooltip\n" +
  "                    level: iconOnly? null : action.level,\n" +
  "                    api,\n" +
  "                    dialog,\n" +
  "                    drawer,\n" +
  "                    feedback\n" +
  "                })\n" +
  "            ]]></source>\n" +
  "        </NormalizeAction>\n" +
  "\n" +
  "        <LoadPage>\n" +
  "            <attr name=\"page\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dialog\" optional=\"true\"/>\n" +
  "            <attr name=\"fixedProps\" optional=\"true\"/>\n" +
  "            <attr name=\"viewModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "               import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "               const dlgProps = _.pickNotNull(dialog,[\"closeOnEsc\",\"closeOnOutside\",\"size\",\"height\",\n" +
  "                    \"width\",\"showCloseButton\",\"actions\",\"title\"]) || {};\n" +
  "               if(dlgProps?.actions?.length > 0){\n" +
  "                   dlgProps.actions = dlgProps.actions.map(a=>xpl('thisLib:NormalizeAction',a,{}));\n" +
  "               }else{\n" +
  "                   dlgProps.remove('actions');\n" +
  "               }\n" +
  "               if(dialog?.noActions)\n" +
  "                   dlgProps.actions = []\n" +
  "\n" +
  "               // 完整页面路径\n" +
  "               if(page.endsWith('.page.yaml')){\n" +
  "                  const pageJson = { 'x:extends': viewModel.resourcePath().\u{24}absolutePath(page),...dlgProps};\n" +
  "                  if(dialog?.data){\n" +
  "                     pageJson.data = dialog.data\n" +
  "                  }\n" +
  "                  return pageJson;\n" +
  "               }\n" +
  "\n" +
  "               // 如果传入的是pageId, 先检查对应的页面是否存在\n" +
  "\n" +
  "               let path = viewModel.resourcePath().\u{24}filePath().\u{24}appendPath(page+'.page.yaml')\n" +
  "               const resource = ResourceHelper.resolve(path);\n" +
  "               if(resource.exists()){\n" +
  "                  return  { 'x:extends': path, ...dlgProps}\n" +
  "               }\n" +
  "\n" +
  "               const gen = xpl `<c:collect outputMode=\"xjson\">\n" +
  "                                  <thisLib:GenPage view=\"\u{24}{viewModel.resourcePath()}\" page=\"\u{24}{page}\" fixedProps=\"\u{24}{fixedProps}\" />\n" +
  "                               </c:collect>`\n" +
  "               if(dlgProps != null)\n" +
  "                   gen.putAll(dlgProps);\n" +
  "               if(dialog?.data){\n" +
  "                   gen.put('data',{...gen.data,...dialog.data})\n" +
  "               }\n" +
  "               return gen;\n" +
  "            ]]></source>\n" +
  "        </LoadPage>\n" +
  "\n" +
  "        <NormalizeApi>\n" +
  "            <attr name=\"api\"/>\n" +
  "            <attr name=\"genScope\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                if(!api) return null;\n" +
  "\n" +
  "                return _.filterNull({...api,\n" +
  "                    url:api.url.\u{24}renderTemplateForScope(\"{@\",\"}\",genScope),\n" +
  "                    \"gql:selection\": api['gql:selection']?.\u{24}renderTemplateForScope('{@','}',genScope),\n" +
  "                    data: api.withFormData ? genScope.formData : api.data\n" +
  "                })\n" +
  "            ]]></source>\n" +
  "        </NormalizeApi>\n" +
  "\n" +
  "        <TabsDefaultAttrs>\n" +
  "            <attr name=\"pageModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return _.pickNotNull(pageModel,[\"tabsMode\", \"tabsClassName\",\n" +
  "                \"closeable\", \"draggable\", \"mountOnEnter\",\"unmountOnExit\"])\n" +
  "            ]]></source>\n" +
  "        </TabsDefaultAttrs>\n" +
  "\n" +
  "        <TabDefaultAttrs>\n" +
  "            <attr name=\"tabModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                return _.pickNotNull(tabModel,[\"icon\", \"title\",\"iconPosition\",\"name\",\n" +
  "                    \"unmountOnExit\", \"hash\",\"reload\", \"className\", \"disabled\"])\n" +
  "            ]]></source>\n" +
  "        </TabDefaultAttrs>\n" +
  "\n" +
  "        <HiddenAndLabel>\n" +
  "            <attr name=\"hiddenProp\"/>\n" +
  "            <attr name=\"labelProp\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <group>\n" +
  "                    <body>\n" +
  "                        <hidden name=\"\u{24}{hiddenProp}\"/>\n" +
  "                        <tpl tpl=\"\u{24}{'\u{24}'}{\u{24}{labelProp}}\"/>\n" +
  "                    </body>\n" +
  "                </group>\n" +
  "            </source>\n" +
  "        </HiddenAndLabel>\n" +
  "\n" +
  "        <GenValidator>\n" +
  "            <attr name=\"metaPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"web/impl_GenValidator.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenValidator>\n" +
  "\n" +
  "        <AutoGenerateFilter outputMode=\"xjson\">\n" +
  "            <attr name=\"pageModel\" implicit=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <autoGenerateFilter xpl:if=\"pageModel.autoGenerateFilter\"\n" +
  "                                    columnsNum=\"\u{24}{pageModel.autoGenerateFilter.columnsNum || \u{24}config.var('nop.xui.crud.auto-filter-col-num') || 4}\"\n" +
  "                                    showBtnToolbar=\"\u{24}{pageModel.autoGenerateFilter.showBtnToolbar ?? false}\"\n" +
  "                                    defaultCollapsed=\"\u{24}{pageModel.autoGenerateFilter.defaultCollapsed}\" />\n" +
  "            </source>\n" +
  "        </AutoGenerateFilter>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_23
let xlib_text_23 : String = "<lib x:extends=\"/nop/web/xlib/control.xlib\"\n" +
  "     x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <query-to-one x:prototype=\"edit-to-one\" />\n" +
  "\n" +
  "        <query-tree-parent x:prototype=\"edit-tree-parent\" />\n" +
  "\n" +
  "        <edit-tree-parent>\n" +
  "            <source>\n" +
  "                <div/>\n" +
  "            </source>\n" +
  "        </edit-tree-parent>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_24
let xlib_text_24 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\">\n" +
  "    <tags>\n" +
  "        <DefineLoop>\n" +
  "\n" +
  "            <slot name=\"default\">\n" +
  "                <arg name=\"builder\" implicit=\"true\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.core.model.loop.impl.NestedLoopBuilder;\n" +
  "\n" +
  "                    let builder = new NestedLoopBuilder();\n" +
  "                </c:script>\n" +
  "\n" +
  "                <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{builder}\"/>\n" +
  "\n" +
  "                <c:script>\n" +
  "                    // 导出codeGenLoop变量到scope中\n" +
  "                    assign(\"codeGenLoop\", builder.build());\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DefineLoop>\n" +
  "\n" +
  "        <Render>\n" +
  "            <attr name=\"template\"/>\n" +
  "            <attr name=\"targetDir\"/>\n" +
  "            <attr name=\"inheritCodeGenLoop\" optional=\"true\" type=\"Boolean\"/>\n" +
  "            <attr name=\"codeGenerator\" implicit=\"true\"/>\n" +
  "            <attr name=\"codeGenLoop\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const vars = {}\n" +
  "                    if(inheritCodeGenLoop)\n" +
  "                        vars.codeGenLoop = codeGenLoop;\n" +
  "                    codeGenerator.withTplDir(template).withTargetDir(targetDir).execute(\"\",vars,\u{24}scope);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </Render>\n" +
  "\n" +
  "        <RenderWithLoop>\n" +
  "            <attr name=\"template\"/>\n" +
  "            <attr name=\"targetDir\"/>\n" +
  "            <attr name=\"codeGenerator\" implicit=\"true\"/>\n" +
  "            <attr name=\"codeGenLoop\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    codeGenerator.withTplDir(template).withTargetDir(targetDir).executeWithLoop(\"\",codeGenLoop,\u{24}scope);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </RenderWithLoop>\n" +
  "\n" +
  "        <MergeXml outputMode=\"xml\">\n" +
  "            <attr name=\"resource\" type=\"io.nop.core.resource.IResource\"/>\n" +
  "\n" +
  "            <slot name=\"update\" outputMode=\"node\"/>\n" +
  "            <slot name=\"create\" outputMode=\"xml\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:choose>\n" +
  "                    <when test=\"\u{24}{resource.length() > 0}\">\n" +
  "                        <!-- 文件已存在，执行合并操作 -->\n" +
  "\n" +
  "                        <c:script>\n" +
  "                            import io.nop.core.lang.utils.XNodeMergeHelper;\n" +
  "                            import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                            let updateNode = eval_node(slot_update).child(0);\n" +
  "                            let node = ResourceHelper.readXml(resource);\n" +
  "                            node = XNodeMergeHelper.mergeIfAbsent(node,updateNode);\n" +
  "                            XNodeMergeHelper.normalizeMerged(node);\n" +
  "                            node.output(\u{24}out);\n" +
  "                        </c:script>\n" +
  "                    </when>\n" +
  "\n" +
  "                    <otherwise>\n" +
  "                        <c:unit xpl:slot=\"create\"/>\n" +
  "                    </otherwise>\n" +
  "                </c:choose>\n" +
  "            </source>\n" +
  "        </MergeXml>\n" +
  "\n" +
  "        <DslModelToXNode outputMode=\"none\">\n" +
  "            <attr name=\"model\"/>\n" +
  "            <attr name=\"defaultXdefPath\" type=\"String\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "\n" +
  "                    let xdefPath = DslModelHelper.getXdefPath(model,defaultXdefPath);\n" +
  "                    DslModelHelper.dslModelToXNode(xdefPath,model);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DslModelToXNode>\n" +
  "\n" +
  "        <DefineLoopForOrm>\n" +
  "            <attr name=\"codeGenModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"default\">\n" +
  "                <arg name=\"builder\" implicit=\"true\"/>\n" +
  "                <arg name=\"ormModel\" implicit=\"true\" />\n" +
  "                <arg name=\"appName\" implicit=\"true\" />\n" +
  "                <arg name=\"moduleId\" implicit=\"true\" />\n" +
  "                <arg name=\"pkgName\" implicit=\"true\" />\n" +
  "                <arg name=\"pkgPath\" implicit=\"true\" />\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:DefineLoop>\n" +
  "                    <c:script><![CDATA[\n" +
  "                        import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                        let ormModel = codeGenModel;\n" +
  "                        let appName = ormModel['ext:appName'] || ormModel['ext:moduleName'];\n" +
  "                        let pkgName = ormModel['ext:basePackageName'];\n" +
  "                        let entityPkgName = ormModel['ext:entityPackageName'];\n" +
  "                        if(!pkgName){\n" +
  "                            if(!entityPkgName)\n" +
  "                               entityPkgName = \"app.dyn.entity\";\n" +
  "\n" +
  "                            if(entityPkgName.endsWith('.dao.entity')){\n" +
  "                                pkgName = entityPkgName.\u{24}removeTail('.dao.entity');\n" +
  "                            }else if(entityPkgName.endsWith('.entity')){\n" +
  "                                pkgName = entityPkgName.\u{24}removeTail('.entity');\n" +
  "                            }\n" +
  "                        }\n" +
  "                        let pkgPath = pkgName.replace('.','/');\n" +
  "\n" +
  "                        ResourceHelper.checkValidModuleName(appName);\n" +
  "\n" +
  "                        let moduleName = appName;\n" +
  "                        let moduleId = moduleName.replace('-','/')\n" +
  "                        builder.defineGlobalVar(\"ormModel\",ormModel);\n" +
  "                        builder.defineGlobalVar(\"appName\", appName);\n" +
  "                        builder.defineGlobalVar(\"moduleId\",moduleId);\n" +
  "                        builder.defineGlobalVar(\"moduleName\",moduleName);\n" +
  "                        builder.defineGlobalVar('mavenGroupId',ormModel['ext:mavenGroupId']);\n" +
  "                        builder.defineGlobalVar('mavenArtifactId', ormModel['ext:mavenArtifactId']);\n" +
  "                        builder.defineGlobalVar(\"moduleClassPrefix\",moduleId.replace('/','_').\u{24}camelCase(true))\n" +
  "                        builder.defineGlobalVar('basePackageName', pkgName);\n" +
  "                        builder.defineGlobalVar('basePackagePath', pkgPath);\n" +
  "                        builder.defineGlobalVar('deltaDir', ormModel['ext:deltaDir']);\n" +
  "                        builder.defineGlobalVar('useCoreModule',ormModel['ext:useCoreModule'].\u{24}toBoolean());\n" +
  "                        builder.defineGlobalVar('disableWebModule', ormModel['ext:disableWebModule'].\u{24}toBoolean());\n" +
  "\n" +
  "                        builder.defineLoopVar(\"entityModel\",\"ormModel\", model => model.entityModels);\n" +
  "                        builder.defineLoopVar(\"toManyRelation\",\"entityModel\",entityModel=> entityModel.toOneRelations);\n" +
  "                        builder.defineLoopVar(\"toOneRelation\", \"entityModel\", entityModel=> entityModel.toManyRelations);\n" +
  "\n" +
  "                        builder.defineLoopVar(\"dialect\",\"ormModel\",model=> model[\"ext:dialect\"].\u{24}toCsvSet());\n" +
  "                        builder.defineLoopVar(\"dict\",\"ormModel\", model=> model.dicts);\n" +
  "                    ]]></c:script>\n" +
  "                    <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{builder,ormModel,appName,moduleId,pkgName,pkgPath}\" />\n" +
  "                </thisLib:DefineLoop>\n" +
  "            </source>\n" +
  "        </DefineLoopForOrm>\n" +
  "\n" +
  "        <CollectApiMessageImports>\n" +
  "            <attr name=\"serviceModel\"/>\n" +
  "            <source><![CDATA[\n" +
  "                let types = new Set();\n" +
  "                serviceModel.methods.forEach(method=>{\n" +
  "                   if(method.requestMessage != method.simpleRequestMessage && !method.voidRequest)\n" +
  "                      types.add(method.requestMessage);\n" +
  "                   if(!method.responseMessage.javaDefaultImportType && method.responseMessage.toString() != method.simpleResponseMessage)\n" +
  "                      types.add(method.responseMessage);\n" +
  "                });\n" +
  "                return types;\n" +
  "            ]]></source>\n" +
  "        </CollectApiMessageImports>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_25
let xlib_text_25 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\">\n" +
  "    <tags>\n" +
  "\n" +
  "        <IsColInsertable>\n" +
  "            <attr name=\"col\"/>\n" +
  "            <attr name=\"entityModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    // 标记为视图，则不支持插入和修改\n" +
  "                    if(entityModel.containsTag('view'))\n" +
  "                        return false\n" +
  "\n" +
  "                    if(entityModel.versionPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.createrPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.updaterPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.createTimePropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.updateTimePropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.tenantPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.deleteFlagPropId == col.propId)\n" +
  "                        return false\n" +
  "\n" +
  "                    // 如果标记了只读显示，则不允许通过界面插入\n" +
  "                    if(col['ui:show']?.contains('R'))\n" +
  "                        return false\n" +
  "                    return col.insertable\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </IsColInsertable>\n" +
  "\n" +
  "        <IsColUpdatable>\n" +
  "            <attr name=\"col\"/>\n" +
  "            <attr name=\"entityModel\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    // 标记为日志表或者视图，则不支持修改\n" +
  "                    if(entityModel.containsTag('log') || entityModel.containsTag('view'))\n" +
  "                        return false\n" +
  "\n" +
  "                    if(col.primary)\n" +
  "                        return false\n" +
  "                    // 对于日志表，除了remark之外的所有字段都不可\n" +
  "                    if(entityModel.containsTag('log'))\n" +
  "                        return col.baseDomain != 'remark'\n" +
  "\n" +
  "                    if(entityModel.versionPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.createrPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.updaterPropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.createTimePropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.updateTimePropId == col.propId)\n" +
  "                        return false\n" +
  "                    if(entityModel.tenantPropId == col.propId)\n" +
  "                        return false\n" +
  "\n" +
  "                    // 如果标记了只读显示，则不允许通过界面修改\n" +
  "                    if(col['ui:show']?.contains('R') || col['ui:show']?.contains('C'))\n" +
  "                        return false\n" +
  "                    return col.updatable\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </IsColUpdatable>\n" +
  "\n" +
  "        <IsColInternal>\n" +
  "            <attr name=\"col\"/>\n" +
  "            <attr name=\"entityModel\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                   if(entityModel.versionPropId == col.propId)\n" +
  "                        return true\n" +
  "                   if(entityModel.tenantPropId == col.propId)\n" +
  "                        return true\n" +
  "\n" +
  "                   // 标记为X则不在前台界面中显示\n" +
  "                   if(col['ui:show']?.contains('X'))\n" +
  "                      return true\n" +
  "                   if(col.containsTag('sys'))\n" +
  "                      return true\n" +
  "                   return false\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </IsColInternal>\n" +
  "\n" +
  "        <GenMetaExt outputMode=\"xml\">\n" +
  "            <attr name=\"entityModel\" />\n" +
  "\n" +
  "            <source>\n" +
  "\n" +
  "            </source>\n" +
  "        </GenMetaExt>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_26
let xlib_text_26 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <GenWithCache>\n" +
  "            <attr name=\"srcDir\" />\n" +
  "            <attr name=\"targetDir\" />\n" +
  "            <attr name=\"tplDir\" />\n" +
  "            <attr name=\"appName\" />\n" +
  "            <attr name=\"modelPath\" />\n" +
  "            <attr name=\"tplRootPath\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "                import io.nop.core.resource.VirtualFileSystem;\n" +
  "                import io.nop.codegen.XCodeGenerator;\n" +
  "                import io.nop.xlang.xmeta.SchemaLoader;\n" +
  "                import io.nop.commons.util.FileHelper;\n" +
  "\n" +
  "                assign(\"srcDir\",srcDir);\n" +
  "                assign(\"appName\",appName);\n" +
  "                let codegen = new XCodeGenerator(tplDir,targetDir);\n" +
  "                codegen = codegen.withDependsCache();\n" +
  "                if(modelPath){\n" +
  "                    codegen.renderModel(modelPath, tplRootPath || '/',tplDir,\u{24}scope);\n" +
  "                }else{\n" +
  "                    codegen.execute(\"/\",\u{24}scope);\n" +
  "                }\n" +
  "            ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenWithCache>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_27
let xlib_text_27 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\">\n" +
  "    <tags>\n" +
  "        <GenLayout outputMode=\"xml\">\n" +
  "            <attr name=\"props\"/>\n" +
  "            <attr name=\"chunkSize\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    props = props.filter(prop => !(prop.name == 'id' and prop.containsTag('seq-default')));\n" +
  "\n" +
  "                    function cell(prop){\n" +
  "                        if(!prop) return\n" +
  "                        return prop.name + '[' + prop.displayName?.\u{24}escapeJson()?.\u{24}replace(']','_') + ']'\n" +
  "                    }\n" +
  "\n" +
  "                    function cell_gap(left,right){\n" +
  "                        if(right == null)\n" +
  "                           return\n" +
  "                        if(left['ui:show']?.contains('S'))\n" +
  "                           return '\\n                '\n" +
  "                        if(right['ui:show']?.contains('S'))\n" +
  "                           return '\\n                '\n" +
  "                    }\n" +
  "\n" +
  "                    function gen_row(row){\n" +
  "                        let s = \"\\n \";\n" +
  "                        for(let i=0,n=row.length;i<n;i++){\n" +
  "                            s += cell(row[i]) || '';\n" +
  "                            if(i < n-1){\n" +
  "                                s += ' ';\n" +
  "                                s += cell_gap(row[i], row[i+1]) || '';\n" +
  "                            }else if(i % 2 == 0){\n" +
  "                                s += ' ';\n" +
  "                            }\n" +
  "                        }\n" +
  "                        return s;\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "                <layout>\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{props.length >= 10 or chunkSize}\">\n" +
  "                            <c:for var=\"row\" items=\"\u{24}{_.chunk(props,chunkSize || 2)}\">\n" +
  "                                <c:unit>\u{24}{gen_row(row)}</c:unit>\n" +
  "                            </c:for>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <c:for var=\"prop\" items=\"\u{24}{props}\">\n" +
  "                                <c:unit>\u{24}{'\\n'} \u{24}{cell(prop)}</c:unit>\n" +
  "                            </c:for>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                    <c:unit>\u{24}{'\\n'}</c:unit>\n" +
  "                </layout>\n" +
  "            </source>\n" +
  "        </GenLayout>\n" +
  "\n" +
  "        <GenAsideFilterForm outputMode=\"xml\">\n" +
  "            <attr name=\"props\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <form id=\"asideFilter\" editMode=\"query\" xgen-x:abstract=\"true\" submitOnChange=\"true\">\n" +
  "                    <thisLib:GenLayout props=\"\u{24}{props}\" xpl:if=\"objMeta.containsTag('default-query')\" chunkSize=\"4\"/>\n" +
  "                </form>\n" +
  "            </source>\n" +
  "        </GenAsideFilterForm>\n" +
  "\n" +
  "        <GenDefaultQueryForm outputMode=\"xml\">\n" +
  "            <attr name=\"props\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <form id=\"query\" editMode=\"query\" title=\"查询条件\" i18n-en:title=\"Query Condition\"\n" +
  "                      xgen-x:abstract=\"\u{24}{!objMeta.containsTag('default-query')}\">\n" +
  "                    <thisLib:GenLayout props=\"\u{24}{props}\" xpl:if=\"objMeta.containsTag('default-query')\" chunkSize=\"4\"/>\n" +
  "                </form>\n" +
  "            </source>\n" +
  "        </GenDefaultQueryForm>\n" +
  "\n" +
  "        <GenBatchUpdateForm outputMode=\"xml\">\n" +
  "            <attr name=\"supportUpdate\" />\n" +
  "            <attr name=\"objMeta\" implicit=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <form id=\"batchUpdate\" editMode=\"edit\" xgen-x:abstract=\"true\" xpl:if=\"supportUpdate\"\n" +
  "                      title=\"修改-\u{24}{objMeta.displayName}\" i18n-en:title=\"\u{24}{(objMeta.getExtProp('i18n-en:displayName') || objMeta['i18n-en:displayName']) ? 'Update ' + (objMeta.getExtProp('i18n-en:displayName') || objMeta['i18n-en:displayName']) : ''}\">\n" +
  "                </form>\n" +
  "            </source>\n" +
  "        </GenBatchUpdateForm>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_28
let xlib_text_28 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib>\n" +
  "    <tags>\n" +
  "        <GenSchemaClass>\n" +
  "            <attr name=\"schema\"/>\n" +
  "            <attr name=\"objMeta\" implicit=\"true\"/>\n" +
  "        </GenSchemaClass>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_29
let xlib_text_29 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <LoadJson>\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"type\" stdDomain=\"generic-type\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.resource.ResourceHelper;\n" +
  "\n" +
  "                     const resource = ResourceHelper.resolveResource(location(),path);\n" +
  "                    return ResourceHelper.readJson(resource,type);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </LoadJson>\n" +
  "\n" +
  "        <LoadResponse>\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"dataType\" stdDomain=\"generic-type\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.resource.ResourceHelper;\n" +
  "                    import io.nop.core.type.utils.GenericTypeHelper;\n" +
  "\n" +
  "\n" +
  "                    const resource = ResourceHelper.resolveResource(location(),path);\n" +
  "                    return ResourceHelper.readJson(resource,GenericTypeHelper.buildResponseType(dataType));\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </LoadResponse>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_30
let xlib_text_30 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "  <tags>\n" +
  "    <ColJdbcType outputMode=\"none\">\n" +
  "        <attr name=\"col\"/>\n" +
  "        <attr name=\"entityModel\" implicit=\"true\" />\n" +
  "\n" +
  "        <source>\n" +
  "            <c:script><![CDATA[\n" +
  "                const jdbcType = SWITCH((col.stdDataType || col.stdSqlType.stdDataType) ?.toString(), 'string', 'VARCHAR',\n" +
  "                        'int', 'INTEGER', 'long', 'BIGINT', 'short', 'SMALLINT',\n" +
  "                        'date', 'DATE', 'datetime', 'TIMESTAMP', 'boolean','CHAR',\n" +
  "                        'double', 'DOUBLE', 'decimal', 'DECIMAL', 'clob', 'CLOB',\n" +
  "                        'blob','BLOB','byte','INTEGER','timestamp','TIMESTAMP');\n" +
  "                \u{24}.notEmpty(jdbcType,\"gen.err.invalid-col-type:\"+col.code+\"-\"+col.stdDataType+\"-\"+entityModel.tableName);\n" +
  "                return jdbcType;\n" +
  "            ]]></c:script>\n" +
  "        </source>\n" +
  "    </ColJdbcType>\n" +
  "  </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_31
let xlib_text_31 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <DefaultPostExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\" />\n" +
  "            <source>\n" +
  "\n" +
  "            </source>\n" +
  "        </DefaultPostExtends>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_32
let xlib_text_32 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <GenReverseMappings outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "               <c:script>\n" +
  "                   const mappings = _dsl_root.childrenByTag('mapping');\n" +
  "                   const explicitNames = new Set();\n" +
  "                   mappings.forEach(node=>{\n" +
  "                     const name = node.attrText('name');\n" +
  "                     if(name){\n" +
  "                        explicitNames.add(name);\n" +
  "                     }\n" +
  "                   });\n" +
  "\n" +
  "                   // 只对\"单向定义\"的 mapping 自动生成反向映射：\n" +
  "                   // 1. 反向名已显式定义时跳过自动生成（避免重复定义）\n" +
  "                   // 2. 名字 split('_to_') 长度 != 2（如 A_to_B_to_C）时跳过（无法推导反向名）\n" +
  "                   const autoGenSources = [];\n" +
  "                   mappings.forEach(node=>{\n" +
  "                     const name = node.attrText('name');\n" +
  "                     if(name &amp;&amp; name.contains('_to_')){\n" +
  "                         const reverseName = reverseMappingName(name);\n" +
  "                         if(reverseName &amp;&amp; !explicitNames.contains(reverseName)){\n" +
  "                            autoGenSources.push(node);\n" +
  "                         }\n" +
  "                     }\n" +
  "                   });\n" +
  "\n" +
  "                   function reverseMappingName(mappingName){\n" +
  "                      if(!mappingName)\n" +
  "                         return null;\n" +
  "                      const parts = mappingName.split('_to_');\n" +
  "                      if(parts.length == 2){\n" +
  "                         return parts[1] + '_to_' + parts[0];\n" +
  "                      }\n" +
  "                      return null;\n" +
  "                   }\n" +
  "\n" +
  "                   function reverseTitleField(mapping){\n" +
  "                      const titleField = mapping.attrText('md:titleField');\n" +
  "                      if(!titleField)\n" +
  "                         return null;\n" +
  "                      const fields = mapping.childByTag('fields');\n" +
  "                      const field = fields.childByAttr('name',titleField);\n" +
  "                      return field?.attrText('from');\n" +
  "                   }\n" +
  "               </c:script>\n" +
  "\n" +
  "               <definitions>\n" +
  "                  <c:for var=\"mapping\" items=\"\u{24}{autoGenSources}\">\n" +
  "                   <mapping name=\"\u{24}{reverseMappingName(mapping.attrText('name'))}\"\n" +
  "                        md:titleField=\"\u{24}{reverseTitleField(mapping)}\" >\n" +
  "                       <fields>\n" +
  "                           <c:for var=\"field\" items=\"\u{24}{mapping.childByTag('fields').children}\">\n" +
  "                               <!-- 当from不为空的时候生成反向字段映射 -->\n" +
  "                               <field name=\"\u{24}{field.attrText('from')}\" xpl:if=\"field.attrText('from')\"\n" +
  "                                      type=\"\u{24}{field.attrText('type')}\" mandatory=\"\u{24}{field.attrText('mandatory')}\"\n" +
  "                                      from=\"\u{24}{field.attrText('name')}\" displayName=\"\u{24}{field.attrText('displayName')}\"\n" +
  "                                      mapping=\"\u{24}{reverseMappingName(field.attrText('mapping'))}\"\n" +
  "                                      optional=\"\u{24}{field.attrText('optional')}\" md:format=\"\u{24}{field.attrText('md:format')}\"\n" +
  "                                      itemMapping=\"\u{24}{reverseMappingName(field.attrText('itemMapping'))}\"\n" +
  "                                      defaultValue=\"\u{24}{field.attrText('defaultValue')}\" varName=\"\u{24}{field.attrText('varName')}\"\n" +
  "                                      virtual=\"\u{24}{field.attrText('virtual')}\" keyProp=\"\u{24}{field.attrText('keyProp')}\"\n" +
  "                                      ignoreWhenEmpty=\"\u{24}{field.attrText('ignoreWhenEmpty')}\"\n" +
  "                                      disableFromPropPath=\"\u{24}{field.attrText('disableFromPropPath')}\" disableToPropPath=\"\u{24}{field.attrText('disableToPropPath')}\"\n" +
  "                                      flattenFrom=\"\u{24}{field.attrText('flattenTo')}\" flattenTo=\"\u{24}{field.attrText('flattenFrom')}\">\n" +
  "                                   <c:out value=\"\u{24}{field.childByTag('schema')}\" escape=\"none\"/>\n" +
  "                                   <c:out value=\"\u{24}{field.childByTag('newItemExpr')}\" escape=\"none\"/>\n" +
  "                                   <c:out value=\"\u{24}{field.childByTag('newInstanceExpr')}\" escape=\"none\"/>\n" +
  "                                   <c:out value=\"\u{24}{field.childByTag('itemFilterExpr')}\" escape=\"none\"/>\n" +
  "                               </field>\n" +
  "                           </c:for>\n" +
  "                       </fields>\n" +
  "                   </mapping>\n" +
  "                  </c:for>\n" +
  "               </definitions>\n" +
  "            </source>\n" +
  "        </GenReverseMappings>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_33
let xlib_text_33 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <Sum>\n" +
  "            <attr name=\"a\" mandatory=\"true\"/>\n" +
  "            <attr name=\"b\" defaultValue=\"5\"/>\n" +
  "            <source>\n" +
  "                <c:script>a + b</c:script>\n" +
  "            </source>\n" +
  "        </Sum>\n" +
  "\n" +
  "        <Greet outputMode=\"text\">\n" +
  "            <attr name=\"name\" mandatory=\"true\"/>\n" +
  "            <source>hello \u{24}{name}!</source>\n" +
  "        </Greet>\n" +
  "\n" +
  "        <RangeSum>\n" +
  "            <attr name=\"n\" mandatory=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    let total = 0;\n" +
  "                    let i = 1;\n" +
  "                    while (i &lt;= n) {\n" +
  "                        total += i;\n" +
  "                        i++;\n" +
  "                    }\n" +
  "                    total\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </RangeSum>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_34
let xlib_text_34 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <Sum>\n" +
  "            <attr name=\"a\" mandatory=\"true\"/>\n" +
  "            <attr name=\"b\" defaultValue=\"5\"/>\n" +
  "            <source>\n" +
  "                <c:script>a + b</c:script>\n" +
  "            </source>\n" +
  "        </Sum>\n" +
  "\n" +
  "        <Greet outputMode=\"text\">\n" +
  "            <attr name=\"name\" mandatory=\"true\"/>\n" +
  "            <source>hello \u{24}{name}!</source>\n" +
  "        </Greet>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_35
let xlib_text_35 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_36
let xlib_text_36 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <InDict>\n" +
  "            <attr name=\"name\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dictName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\"/>\n" +
  "            <example>\n" +
  "                <biz:InDict name=\"status\" dictName=\"core/active-status\"/>\n" +
  "            </example>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.core.dict.DictProvider;\n" +
  "\n" +
  "                    const dict = DictProvider.instance().getDict(\u{24}context.locale, dictName,svcCtx.cache, svcCtx);\n" +
  "                    // getByPropPath(name) 表示从当前scope读取名称为name的变量，等价于调用IEvalScope.getValueByPropPath\n" +
  "                    return dict.containsValue(getByPropPath(name));\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </InDict>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_37
let xlib_text_37 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:graphql=\"graphql\">\n" +
  "\n" +
  "    <tags>\n" +
  "\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_38
let xlib_text_38 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:graphql=\"graphql\">\n" +
  "\n" +
  "    <tags>\n" +
  "\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_39
let xlib_text_39 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_40
let xlib_text_40 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\" xmlns:xdsl=\"xdsl\" xmlns:xpl=\"xpl\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <!--\n" +
  "        为BizObject生成服务接口代理对象\n" +
  "        -->\n" +
  "        <!--        <BizService outputMode=\"xml\">-->\n" +
  "        <!--            <attr name=\"id\" optional=\"true\"/>-->\n" +
  "        <!--            <attr name=\"class\" type=\"String\" varName=\"className\"/>-->\n" +
  "        <!--            <attr name=\"bizObjName\" type=\"String\"/>-->\n" +
  "\n" +
  "        <!--            <source>-->\n" +
  "        <!--                <bean id=\"\u{24}{id || className}\" class=\"io.nop.graphql.core.rpc.GraphQLRpcProxyFactoryBean\"-->\n" +
  "        <!--                      ioc:type=\"\u{24}{className}\">-->\n" +
  "        <!--                    <property name=\"bizObjName\" value=\"\u{24}{bizObjName}\"/>-->\n" +
  "        <!--                </bean>-->\n" +
  "        <!--            </source>-->\n" +
  "        <!--        </BizService>-->\n" +
  "\n" +
  "        <DefaultBizGenExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <attr name=\"forEntity\" type=\"Boolean\"/>\n" +
  "            <attr name=\"entityName\" type=\"String\" optional=\"false\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:GenAbstractCrudMethods entityName=\"\u{24}{entityName}\" xpl:if=\"forEntity\"/>\n" +
  "            </source>\n" +
  "        </DefaultBizGenExtends>\n" +
  "\n" +
  "        <DefaultBizPostExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:TaskFlowSupport xpl:if=\"#{hasClass('io.nop.task.utils.TaskGenHelper')}\"/>\n" +
  "                <thisLib:StateMachineSupport/>\n" +
  "            </source>\n" +
  "        </DefaultBizPostExtends>\n" +
  "\n" +
  "        <TaskFlowSupport outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const taskActions = _dsl_root.childByTag('actions')\n" +
  "                        .findChildren(node=>node.attrText('task:path') || node.attrText('task:name'));\n" +
  "                </c:script>\n" +
  "                <biz xpl:if=\"!taskActions.empty\">\n" +
  "                    <c:script>\n" +
  "                        import io.nop.task.utils.TaskGenHelper;\n" +
  "                        import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "                        const taskFlowManager = inject('nopTaskFlowManager');\n" +
  "                    </c:script>\n" +
  "                    <actions>\n" +
  "                        <c:for var=\"taskAction\" items=\"\u{24}{taskActions}\">\n" +
  "                            <c:script>\n" +
  "                                const taskPath = taskAction.attrText('task:path');\n" +
  "                            </c:script>\n" +
  "                            <c:if test=\"\u{24}{taskPath}\">\n" +
  "                                <c:script>\n" +
  "                                    if (taskAction.attrText('task:name'))\n" +
  "                                        throw new NopScriptError(\"nop.err.biz.task-conflict-path-and-name\")\n" +
  "                                            .param(\"actionName\", taskAction.attrText('name'))\n" +
  "                                            .param(\"taskName\", taskAction.attrText('task:name'))\n" +
  "                                            .param(\"taskPath\", taskAction.attrText('task:path'))\n" +
  "                                            .loc(taskAction.getLocation());\n" +
  "                                    const taskFlowModel = ResourceComponentManager.instance().loadComponentModel(taskPath);\n" +
  "                                </c:script>\n" +
  "                                <c:out escape=\"none\"\n" +
  "                                       value=\"\u{24}{TaskGenHelper.buildBizActionFromTaskModelWithPath(taskAction, taskFlowModel, taskPath)}\"/>\n" +
  "                            </c:if>\n" +
  "                            <c:if test=\"\u{24}{!taskPath}\">\n" +
  "                                <c:script>\n" +
  "                                    const taskName = taskAction.attrText('task:name');\n" +
  "                                    const taskVersion = taskAction.attrInt('task:version',0);\n" +
  "                                    const taskFlowModel = taskFlowManager.getTaskFlowModel(taskName, taskVersion);\n" +
  "                                </c:script>\n" +
  "                                <c:out escape=\"none\"\n" +
  "                                       value=\"\u{24}{TaskGenHelper.buildBizActionFromTaskModel(taskAction, taskFlowModel)}\"/>\n" +
  "                            </c:if>\n" +
  "                        </c:for>\n" +
  "                    </actions>\n" +
  "                </biz>\n" +
  "            </source>\n" +
  "        </TaskFlowSupport>\n" +
  "\n" +
  "        <StateMachineSupport outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const actionsNode = _dsl_root.childByTag('actions');\n" +
  "                    const stmActions =\n" +
  "                    actionsNode.findChildren(node=>node.attrBoolean('bo:triggerStateChange'));\n" +
  "                </c:script>\n" +
  "                <biz xpl:if=\"!stmActions.empty\">\n" +
  "                    <actions>\n" +
  "                        <c:for var=\"stmAction\" items=\"\u{24}{stmActions}\">\n" +
  "                            <mutation name=\"\u{24}{stmAction.getAttr('name')}\" >\n" +
  "                                <arg name=\"id\" type=\"String\" mandatory=\"true\"/>\n" +
  "                                <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                                     kind=\"FieldSelection\"/>\n" +
  "                                <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                                <source xpl:if=\"!stmAction.childByTag('source')?.hasBody()\">\n" +
  "                                    <bo:TriggerStateChange id=\"\u{24}{'\u{24}'}{id}\" event=\"\u{24}{stmAction.getAttr('name')}\"\n" +
  "                                                           xpl:lib=\"/nop/biz/xlib/bo.xlib\" xpl:ignoreTag=\"true\"/>\n" +
  "                                </source>\n" +
  "                            </mutation>\n" +
  "                        </c:for>\n" +
  "                    </actions>\n" +
  "                </biz>\n" +
  "            </source>\n" +
  "        </StateMachineSupport>\n" +
  "\n" +
  "        <GenAbstractCrudMethods outputMode=\"node\">\n" +
  "            <attr name=\"entityName\"/>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <biz>\n" +
  "                    <xdsl:config xpl:ignoreTag=\"true\">\n" +
  "                        <c:import id=\"bo.xlib\" from=\"/nop/biz/xlib/bo.xlib\"/>\n" +
  "                    </xdsl:config>\n" +
  "\n" +
  "                    <actions>\n" +
  "                        <query name=\"findPageBase\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"query\" type=\"io.nop.api.core.beans.query.QueryBean\"/>\n" +
  "\n" +
  "                            <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                                 kind=\"FieldSelection\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"PageBean&lt;\u{24}{entityName}>\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </return>\n" +
  "                        </query>\n" +
  "\n" +
  "                        <query name=\"findPage\" xdsl:prototype=\"findPageBase\" xdsl:abstract=\"true\">\n" +
  "                        </query>\n" +
  "\n" +
  "                        <query name=\"findList\" xdsl:prototype=\"findPageBase\" xdsl:abstract=\"true\">\n" +
  "                            <return type=\"List&lt;\u{24}{entityName}>\"/>\n" +
  "                        </query>\n" +
  "\n" +
  "                        <query name=\"findFirst\" xdsl:prototype=\"findPageBase\" xdsl:abstract=\"true\">\n" +
  "                            <return type=\"\u{24}{entityName}\"/>\n" +
  "                        </query>\n" +
  "\n" +
  "                        <query name=\"get\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"id\" type=\"String\"/>\n" +
  "\n" +
  "                            <arg name=\"ignoreUnknown\" type=\"Boolean\"/>\n" +
  "\n" +
  "                            <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                                 kind=\"FieldSelection\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"\u{24}{entityName}\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </return>\n" +
  "                        </query>\n" +
  "\n" +
  "                        <query name=\"batchGet\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"ids\" type=\"List&lt;String>\"/>\n" +
  "\n" +
  "                            <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                                 kind=\"FieldSelection\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"List&lt;\u{24}{entityName}>\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </return>\n" +
  "                        </query>\n" +
  "\n" +
  "                        <mutation name=\"delete\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"id\" type=\"String\"/>\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"boolean\"/>\n" +
  "                        </mutation>\n" +
  "\n" +
  "                        <mutation name=\"save\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"data\" type=\"Map&lt;String,Object>\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </arg>\n" +
  "\n" +
  "                            <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                                 kind=\"FieldSelection\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"\u{24}{entityName}\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </return>\n" +
  "                        </mutation>\n" +
  "\n" +
  "                        <mutation name=\"update\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"data\" type=\"Map&lt;String,Object>\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </arg>\n" +
  "\n" +
  "                            <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                                 kind=\"FieldSelection\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"\u{24}{entityName}\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </return>\n" +
  "                        </mutation>\n" +
  "\n" +
  "                        <mutation name=\"batchUpdate\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"ids\" type=\"Set&lt;String>\" mandatory=\"true\"/>\n" +
  "\n" +
  "                            <arg name=\"data\" type=\"Map&lt;String,Object>\" mandatory=\"true\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </arg>\n" +
  "\n" +
  "                            <arg name=\"ignoreUnknown\" type=\"boolean\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"void\"/>\n" +
  "                        </mutation>\n" +
  "\n" +
  "                        <mutation name=\"batchModify\" xdsl:abstract=\"true\">\n" +
  "                            <arg name=\"data\" type=\"List&lt;Map&lt;String,Object>>\" mandatory=\"true\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </arg>\n" +
  "\n" +
  "                            <arg name=\"common\" type=\"Map&lt;String,Object>\">\n" +
  "                                <schema bizObjName=\"\u{24}{entityName.\u{24}simpleClassName()}\"/>\n" +
  "                            </arg>\n" +
  "\n" +
  "                            <arg name=\"delIds\" type=\"Set&lt;String>\"/>\n" +
  "\n" +
  "                            <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                            <return type=\"void\"/>\n" +
  "                        </mutation>\n" +
  "                    </actions>\n" +
  "                </biz>\n" +
  "            </source>\n" +
  "        </GenAbstractCrudMethods>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_41
let xlib_text_41 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <!--\n" +
  "        @macro 表示本标签是宏标签。它的source段在编译期会运行，输出的结果是一个表达式对象，然后再对该表达式对象进行编译。\n" +
  "           宏标签相当于是一种内嵌的代码生成器\n" +
  "        -->\n" +
  "        <Validator ignoreUnknownAttrs=\"true\" macro=\"true\">\n" +
  "            <!--\n" +
  "            runtime标识是运行期存在的变量。这个属性仅当标签是宏标签的时候起作用\n" +
  "            -->\n" +
  "            <attr name=\"obj\" defaultValue=\"\u{24}scope\" runtime=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <!-- slotType=node表示保持XNode节点内容传入到source段中。如果不设置这个属性，则会编译后传入 -->\n" +
  "            <slot name=\"default\" slotType=\"node\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                利用宏标签机制将XNode按照Validator模型解析，并转化对ModelBasedValidator调用。\n" +
  "                宏标签的source段在编译期执行，它的输出结果才是最终要编译的内容\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <!-- 在编译期解析标签体得到ValidatorModel, 保存为编译期的变量validatorModel -->\n" +
  "                <c:script><![CDATA[\n" +
  "                   import io.nop.xlang.filter.BizValidatorHelper;\n" +
  "\n" +
  "                    let validatorModel = BizValidatorHelper.parseValidator(slot_default);\n" +
  "                    // 得到<c:script>对应的抽象语法树\n" +
  "                    let ast = xpl `\n" +
  "                         <c:ast>\n" +
  "                            <c:script>\n" +
  "                               import io.nop.xlang.filter.BizValidatorHelper;\n" +
  "                               if(obj == '\u{24}scope') obj = \u{24}scope;\n" +
  "                               BizValidatorHelper.runValidatorModel(validatorModel,obj,svcCtx);\n" +
  "                            </c:script>\n" +
  "                         </c:ast>\n" +
  "                     `\n" +
  "                    // 将抽象语法树中的标识名称替换为编译期解析得到的模型对象。这样在运行期就不需要动态加载模型并解析\n" +
  "                    return ast.replaceIdentifier(\"validatorModel\",validatorModel);\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "            </source>\n" +
  "        </Validator>\n" +
  "\n" +
  "        <RunValidator>\n" +
  "            <attr name=\"validatorPath\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"obj\" defaultValue=\"\u{24}scope\" runtime=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <!-- 自动捕获的服务调用上下文。在标签内部所有scope变量都必须通过implicit参数引入 -->\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.xlang.filter.BizValidatorHelper;\n" +
  "\n" +
  "                    BizValidatorHelper.runValidator(validatorPath,obj,svcCtx);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </RunValidator>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_42
let xlib_text_42 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <tags>\n" +
  "        <GenModelFromExcel outputMode=\"node\">\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"defaultValueAsNull\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "                    import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "\n" +
  "                    const model =  ResourceComponentManager.instance().loadComponentModel(path);\n" +
  "                    const xdefPath = ResourceComponentManager.instance().getXDefPathByModelPath(path);\n" +
  "                    const node = DslModelHelper.dslModelToXNode(xdefPath,model,defaultValueAsNull ?? true);\n" +
  "                    \u{24}out.appendChild(node);\n" +
  "                    ]]>\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </GenModelFromExcel>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_43
let xlib_text_43 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <sql outputMode=\"node\">\n" +
  "            <slot name=\"default\" outputMode=\"sql\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <sql value=\"\u{24}{slot_default()}\"/>\n" +
  "            </source>\n" +
  "        </sql>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_44
let xlib_text_44 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:xdsl=\"xdsl\" xmlns:xpl=\"xpl\" xmlns:c=\"c\" xmlns:ui=\"ui\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <DefaultMetaGenExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <xdsl:config xpl:ignoreTag=\"true\">\n" +
  "                        <c:import from=\"/nop/core/xlib/filter.xlib\"/>\n" +
  "                    </xdsl:config>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </DefaultMetaGenExtends>\n" +
  "\n" +
  "        <DefaultMetaPostExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:GenDictLabelFields/>\n" +
  "                <thisLib:GenConnectionFields/>\n" +
  "                <thisLib:GenCodeRuleAutoExpr/>\n" +
  "                <thisLib:GenMaskingExpr/>\n" +
  "                <thisLib:GenFilterOp/>\n" +
  "                <thisLib:GenPropForDomain/>\n" +
  "            </source>\n" +
  "        </DefaultMetaPostExtends>\n" +
  "\n" +
  "\n" +
  "        <GenDictLabelFields outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                        let name = prop.attrText('name');\n" +
  "                        if(name.endsWith(\"_label\"))\n" +
  "                            continue;\n" +
  "\n" +
  "                        let dict = prop.childAttr('schema','dict');\n" +
  "                        if(!dict)\n" +
  "                            continue;\n" +
  "                    ]]></c:script>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{name}\" graphql:labelProp=\"\u{24}{name}_label\"\n" +
  "                                  xpl:if=\"!prop.hasAttr('graphql:labelProp')\">\n" +
  "                            </prop>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{name}_label\" displayName=\"\u{24}{prop.getAttr('displayName')}\" internal=\"true\"\n" +
  "                                  graphql:dictName=\"\u{24}{dict}\" graphql:dictValueProp=\"\u{24}{name}\">\n" +
  "                                <schema type=\"String\"/>\n" +
  "                            </prop>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenDictLabelFields>\n" +
  "\n" +
  "        <GenConnectionFields outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                            const propTagSet = prop.attrCsvSet('tagSet');\n" +
  "                        if(!propTagSet?.contains('connection') and !propTagSet?.contains('query'))\n" +
  "                            continue;\n" +
  "\n" +
  "                        let kind = prop.getAttr('ext:kind');\n" +
  "                        if(kind != 'to-many')\n" +
  "                            continue;\n" +
  "\n" +
  "                        let name = prop.getAttr('name');\n" +
  "                    ]]></c:script>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{name}\" graphql:queryMethod=\"\u{24}{propTagSet.contains('query')? 'findList':null}\"/>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{name}Connection\" xpl:if=\"propTagSet.contains('connection')\"\n" +
  "                                  displayName=\"\u{24}{prop.getAttr('displayName')}\" lazy=\"true\"\n" +
  "                                  internal=\"true\" graphql:connectionProp=\"\u{24}{name}\" graphql:queryMethod=\"findConnection\">\n" +
  "                                <schema bizObjName=\"\u{24}{prop.childByTag('schema').childAttr('item','bizObjName')}\"/>\n" +
  "                            </prop>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenConnectionFields>\n" +
  "\n" +
  "        <GenCodeRuleAutoExpr outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                        if(!prop.getAttr('biz:codeRule'))\n" +
  "                            continue;\n" +
  "\n" +
  "                        if(prop.childByTag('autoExpr'))\n" +
  "                            continue;\n" +
  "                    ]]></c:script>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{prop.getAttr('name')}\">\n" +
  "                                <autoExpr when=\"save\">\n" +
  "                                    <c:print>\n" +
  "                                        <meta-gen:CreateWithCodeRule xpl:lib=\"/nop/core/xlib/meta-gen.xlib\"/>\n" +
  "                                    </c:print>\n" +
  "                                </autoExpr>\n" +
  "                            </prop>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenCodeRuleAutoExpr>\n" +
  "\n" +
  "        <CreateWithCodeRule>\n" +
  "            <attr name=\"propMeta\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                const codeRuleGenerator = inject('nopCodeRuleGenerator')\n" +
  "                return codeRuleGenerator.generate(propMeta['biz:codeRule'],\u{24}scope);\n" +
  "            </source>\n" +
  "        </CreateWithCodeRule>\n" +
  "\n" +
  "        <GenMaskingExpr outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                        if(!prop.getAttr('ui:maskPattern'))\n" +
  "                            continue;\n" +
  "                    ]]></c:script>\n" +
  "\n" +
  "                            <prop name=\"\u{24}{prop.getAttr('name')}\">\n" +
  "                                <transformOut>\n" +
  "                                    value?.toString()?.\u{24}maskPattern(\"\u{24}{prop.getAttr('ui:maskPattern')}\")\n" +
  "                                </transformOut>\n" +
  "                            </prop>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenMaskingExpr>\n" +
  "\n" +
  "        <GenFilterOp outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "                        <c:for var=\"prop\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <prop name=\"\u{24}{prop.getAttr('name')}\" xpl:if=\"prop.attrCsvSet('tagSet')?.contains('like')\"\n" +
  "                                  ui:filterOp=\"contains\"\n" +
  "                                  allowFilterOp=\"\u{24}{'contains'.\u{24}mergeTagSet(prop.getAttr('allowFilterOp'))}\">\n" +
  "                            </prop>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenFilterOp>\n" +
  "\n" +
  "        <GenPropForDomain outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <description>\n" +
  "                根据prop上的domain和stdDomain设置，查找meta-prop.xlib中的扩展函数，自动生成transformIn/transformOut/autoExpr/getter/setter\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <meta>\n" +
  "                    <props>\n" +
  "                        <c:for var=\"propNode\" items=\"\u{24}{_dsl_root.childByTag('props').children}\">\n" +
  "                            <c:script>\n" +
  "                                import io.nop.xlang.xmeta.utils.ObjMetaPropHelper;\n" +
  "                                const propGen = ObjMetaPropHelper.findTagForDomain(propNode);\n" +
  "                                propGen?.executeWithArgs({propNode},\u{24}evalRt);\n" +
  "                            </c:script>\n" +
  "                        </c:for>\n" +
  "                    </props>\n" +
  "                </meta>\n" +
  "            </source>\n" +
  "        </GenPropForDomain>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_45
let xlib_text_45 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <domain-csv-list outputMode=\"node\">\n" +
  "            <attr name=\"propNode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <prop name=\"\u{24}{propNode.getAttr('name')}\">\n" +
  "                    <schema type=\"List&lt;String>\"/>\n" +
  "\n" +
  "                    <transformIn>\n" +
  "                        return value?.\u{24}toCsvListString();\n" +
  "                    </transformIn>\n" +
  "\n" +
  "                    <transformOut>\n" +
  "                        return value?.\u{24}toCsvList();\n" +
  "                    </transformOut>\n" +
  "                </prop>\n" +
  "            </source>\n" +
  "        </domain-csv-list>\n" +
  "\n" +
  "        <domain-file-list outputMode=\"node\">\n" +
  "            <attr name=\"propNode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <prop name=\"\u{24}{propNode.getAttr('name')}\">\n" +
  "                    <schema type=\"List&lt;String>\"/>\n" +
  "\n" +
  "                    <transformIn>\n" +
  "                        import io.nop.orm.support.OrmEntityHelper;\n" +
  "                        return OrmEntityHelper.joinFileList(value?.\u{24}toCsvList());\n" +
  "                    </transformIn>\n" +
  "\n" +
  "                    <transformOut>\n" +
  "                        import io.nop.orm.support.OrmEntityHelper;\n" +
  "                        return OrmEntityHelper.parseFileList(value);\n" +
  "                    </transformOut>\n" +
  "                </prop>\n" +
  "            </source>\n" +
  "        </domain-file-list>\n" +
  "\n" +
  "        <domain-images x:prototype=\"domain-file-list\" />\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_46
let xlib_text_46 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "\n" +
  "        <Test conditionTag=\"true\">\n" +
  "            <attr name=\"a\" type=\"Boolean\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return a;\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </Test>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_47
let xlib_text_47 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <MyTag outputMode=\"xml\">\n" +
  "            <attr name=\"a\" mandatory=\"true\"/>\n" +
  "            <slot name=\"default\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:unit xpl:slot=\"default\" />\n" +
  "                <a>\u{24}{a}</a>\n" +
  "            </source>\n" +
  "        </MyTag>\n" +
  "\n" +
  "        <MyTagExt outputMode=\"xml\">\n" +
  "            <slot name=\"ext\" >\n" +
  "                <arg name=\"x\" />\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:MyTag a=\"1\" >\n" +
  "                    <c:unit xpl:slot=\"ext\" xpl:slotArgs=\"{x:3}\" />\n" +
  "                </thisLib:MyTag>\n" +
  "            </source>\n" +
  "        </MyTagExt>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_48
let xlib_text_48 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <Add>\n" +
  "            <attr name=\"a\" mandatory=\"true\"/>\n" +
  "            <attr name=\"b\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    a + b\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </Add>\n" +
  "\n" +
  "        <Nested outputMode=\"text\">\n" +
  "            <attr name=\"parent\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:unit>\u{24}{parent.name},</c:unit>\n" +
  "                <c:for var=\"child\" items=\"\u{24}{parent.children}\">\n" +
  "                    <thisLib:Nested parent=\"\u{24}{child}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </Nested>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_49
let xlib_text_49 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "迁移引擎内部锁机制的 SQL 模板（D3）。锁守卫表是迁移引擎的运维对象，不是用户 schema\n" +
  "变更，因此模板归属本模块自有 VFS 目录，而不是 nop-orm 的 ddl.xlib。\n" +
  "\n" +
  "方言差异只通过 lock_<dialect>.xlib（x:extends 本文件后覆盖标签）表达；Java 代码不按\n" +
  "方言名分支。所有标识符经 IDialect 归一化/转义，列类型经 IDialect.stdToNativeSqlType\n" +
  "映射。锁值一律使用 ? 占位符，由调用方绑定。\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <LockTableName outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\" implicit=\"true\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:unit>\u{24}{dialect.normalizeTableName(tableName)}</c:unit>\n" +
  "            </source>\n" +
  "        </LockTableName>\n" +
  "\n" +
  "        <LockColumnName outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\" implicit=\"true\"/>\n" +
  "            <attr name=\"columnName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:unit>\u{24}{dialect.normalizeColumnName(columnName)}</c:unit>\n" +
  "            </source>\n" +
  "        </LockColumnName>\n" +
  "\n" +
  "        <!--\n" +
  "        建表段（D4）：普通 CREATE TABLE，调用方先 existsTable 再执行本段；失败后由调用方\n" +
  "        复核 existsTable，绝不使用条件建表子句（Oracle/SQL Server 不支持）。\n" +
  "        -->\n" +
  "        <CreateLockTable outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.commons.type.StdSqlType;\n" +
  "                    const lockNameType = dialect.stdToNativeSqlType(StdSqlType.VARCHAR, 200, 0);\n" +
  "                    const ownerType = dialect.stdToNativeSqlType(StdSqlType.VARCHAR, 100, 0);\n" +
  "                    const reasonType = dialect.stdToNativeSqlType(StdSqlType.VARCHAR, 200, 0);\n" +
  "                    const versionType = dialect.stdToNativeSqlType(StdSqlType.BIGINT, 0, 0);\n" +
  "                    const timestampType = dialect.stdToNativeSqlType(StdSqlType.TIMESTAMP, 0, 0);\n" +
  "                ]]></c:script>\n" +
  "                <c:unit><![CDATA[CREATE TABLE ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ (\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{lockNameType} NOT NULL,\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{ownerType} NOT NULL,\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lease_expire_at\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{timestampType} NOT NULL,\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{versionType} NOT NULL,\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_reason\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{reasonType},\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"create_time\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{timestampType} NOT NULL,\n" +
  "    ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"update_time\"/>\n" +
  "                <c:unit><![CDATA[ \u{24}{timestampType} NOT NULL,\n" +
  "    PRIMARY KEY (]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[)\n" +
  ")]]></c:unit>\n" +
  "            </source>\n" +
  "        </CreateLockTable>\n" +
  "\n" +
  "        <!--\n" +
  "        获取段：条件 INSERT。成功即持锁；失败由调用方读行并按 D5 处理。\n" +
  "        列顺序固定为 lock_name, owner, lease_expire_at, version, lock_reason, create_time,\n" +
  "        update_time；绑定参数为 (lockName, owner, leaseExpireAt, reason)，version 与时间戳\n" +
  "        由数据库/常量给出。\n" +
  "        -->\n" +
  "        <InsertLockRow outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[INSERT INTO ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ (]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lease_expire_at\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_reason\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"create_time\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"update_time\"/>\n" +
  "                <c:unit><![CDATA[) VALUES (?, ?, ?, 1, ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)]]></c:unit>\n" +
  "            </source>\n" +
  "        </InsertLockRow>\n" +
  "\n" +
  "        <!--\n" +
  "        读行段：列顺序固定为 owner, lease_expire_at, version, lock_reason；绑定参数 lockName。\n" +
  "        -->\n" +
  "        <ReadLockRow outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[SELECT ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lease_expire_at\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_reason\"/>\n" +
  "                <c:unit><![CDATA[ FROM ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ WHERE ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[ = ?]]></c:unit>\n" +
  "            </source>\n" +
  "        </ReadLockRow>\n" +
  "\n" +
  "        <!--\n" +
  "        抢占段：条件 UPDATE。过期判定由数据库在条件语句内用 CURRENT_TIMESTAMP 求值（D14），\n" +
  "        不使用 Java 侧 min/max 单点比较。绑定参数 (owner, leaseExpireAt, reason, lockName,\n" +
  "        observedOwner, observedVersion)。\n" +
  "        -->\n" +
  "        <PreemptLockRow outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[UPDATE ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ SET ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[ = ?, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lease_expire_at\"/>\n" +
  "                <c:unit><![CDATA[ = ?, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ = ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ + 1, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_reason\"/>\n" +
  "                <c:unit><![CDATA[ = ?, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"update_time\"/>\n" +
  "                <c:unit><![CDATA[ = CURRENT_TIMESTAMP WHERE ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lease_expire_at\"/>\n" +
  "                <c:unit><![CDATA[ < CURRENT_TIMESTAMP]]></c:unit>\n" +
  "            </source>\n" +
  "        </PreemptLockRow>\n" +
  "\n" +
  "        <!--\n" +
  "        续期段：owner + version 条件 UPDATE。0 行 = 已失去锁。绑定参数\n" +
  "        (leaseExpireAt, lockName, owner, version)。\n" +
  "        -->\n" +
  "        <RenewLockRow outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[UPDATE ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ SET ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lease_expire_at\"/>\n" +
  "                <c:unit><![CDATA[ = ?, ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"update_time\"/>\n" +
  "                <c:unit><![CDATA[ = CURRENT_TIMESTAMP WHERE ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ = ?]]></c:unit>\n" +
  "            </source>\n" +
  "        </RenewLockRow>\n" +
  "\n" +
  "        <!--\n" +
  "        释放段：owner + version 条件 DELETE，只删除自己的行。0 行 = 已失去锁。绑定参数\n" +
  "        (lockName, owner, version)。\n" +
  "        -->\n" +
  "        <ReleaseLockRow outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[DELETE FROM ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ WHERE ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ = ?]]></c:unit>\n" +
  "            </source>\n" +
  "        </ReleaseLockRow>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_50
let xlib_text_50 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "Test-only dialect override (T1): proves that the lock template override mechanism is a real\n" +
  "x:extends override selected by file existence. es is render-only and never used to execute\n" +
  "migrations against a database.\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"lock.xlib\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <ReleaseLockRow>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[DELETE FROM ]]></c:unit>\n" +
  "                <thisLib:LockTableName/>\n" +
  "                <c:unit><![CDATA[ WHERE ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"lock_name\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"owner\"/>\n" +
  "                <c:unit><![CDATA[ = ? AND ]]></c:unit>\n" +
  "                <thisLib:LockColumnName columnName=\"version\"/>\n" +
  "                <c:unit><![CDATA[ = ? /* t1-es-override */]]></c:unit>\n" +
  "            </source>\n" +
  "        </ReleaseLockRow>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_51
let xlib_text_51 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpl=\"xpl\"\n" +
  "     xmlns:thisLib=\"thisLib\">\n" +
  "    <tags>\n" +
  "        <_FindBase x:abstract=\"true\">\n" +
  "            <attr name=\"sqlType\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"rowType\" type=\"String\" stdDomain=\"generic-type\" optional=\"true\"/>\n" +
  "            <attr name=\"cacheName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"cacheKey\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"querySpace\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"timeout\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"disableLogicalDelete\" type=\"Boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"default\" outputMode=\"sql\"/>\n" +
  "        </_FindBase>\n" +
  "\n" +
  "        <FindAll x:prototype=\"_FindBase\">\n" +
  "            <source>\n" +
  "                <thisLib:_GenSQL generator=\"\u{24}{slot_default}\" xpl:return=\"sql\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const isSql = sqlType == 'sql';\n" +
  "                    const executor = isSql ? inject('nopJdbcTemplate') : inject('nopOrmTemplate');\n" +
  "                    if(rowType == null)\n" +
  "                        return executor.findAll(sql);\n" +
  "                    return executor.findAll(sql, executor.getRowMapper(rowType, isSql));\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </FindAll>\n" +
  "\n" +
  "        <FindPage x:prototype=\"_FindBase\">\n" +
  "            <attr name=\"offset\" type=\"Long\"/>\n" +
  "            <attr name=\"limit\" type=\"Long\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:_GenSQL generator=\"\u{24}{slot_default}\" xpl:return=\"sql\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const isSql = sqlType == 'sql';\n" +
  "                    const executor = isSql ? inject('nopJdbcTemplate') : inject('nopOrmTemplate');\n" +
  "                    if(rowType == null)\n" +
  "                        return executor.findPage(sql, offset, limit);\n" +
  "                    return executor.findPage(sql, offset, limit, executor.getRowMapper(rowType, isSql));\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </FindPage>\n" +
  "\n" +
  "        <FindFirst x:prototype=\"_FindBase\">\n" +
  "            <source>\n" +
  "                <thisLib:_GenSQL generator=\"\u{24}{slot_default}\" xpl:return=\"sql\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const isSql = sqlType == 'sql';\n" +
  "                    const executor = isSql ? inject('nopJdbcTemplate') : inject('nopOrmTemplate');\n" +
  "                    if(rowType == null)\n" +
  "                        return executor.findFirst(sql);\n" +
  "                    return executor.findFirst(sql, executor.getRowMapper(rowType, isSql));\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </FindFirst>\n" +
  "\n" +
  "        <Exists x:prototype=\"_FindBase\">\n" +
  "            <attr name=\"rowType\" x:prototype-override=\"remove\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:_GenSQL generator=\"\u{24}{slot_default}\" xpl:return=\"sql\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const isSql = sqlType == 'sql';\n" +
  "                    const executor = isSql ? inject('nopJdbcTemplate') : inject('nopOrmTemplate');\n" +
  "                    return executor.exists(sql);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </Exists>\n" +
  "\n" +
  "        <_GenSQL>\n" +
  "            <attr name=\"generator\"/>\n" +
  "            <attr name=\"cacheName\" type=\"String\" implicit=\"true\"/>\n" +
  "            <attr name=\"cacheKey\" type=\"Object\" implicit=\"true\"/>\n" +
  "            <attr name=\"querySpace\" type=\"String\" implicit=\"true\"/>\n" +
  "            <attr name=\"timeout\" type=\"Integer\" implicit=\"true\"/>\n" +
  "            <attr name=\"disableLogicalDelete\" type=\"Boolean\" implicit=\"true\"/>\n" +
  "            <attr name=\"fetchSize\" type=\"Integer\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.xlang.utils.ExprEvalHelper;\n" +
  "\n" +
  "                    const builder = generator().extend();\n" +
  "                    return builder.cache(cacheName, cacheKey).querySpace(querySpace)\n" +
  "                                .timeout(timeout).fetchSize(fetchSize).disableLogicalDelete(disableLogicalDelete)\n" +
  "                                .end();\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </_GenSQL>\n" +
  "\n" +
  "        <ExecuteUpdate>\n" +
  "            <attr name=\"sqlType\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"cacheName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"cacheKey\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"querySpace\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"timeout\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"disableLogicalDelete\" type=\"Boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"default\" outputMode=\"sql\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:_GenSQL generator=\"\u{24}{slot_default}\" xpl:return=\"sql\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const isSql = sqlType == 'sql';\n" +
  "                    const executor = isSql ? inject('nopJdbcTemplate') : inject('nopOrmTemplate');\n" +
  "                    cont ret = executor.executeUpdate(sql);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </ExecuteUpdate>\n" +
  "\n" +
  "        <SaveEntity>\n" +
  "            <attr name=\"entityName\" mandatory=\"true\" />\n" +
  "            <attr name=\"data\" mandatory=\"true\" />\n" +
  "            <source>\n" +
  "                import io.nop.orm.utils.OrmDaoHelper;\n" +
  "                return OrmDaoHelper.saveEntity(entityName, data);\n" +
  "            </source>\n" +
  "        </SaveEntity>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_52
let xlib_text_52 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:thisLib=\"thisLib\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <CreateTables outputMode=\"text\">\n" +
  "            <attr name=\"tables\" type=\"Collection&lt;? extends io.nop.orm.model.IEntityModel>\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"allNullable\" type=\"boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"includeComments\" type=\"boolean\" optional=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:for var=\"table\" items=\"\u{24}{tables}\">\n" +
  "                    <c:if test=\"\u{24}{!table.tableView and !table.containsTag('not-gen')}\">\n" +
  "                        <thisLib:CreateTable table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\" allNullable=\"\u{24}{allNullable}\"/>\n" +
  "                        <c:unit>;&#10;&#10;</c:unit>\n" +
  "                        <!-- R1.9 / 平台工单-2.5：物化 model 中的 &lt;index&gt;（含 unique=true）。\n" +
  "                             此前 create 路径只输出 CreateTable，index 块一概丢失。 -->\n" +
  "                        <c:for var=\"index\" items=\"\u{24}{table.indexes}\">\n" +
  "                            <thisLib:AddIndex index=\"\u{24}{index}\" table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\"/>\n" +
  "                            <c:unit>;&#10;</c:unit>\n" +
  "                        </c:for>\n" +
  "                    </c:if>\n" +
  "                </c:for>\n" +
  "\n" +
  "                <c:if test=\"\u{24}{includeComments}\">\n" +
  "                    <c:for var=\"table\" items=\"\u{24}{tables}\">\n" +
  "                        <c:if test=\"\u{24}{!table.tableView and !table.containsTag('not-gen')}\">\n" +
  "                            <thisLib:AddComment table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\"/>\n" +
  "                        </c:if>\n" +
  "                    </c:for>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </CreateTables>\n" +
  "\n" +
  "        <DropTables outputMode=\"text\">\n" +
  "            <attr name=\"tables\" type=\"Collection&lt;? extends io.nop.orm.model.IEntityModel>\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"ifExists\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:for var=\"table\" items=\"\u{24}{tables}\">\n" +
  "                    <c:script>if(table.tableView or table.containsTag('not-gen')) continue;</c:script>\n" +
  "                    <thisLib:DropTable table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\" ifExists=\"\u{24}{ifExists}\"/>\n" +
  "                    <c:unit>;&#10;</c:unit>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </DropTables>\n" +
  "\n" +
  "        <CreateTable outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"allNullable\" type=\"boolean\" optional=\"true\">\n" +
  "                <description>\n" +
  "                    是否所有字段都允许为空。单元测试时自动建表语句可以选择允许所有字段为空，这样便于兼容不同版本的测试数据。\n" +
  "                </description>\n" +
  "            </attr>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit><![CDATA[CREATE TABLE \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)}(\n" +
  " ]]></c:unit>\n" +
  "                <c:for var=\"col\" items=\"\u{24}{table.columns}\" index=\"colIndex\">\n" +
  "                    <c:if test=\"\u{24}{colIndex > 0}\">\n" +
  "                        <c:unit><![CDATA[,\n" +
  " ]]></c:unit>\n" +
  "                    </c:if>\n" +
  "                    <c:unit><![CDATA[ \u{24}{     dialect.normalizeColumnName(col.code)} ]]></c:unit>\n" +
  "                    <thisLib:ColSqlType/>\n" +
  "                    <thisLib:ColAutoIncrementDef/>\n" +
  "                    <thisLib:DefaultValue/>\n" +
  "                    <thisLib:ColNullDef/>  <!-- oracle要求 default 0 not null这种顺序，缺省值要放到not null的前面-->\n" +
  "                    <thisLib:ColCommentDef/>\n" +
  "                </c:for>\n" +
  "                <thisLib:TableUniqueConstraints hasBody=\"\u{24}{table.columns.size() > 0}\"/>\n" +
  "                <c:script>\n" +
  "                    const useTenantPk = table.useTenant and table.getColumnByCode('NOP_TENANT_ID',true) != null and\n" +
  "                    !table.globalUniqueId\n" +
  "                    const tenantPk = useTenantPk ? 'NOP_TENANT_ID,' : ''\n" +
  "                </c:script>\n" +
  "                <c:if test=\"\u{24}{table.idProp.columns.size() > 0}\">\n" +
  "                    <c:if test=\"\u{24}{table.columns.size() > 0 or (table.uniqueKeys ?? []).size() > 0}\">\n" +
  "                        <c:unit><![CDATA[,\n" +
  " ]]></c:unit>\n" +
  "                    </c:if>\n" +
  "                    <c:unit><![CDATA[ constraint PK_\u{24}{shardTableName ?? table.tableName} primary key (\u{24}{tenantPk}\u{24}{\n" +
  "                    table.compositePk ? table.idProp.columns.map(col=>dialect.normalizeColumnName(col.code)).join(',') : dialect.normalizeColumnName(table.idProp.code)})\n" +
  "]]></c:unit>\n" +
  "                </c:if>\n" +
  "                <c:unit>)</c:unit><thisLib:TableCollation/>\n" +
  "            </source>\n" +
  "        </CreateTable>\n" +
  "\n" +
  "        <TableUniqueConstraints outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\" implicit=\"true\"/>\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "            <attr name=\"hasBody\" type=\"Boolean\" optional=\"true\">\n" +
  "                <description>WI15 plan 2677 Phase 3：CreateTable 列定义是否已输出（逗号前缀需要）。未传时按 false 处理，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:script>let ukCount = 0;</c:script>\n" +
  "                <c:for var=\"uniqueKey\" items=\"\u{24}{table.uniqueKeys}\">\n" +
  "                    <c:if test=\"\u{24}{uniqueKey.constraint}\">\n" +
  "                        <c:script>ukCount = ukCount + 1;</c:script>\n" +
  "                        <c:if test=\"\u{24}{(hasBody ?? false) or ukCount > 1}\">\n" +
  "                            <c:unit><![CDATA[,\n" +
  " ]]></c:unit>\n" +
  "                        </c:if>\n" +
  "                        <thisLib:UniqueKeyColumns uniqueKey=\"\u{24}{uniqueKey}\" table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\" xpl:return=\"columns\"/>\n" +
  "                        <c:unit><![CDATA[ constraint \u{24}{uniqueKey.constraint} unique (\u{24}{\n" +
  "                        columns.join(',')})]]></c:unit>\n" +
  "\n" +
  "                        <thisLib:UniqueKeyComment uniqueKey=\"\u{24}{uniqueKey}\" xpl:return=\"uniqueComment\"/>\n" +
  "                        <c:if test=\"\u{24}{uniqueComment}\"><![CDATA[    COMMENT \u{24}{dialect.getStringLiteral(uniqueComment)}]]></c:if>\n" +
  "                    </c:if>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </TableUniqueConstraints>\n" +
  "\n" +
  "        <DropTable outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"ifExists\" type=\"Boolean\" optional=\"true\"/>\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit>\u{24}{dialect.getDropTableSql(shardTableName ?? table.tableName, ifExists)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropTable>\n" +
  "\n" +
  "        <!--\n" +
  "          WI2 D7：最小 RenameTable 能力。基础模板没有可移植的改名语法，因此投类型化的\n" +
  "          “不支持”错误，绝不渲染猜测 SQL；已实测方言在 ddl_{dialect}.xlib 中覆盖本标签\n" +
  "          （如 ddl_h2.xlib）。调用方（迁移引擎/账本）负责把该错误翻译为携带 capability 的\n" +
  "          迁移层错误。\n" +
  "        -->\n" +
  "        <RenameTable outputMode=\"text\">\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <attr name=\"newTableName\" type=\"String\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.api.core.exceptions.NopException;\n" +
  "                    import io.nop.dao.DaoErrors;\n" +
  "                    throw new NopException(DaoErrors.ERR_SQL_FEATURE_NOT_SUPPORTED)\n" +
  "                        .param(DaoErrors.ARG_SQL_TEXT, \"renameTable\");\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </RenameTable>\n" +
  "\n" +
  "        <ColSqlType outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:unit>\u{24}{dialect.stdToNativeSqlType(col.stdSqlType,col.precision,col.scale)}</c:unit>\n" +
  "            </source>\n" +
  "        </ColSqlType>\n" +
  "\n" +
  "        <ColNullDef outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <attr name=\"allNullable\" optional=\"true\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ \u{24}{col.mandatory and !allNullable ? 'NOT NULL' : ''} ]]></c:unit>\n" +
  "            </source>\n" +
  "        </ColNullDef>\n" +
  "\n" +
  "        <ColCommentDef outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "\n" +
  "            </source>\n" +
  "        </ColCommentDef>\n" +
  "\n" +
  "        <!-- 输出修改字段所采用的 SQL 语法：有用 modify column，也有用 alter column -->\n" +
  "        <ColModifyClause outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ modify column ]]></c:unit>\n" +
  "            </source>\n" +
  "        </ColModifyClause>\n" +
  "\n" +
  "        <DefaultValue outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <attr name=\"allNullable\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:if test=\"\u{24}{col.defaultValue != null}\">\n" +
  "                    <c:script><![CDATA[\n" +
  "                        import io.nop.commons.type.StdSqlType;\n" +
  "\n" +
  "                        // 无法识别字符串类型的默认值与函数名相同的情况，故而，只能要求在定义时不要设置与函数名相同的默认值\n" +
  "                        let isFunction = col.defaultValue instanceof String and dialect.getFunction(col.defaultValue) != null;\n" +
  "                    ]]></c:script>\n" +
  "                    <c:choose>\n" +
  "                        <when test=\"\u{24}{isFunction}\">\n" +
  "                            <c:unit><![CDATA[ default \u{24}{col.defaultValue} ]]></c:unit>\n" +
  "                        </when>\n" +
  "                        <otherwise>\n" +
  "                            <c:unit><![CDATA[ default \u{24}{dialect.getValueLiteral(col.normalizedDefaultValue)} ]]></c:unit>\n" +
  "                        </otherwise>\n" +
  "                    </c:choose>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </DefaultValue>\n" +
  "\n" +
  "        <AddComment outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <thisLib:TableComment table=\"\u{24}{table}\" xpl:return=\"tableComment\"/>\n" +
  "                <c:if test=\"\u{24}{tableComment}\"><![CDATA[\n" +
  "      COMMENT ON TABLE \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} IS \u{24}{dialect.getStringLiteral(tableComment)};\n" +
  "                ]]></c:if>\n" +
  "\n" +
  "                <c:for var=\"col\" items=\"\u{24}{table.columns}\">\n" +
  "                    <thisLib:ColumnComment col=\"\u{24}{col}\" xpl:return=\"colComment\"/>\n" +
  "                    <c:if test=\"\u{24}{colComment}\"><![CDATA[\n" +
  "      COMMENT ON COLUMN \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)}.\u{24}{dialect.normalizeColumnName(col.code)} IS \u{24}{dialect.getStringLiteral(colComment)};\n" +
  "                    ]]></c:if>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </AddComment>\n" +
  "\n" +
  "\n" +
  "        <TableComment outputMode=\"none\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <source>\n" +
  "                <c:script>table.displayName || table.comment</c:script>\n" +
  "            </source>\n" +
  "        </TableComment>\n" +
  "\n" +
  "        <TableCollation outputMode=\"text\">\n" +
  "            <attr name=\"table\" implicit=\"true\"/>\n" +
  "            <source></source>\n" +
  "        </TableCollation>\n" +
  "\n" +
  "        <ColumnComment outputMode=\"none\">\n" +
  "            <attr name=\"col\" type=\"io.nop.orm.model.IColumnModel\"/>\n" +
  "            <source>\n" +
  "                <c:script>col.displayName || col.comment</c:script>\n" +
  "            </source>\n" +
  "        </ColumnComment>\n" +
  "\n" +
  "        <!-- 唯一键列表达式列表；方言可覆盖（如 MySQL 对超长 VARCHAR 列加前缀长度） -->\n" +
  "        <UniqueKeyColumns outputMode=\"none\">\n" +
  "            <attr name=\"uniqueKey\" type=\"io.nop.orm.model.OrmUniqueKeyModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return uniqueKey.getColumnModelsWithTenant(table).map(col => dialect.normalizeColumnName(col.code));\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </UniqueKeyColumns>\n" +
  "\n" +
  "        <UniqueKeyComment outputMode=\"none\">\n" +
  "            <attr name=\"uniqueKey\" type=\"io.nop.orm.model.OrmUniqueKeyModel\"/>\n" +
  "            <source>\n" +
  "                <c:script>uniqueKey.comment || null</c:script>\n" +
  "            </source>\n" +
  "        </UniqueKeyComment>\n" +
  "\n" +
  "\n" +
  "        <AddTenantIdForTables outputMode=\"text\">\n" +
  "            <attr name=\"tables\" type=\"Collection&lt;? extends io.nop.orm.model.IEntityModel>\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    tables = tables.filter(table=> !table.tableView and !table.containsTag('not-gen'))\n" +
  "                </c:script>\n" +
  "\n" +
  "                <c:for var=\"table\" items=\"\u{24}{tables}\">\n" +
  "                    <c:if test=\"\u{24}{!table.tenantProp and xpl('thisLib:IsAllowTenant',table)}\">\n" +
  "                        <thisLib:AddTenantIdForTable table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\"/>\n" +
  "                        <c:unit>;&#10;&#10;</c:unit>\n" +
  "                    </c:if>\n" +
  "                </c:for>\n" +
  "\n" +
  "                <c:for var=\"table\" items=\"\u{24}{tables}\">\n" +
  "                    <c:if test=\"\u{24}{!table.tenantProp and xpl('thisLib:IsAllowTenant',table)}\">\n" +
  "                        <thisLib:AddTenantIdToPrimaryKey table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\"/>\n" +
  "                        <c:unit>;&#10;&#10;</c:unit>\n" +
  "                    </c:if>\n" +
  "                </c:for>\n" +
  "\n" +
  "                <c:for var=\"table\" items=\"\u{24}{tables}\">\n" +
  "                    <c:if test=\"\u{24}{!table.tenantProp and xpl('thisLib:IsAllowTenant',table)}\">\n" +
  "                        <c:for var=\"uniqueKey\" items=\"\u{24}{table.uniqueKeys}\">\n" +
  "                            <thisLib:AddTenantIdToUniqueKey uniqueKey=\"\u{24}{uniqueKey}\" table=\"\u{24}{table}\"\n" +
  "                                                            dialect=\"\u{24}{dialect}\"\n" +
  "                                                            xpl:if=\"uniqueKey.constraint and !uniqueKey.containsTag('no-tenant')\"/>\n" +
  "                        </c:for>\n" +
  "                    </c:if>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </AddTenantIdForTables>\n" +
  "\n" +
  "        <AddTenantIdForTable outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"addToPk\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} add NOP_TENANT_ID \u{24}{dialect.stdToNativeSqlType('VARCHAR', 32, 0)} DEFAULT '0' NOT NULL</c:unit>\n" +
  "\n" +
  "                <c:if test=\"\u{24}{addToPk}\">\n" +
  "                    <c:unit>;&#10;</c:unit>\n" +
  "                    <thisLib:AddTenantIdToPrimaryKey table=\"\u{24}{table}\" dialect=\"\u{24}{dialect}\"/>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </AddTenantIdForTable>\n" +
  "\n" +
  "        <AddTenantIdToPrimaryKey outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "            <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} drop constraint PK_\u{24}{shardTableName ?? table.tableName}</c:unit>\n" +
  "                <c:unit>;&#10;</c:unit>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} add constraint PK_\u{24}{shardTableName ?? table.tableName} primary key (NOP_TENANT_ID, \u{24}{\n" +
  "                table.compositePk ? table.idProp.columns.map(col=> dialect.normalizeColumnName(col.code)).join(',') : dialect.normalizeColumnName(table.idProp.code)})</c:unit>\n" +
  "            </source>\n" +
  "        </AddTenantIdToPrimaryKey>\n" +
  "\n" +
  "        <AddTenantIdToUniqueKey outputMode=\"text\">\n" +
  "            <attr name=\"uniqueKey\" type=\"io.nop.orm.model.OrmUniqueKeyModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "            <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    let columns = uniqueKey.columnModels.map(col => dialect.normalizeColumnName(col.code))\n" +
  "                </c:script>\n" +
  "\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} drop constraint \u{24}{uniqueKey.constraint}</c:unit>\n" +
  "                <c:unit>;&#10;</c:unit>\n" +
  "                <thisLib:UniqueKeyComment uniqueKey=\"\u{24}{uniqueKey}\" xpl:return=\"uniqueComment\"/>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} add constraint \u{24}{uniqueKey.constraint} unique (NOP_TENANT_ID,\u{24}{columns.join(',')})\u{24}{uniqueComment ? \u{24}String.format(' %s %s','COMMENT',dialect.getStringLiteral(uniqueComment)) : ''};&#10;\n" +
  "                </c:unit>\n" +
  "            </source>\n" +
  "        </AddTenantIdToUniqueKey>\n" +
  "\n" +
  "        <IsAllowTenant>\n" +
  "            <attr name=\"table\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    return !table.containsTag('no-tenant')\n" +
  "             ]]></c:script>\n" +
  "            </source>\n" +
  "        </IsAllowTenant>\n" +
  "\n" +
  "        <AddColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" type=\"io.nop.orm.model.IColumnModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <!-- oracle 不允许add column，只支持add-->\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName)} add \u{24}{dialect.normalizeColumnName(col.code)} </c:unit>\n" +
  "                <thisLib:ColSqlType/>\n" +
  "                <thisLib:ColAutoIncrementDef/>\n" +
  "                <thisLib:DefaultValue allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:ColNullDef allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:ColCommentDef/>\n" +
  "            </source>\n" +
  "        </AddColumn>\n" +
  "\n" +
  "        <DropColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" type=\"io.nop.orm.model.IColumnModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName)} drop column \u{24}{dialect.normalizeColumnName(col.code)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropColumn>\n" +
  "\n" +
  "        <ModifyColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" type=\"io.nop.orm.model.IColumnModel\"/>\n" +
  "            <attr name=\"oldCol\" type=\"io.nop.orm.model.IColumnModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit><![CDATA[alter table \u{24}{dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName)} ]]></c:unit>\n" +
  "                <thisLib:ColModifyClause/>\n" +
  "                <c:unit><![CDATA[ \u{24}{dialect.normalizeColumnName(col.code)} ]]></c:unit>\n" +
  "                <thisLib:ColSqlType/>\n" +
  "                <thisLib:ColNullDef allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:DefaultValue allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:ColCommentDef/>\n" +
  "            </source>\n" +
  "        </ModifyColumn>\n" +
  "\n" +
  "        <!--\n" +
  "          WI16 plan 2678 D4(a)：最小 RenameColumn 能力（RenameTable 先例同形态）。\n" +
  "          基础模板没有对所有方言都成立的改列名语法，因此投类型化的“不支持”错误，\n" +
  "          绝不渲染猜测 SQL；已实测方言在 ddl_{dialect}.xlib 中覆盖本标签（mysql/\n" +
  "          mariadb/postgresql/oracle/h2/duckdb；h2gis 继承 h2）。调用方（迁移\n" +
  "          renameColumn handler）把该错误翻译为携带 capability 的迁移层统一错误。\n" +
  "        -->\n" +
  "        <RenameColumn outputMode=\"text\">\n" +
  "            <attr name=\"tableName\" type=\"String\"/>\n" +
  "            <attr name=\"colName\" type=\"String\"/>\n" +
  "            <attr name=\"newName\" type=\"String\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.api.core.exceptions.NopException;\n" +
  "                    import io.nop.dao.DaoErrors;\n" +
  "                    throw new NopException(DaoErrors.ERR_SQL_FEATURE_NOT_SUPPORTED)\n" +
  "                        .param(DaoErrors.ARG_SQL_TEXT, \"renameColumn\");\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "\n" +
  "        <AddUniqueKey outputMode=\"text\">\n" +
  "            <attr name=\"uniqueKey\" type=\"io.nop.orm.model.OrmUniqueKeyModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:script>\n" +
  "                    let columns = uniqueKey.getColumnModelsWithTenant(table).map(col =>\n" +
  "                    dialect.normalizeColumnName(col.code));\n" +
  "                </c:script>\n" +
  "                <c:unit><![CDATA[alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} ]]></c:unit>\n" +
  "                <c:unit><![CDATA[  add constraint \u{24}{uniqueKey.constraint} ]]></c:unit>\n" +
  "                <c:unit><![CDATA[    unique (\u{24}{columns.join(',')}) ]]></c:unit>\n" +
  "            </source>\n" +
  "        </AddUniqueKey>\n" +
  "\n" +
  "        <DropUniqueKey outputMode=\"text\">\n" +
  "            <attr name=\"uniqueKey\" type=\"io.nop.orm.model.OrmUniqueKeyModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit><![CDATA[alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} ]]></c:unit>\n" +
  "                <c:unit><![CDATA[  drop constraint \u{24}{uniqueKey.constraint} ]]></c:unit>\n" +
  "            </source>\n" +
  "        </DropUniqueKey>\n" +
  "\n" +
  "        <AddIndex outputMode=\"text\">\n" +
  "            <attr name=\"index\" type=\"io.nop.orm.model.OrmIndexModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:script>\n" +
  "                    let columns = index.columns.map(col => dialect.normalizeColumnName(col.columnCode));\n" +
  "                </c:script>\n" +
  "                <c:unit><![CDATA[create \u{24}{index.unique ? 'unique ' : ''}index \u{24}{dialect.escapeSQLName(index.name)} on \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} (\u{24}{columns.join(',')}) ]]></c:unit>\n" +
  "            </source>\n" +
  "        </AddIndex>\n" +
  "\n" +
  "        <DropIndex outputMode=\"text\">\n" +
  "            <attr name=\"index\" type=\"io.nop.orm.model.OrmIndexModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "                        <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "<source>\n" +
  "                <c:unit><![CDATA[drop index \u{24}{dialect.escapeSQLName(index.name)} on \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} ]]></c:unit>\n" +
  "            </source>\n" +
  "        </DropIndex>\n" +
  "\n" +
  "        <!--\n" +
  "          WI15 plan 2677 Phase 2（D4）：缺失标签补全。基础文件只定义通用形态；\n" +
  "          方言差异（OR REPLACE / 内联 COMMENT / CASCADE 等）在 ddl_{dialect}.xlib 表达。\n" +
  "          H2 基础形态经 TestDdlSqlCreator 实测执行；其余方言标 [未实测]（多库结论纪律，\n" +
  "          真库矩阵归 WI17），绝不渲染空语句。\n" +
  "        -->\n" +
  "\n" +
  "        <!-- 视图外壳 DDL：视图体必须是已编译/已校验的 SQL 文本参数（EQL 编译归 WI18）。\n" +
  "             基础形态 CREATE VIEW ... AS <body>。 -->\n" +
  "        <CreateView outputMode=\"text\">\n" +
  "            <attr name=\"view\" type=\"io.nop.orm.ddl.model.DdlViewDef\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:unit>create view \u{24}{dialect.normalizeTableName(view.viewName)} as \u{24}{view.body}</c:unit>\n" +
  "            </source>\n" +
  "        </CreateView>\n" +
  "\n" +
  "        <!-- 基础形态 DROP VIEW [IF EXISTS]；不支持 IF EXISTS 的方言在 ddl_{dialect}.xlib 覆盖。 -->\n" +
  "        <DropView outputMode=\"text\">\n" +
  "            <attr name=\"viewName\" type=\"String\"/>\n" +
  "            <attr name=\"ifExists\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:unit>drop view \u{24}{ifExists ? 'if exists ' : ''}\u{24}{dialect.normalizeTableName(viewName)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropView>\n" +
  "\n" +
  "        <!-- 序列 DDL 经 IDialect 序列方法渲染（设计 03 §二 允许面），不手写序列语法；\n" +
  "             方言未声明 supportSequence 时类型化失败（ERR_SQL_FEATURE_NOT_SUPPORTED），\n" +
  "             绝不渲染猜测 SQL。 -->\n" +
  "        <CreateSequence outputMode=\"text\">\n" +
  "            <attr name=\"sequence\" type=\"io.nop.orm.ddl.model.DdlSequenceDef\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.api.core.exceptions.NopException;\n" +
  "                    import io.nop.dao.DaoErrors;\n" +
  "                    if (!dialect.isSupportSequence())\n" +
  "                        throw new NopException(DaoErrors.ERR_SQL_FEATURE_NOT_SUPPORTED)\n" +
  "                            .param(DaoErrors.ARG_SQL_TEXT, \"createSequence\");\n" +
  "                    let createSql = dialect.getCreateSequenceSql(dialect.normalizeTableName(sequence.sequenceName),\n" +
  "                        sequence.startWith ?? 1, sequence.increment ?? 1);\n" +
  "                </c:script>\n" +
  "                <c:unit>\u{24}{createSql}</c:unit>\n" +
  "            </source>\n" +
  "        </CreateSequence>\n" +
  "\n" +
  "        <DropSequence outputMode=\"text\">\n" +
  "            <attr name=\"sequenceName\" type=\"String\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.api.core.exceptions.NopException;\n" +
  "                    import io.nop.dao.DaoErrors;\n" +
  "                    if (!dialect.isSupportSequence())\n" +
  "                        throw new NopException(DaoErrors.ERR_SQL_FEATURE_NOT_SUPPORTED)\n" +
  "                            .param(DaoErrors.ARG_SQL_TEXT, \"dropSequence\");\n" +
  "                    let dropSql = dialect.getDropSequenceSql(dialect.normalizeTableName(sequenceName));\n" +
  "                </c:script>\n" +
  "                <c:unit>\u{24}{dropSql}</c:unit>\n" +
  "            </source>\n" +
  "        </DropSequence>\n" +
  "\n" +
  "        <!-- 基础形态 ALTER TABLE ... ADD CONSTRAINT ... FOREIGN KEY ... REFERENCES ...；\n" +
  "             引用关系用逻辑表名/列名（02 §4.1），渲染时经 normalize*。 -->\n" +
  "        <AddForeignKey outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.ddl.model.DdlTableDef\"/>\n" +
  "            <attr name=\"foreignKey\" type=\"io.nop.orm.ddl.model.DdlForeignKeyDef\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    let tableName = shardTableName ?? table.tableName;\n" +
  "                    let columns = foreignKey.columnNames.map(col => dialect.normalizeColumnName(col));\n" +
  "                    let refColumns = foreignKey.refColumnNames.map(col => dialect.normalizeColumnName(col));\n" +
  "                </c:script>\n" +
  "                <c:unit><![CDATA[alter table \u{24}{dialect.normalizeTableName(tableName)} add constraint \u{24}{foreignKey.name} foreign key (\u{24}{columns.join(',')}) references \u{24}{dialect.normalizeTableName(foreignKey.refTableName)} (\u{24}{refColumns.join(',')})\u{24}{foreignKey.onDelete ? ' ON DELETE ' + foreignKey.onDelete : ''}\u{24}{foreignKey.onUpdate ? ' ON UPDATE ' + foreignKey.onUpdate : ''}]]></c:unit>\n" +
  "            </source>\n" +
  "        </AddForeignKey>\n" +
  "\n" +
  "        <!-- 基础形态 ALTER TABLE ... DROP CONSTRAINT ...；方言差异（CASCADE 等）在\n" +
  "             ddl_{dialect}.xlib 表达。 -->\n" +
  "        <DropForeignKey outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.ddl.model.DdlTableDef\"/>\n" +
  "            <attr name=\"constraintName\" type=\"String\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <attr name=\"shardTableName\" type=\"String\" optional=\"true\">\n" +
  "                <description>plan 2320分片N表展开：显式物理表名。未传(null)时回退模型表名，输出与既有行为一致</description>\n" +
  "            </attr>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[alter table \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} drop constraint \u{24}{constraintName}]]></c:unit>\n" +
  "            </source>\n" +
  "        </DropForeignKey>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：自增列子句。基础形态不定义可移植语法，方言在\n" +
  "             ddl_{dialect}.xlib 覆盖 AutoIncrementClause（取代迁移侧 DdlSyntax 的\n" +
  "             名字族 autoIncrement 分支）。方言未覆盖时类型化失败，绝不渲染猜测 SQL。 -->\n" +
  "        <ColAutoIncrementDef outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:if test=\"\u{24}{col.autoIncrement}\">\n" +
  "                    <thisLib:AutoIncrementClause/>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </ColAutoIncrementDef>\n" +
  "\n" +
  "        <AutoIncrementClause outputMode=\"text\">\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.api.core.exceptions.NopException;\n" +
  "                    import io.nop.dao.DaoErrors;\n" +
  "                    throw new NopException(DaoErrors.ERR_SQL_FEATURE_NOT_SUPPORTED)\n" +
  "                        .param(DaoErrors.ARG_SQL_TEXT, \"autoIncrement\");\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_53
let xlib_text_53 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <!-- WI15 plan 2677 Phase 3：duckdb 的 DROP INDEX 按索引名单独解析（基础\n" +
  "             模板是 MySQL 的 ON TABLE 形态）。 -->\n" +
  "        <DropIndex>\n" +
  "            <source>\n" +
  "                <c:unit>drop index \u{24}{dialect.escapeSQLName(index.name)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropIndex>\n" +
  "\n" +
  "        <!-- WI16 plan 2678 D4(a)：duckdb 改列名语法，逐文件独立覆盖。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename column \u{24}{dialect.normalizeColumnName(colName)} to \u{24}{dialect.normalizeColumnName(newName)} </c:unit>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_54
let xlib_text_54 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:thisLib=\"thisLib\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <!-- WI2 D7：H2 的改名语法经实测，基础模板的 RenameTable 在此覆盖为真实 SQL。 -->\n" +
  "        <RenameTable>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename to \u{24}{dialect.normalizeTableName(newTableName)}</c:unit>\n" +
  "            </source>\n" +
  "        </RenameTable>\n" +
  "\n" +
  "        <!-- WI16 plan 2678 D4(a)：H2 改列名语法（h2gis 经继承获得本覆盖）。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename column \u{24}{dialect.normalizeColumnName(colName)} to \u{24}{dialect.normalizeColumnName(newName)} </c:unit>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "\n" +
  "        <!-- H2 字段定义语法: https://www.h2database.com/html/grammar.html#column_definition -->\n" +
  "        <ColCommentDef>\n" +
  "            <source>\n" +
  "                <thisLib:ColumnComment col=\"\u{24}{col}\" xpl:return=\"colComment\"/>\n" +
  "                <c:if test=\"\u{24}{colComment}\"><![CDATA[ COMMENT \u{24}{dialect.getStringLiteral(colComment)} ]]></c:if>\n" +
  "            </source>\n" +
  "        </ColCommentDef>\n" +
  "\n" +
  "        <!-- H2 字段修改语法: https://www.h2database.com/html/commands.html#alter_table_alter_column -->\n" +
  "        <ColModifyClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ alter column ]]></c:unit>\n" +
  "            </source>\n" +
  "        </ColModifyClause>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：H2 自增列子句（与迁移侧既有 AUTO_INCREMENT 语义一致）。 -->\n" +
  "        <AutoIncrementClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ AUTO_INCREMENT]]></c:unit>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：H2 的 DROP INDEX 按索引名单独解析，不接受\n" +
  "             MySQL 的 ON TABLE 子句（迁移 DropIndex 语义；基础模板是 MySQL 形态）。 -->\n" +
  "        <DropIndex>\n" +
  "            <source>\n" +
  "                <c:unit>drop index \u{24}{dialect.escapeSQLName(index.name)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropIndex>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：H2 的 ALTER COLUMN 不接受「TYPE + SET NOT NULL」\n" +
  "             链式子句，按变更面拆分多条语句（迁移 alterColumn 语义）。col 为新列\n" +
  "             状态，oldCol 为旧列状态；仅渲染发生变化的方面。 -->\n" +
  "        <ModifyColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"oldCol\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let t = dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName);\n" +
  "                    let c = dialect.normalizeColumnName(col.code);\n" +
  "                    let stmts = [];\n" +
  "                    let typeChanged = col.stdSqlType != oldCol.stdSqlType\n" +
  "                        or col.precision != oldCol.precision or col.scale != oldCol.scale;\n" +
  "                    if (typeChanged) {\n" +
  "                        stmts.add('alter table ' + t + ' alter column ' + c + ' SET DATA TYPE '\n" +
  "                            + dialect.stdToNativeSqlType(col.stdSqlType, col.precision, col.scale));\n" +
  "                    }\n" +
  "                    if (col.mandatory != oldCol.mandatory) {\n" +
  "                        stmts.add('alter table ' + t + ' alter column ' + c\n" +
  "                            + (col.mandatory ? ' SET NOT NULL' : ' DROP NOT NULL'));\n" +
  "                    }\n" +
  "                    if (col.defaultValue != oldCol.defaultValue and col.defaultValue != null) {\n" +
  "                        let def = col.defaultValue;\n" +
  "                        let isFunction = def instanceof String and dialect.getFunction(def) != null;\n" +
  "                        let literal = isFunction ? def : dialect.getValueLiteral(col.normalizedDefaultValue);\n" +
  "                        stmts.add('alter table ' + t + ' alter column ' + c + ' SET DEFAULT ' + literal);\n" +
  "                    }\n" +
  "                    // WI15 plan 2677 Phase 4 修正（lead 裁定 a）：comment 变更经独立\n" +
  "                    // COMMENT ON 语句表达（与迁移侧 addComment 独立语句同语义），\n" +
  "                    // 不再静默丢弃；注释优先级与基础 ColumnComment 一致\n" +
  "                    // （displayName || comment）。\n" +
  "                    let newComment = col.displayName || col.comment;\n" +
  "                    let oldComment = oldCol.displayName || oldCol.comment;\n" +
  "                    if (newComment != oldComment and newComment != null) {\n" +
  "                        stmts.add('COMMENT ON COLUMN ' + t + '.' + c + ' IS '\n" +
  "                            + dialect.getStringLiteral(newComment));\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "                <c:unit>\u{24}{stmts.join(';\\n')}</c:unit>\n" +
  "            </source>\n" +
  "        </ModifyColumn>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_55
let xlib_text_55 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl_h2.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "</lib>"

///|
///文本常量 xlib_text_56
let xlib_text_56 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <!-- WI15 plan 2677 Phase 3：mariadb 自增列子句（与 mysql 家族一致）。 -->\n" +
  "        <AutoIncrementClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ AUTO_INCREMENT]]></c:unit>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "\n" +
  "        <!-- WI16 plan 2678 D4(a)：mariadb（10.5+）改列名语法，逐文件独立覆盖\n" +
  "             （本文件直接 extends 基础 ddl.xlib）。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename column \u{24}{dialect.normalizeColumnName(colName)} to \u{24}{dialect.normalizeColumnName(newName)} </c:unit>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_57
let xlib_text_57 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <!-- WI15 plan 2677 Phase 3：mssql 自增列子句。 -->\n" +
  "        <AutoIncrementClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ IDENTITY(1,1)]]></c:unit>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：mssql 的 DROP INDEX 按索引名单独解析（与迁移\n" +
  "             侧既有语义一致）。 -->\n" +
  "        <DropIndex>\n" +
  "            <source>\n" +
  "                <!-- WI17 T3（plan 2679 Phase 3 修正项）：SQL Server 语法要求 DROP INDEX\n" +
  "                     带 ON 表名（裸 drop index <name> 报 SQL Server 错误 159），与基础\n" +
  "                     模板对齐。 -->\n" +
  "                <c:unit><![CDATA[drop index \u{24}{dialect.escapeSQLName(index.name)} on \u{24}{dialect.normalizeTableName(shardTableName ?? table.tableName)} ]]></c:unit>\n" +
  "            </source>\n" +
  "        </DropIndex>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：mssql 改列用 alter column 形态替换整列定义。 -->\n" +
  "        <ColModifyClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ alter column ]]></c:unit>\n" +
  "            </source>\n" +
  "        </ColModifyClause>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_58
let xlib_text_58 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\" >\n" +
  "    <tags>\n" +
  "        <!-- WI15 plan 2677 Phase 3：mysql 自增列子句（取代迁移侧 DdlSyntax 名字族分支）。 -->\n" +
  "        <AutoIncrementClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ AUTO_INCREMENT]]></c:unit>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "\n" +
  "        <!-- WI16 plan 2678 D4(a)：MySQL 8+ 改列名语法（取代 handler 的精确名集合门）。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename column \u{24}{dialect.normalizeColumnName(colName)} to \u{24}{dialect.normalizeColumnName(newName)} </c:unit>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "\n" +
  "        <AddComment>\n" +
  "            <source>\n" +
  "                <thisLib:TableComment table=\"\u{24}{table}\" xpl:return=\"tableComment\"/>\n" +
  "                <c:if test=\"\u{24}{tableComment}\"><![CDATA[\n" +
  "   ALTER TABLE \u{24}{dialect.escapeSQLName(table.tableName)} COMMENT \u{24}{dialect.getStringLiteral(tableComment)};\n" +
  "                ]]></c:if>\n" +
  "\n" +
  "                <!--                <c:for var=\"col\" items=\"\u{24}{table.columns}\">-->\n" +
  "                <!--                    <thisLib:ColumnComment col=\"\u{24}{col}\" xpl:return=\"colComment\"/>-->\n" +
  "                <!--                    <c:if test=\"\u{24}{colComment}\">-->\n" +
  "                <!--                        ALTER TABLE \u{24}{dialect.escapeSQLName(table.tableName)} MODIFY \u{24}{dialect.escapeSQLName(col.code)}-->\n" +
  "                <!--                        COMMENT \u{24}{dialect.getStringLiteral(colComment)};-->\n" +
  "                <!--                    </c:if>-->\n" +
  "                <!--                </c:for>-->\n" +
  "            </source>\n" +
  "        </AddComment>\n" +
  "\n" +
  "        <!-- MySQL 8 拒绝显式 NULL 的主键列（error 1171），主键列无条件 NOT NULL -->\n" +
  "        <ColNullDef>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ \u{24}{col.primary or (col.mandatory and !allNullable) ? 'NOT NULL' : 'NULL'} ]]></c:unit>\n" +
  "            </source>\n" +
  "        </ColNullDef>\n" +
  "\n" +
  "        <DefaultValue>\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <attr name=\"allNullable\" type=\"Boolean\" implicit=\"true\"/>\n" +
  "            <source x:override=\"prepend\">\n" +
  "                <c:if test=\"\u{24}{!col.defaultValue and col.stdSqlType.toString() == 'TIMESTAMP' and col.mandatory and !allNullable}\">\n" +
  "                    <c:unit><![CDATA[ DEFAULT CURRENT_TIMESTAMP(3) ]]></c:unit>\n" +
  "                    <c:script>\n" +
  "                        return;\n" +
  "                    </c:script>\n" +
  "                </c:if>\n" +
  "\n" +
  "                <c:if test=\"\u{24}{col.defaultValue and col.stdSqlType.toString() == 'DATE'}\">\n" +
  "                    <c:unit><![CDATA[ default '\u{24}{col.normalizedDefaultValue}' ]]></c:unit>\n" +
  "                    <c:script>return;</c:script>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </DefaultValue>\n" +
  "\n" +
  "        <ColCommentDef>\n" +
  "            <source>\n" +
  "                <thisLib:ColumnComment col=\"\u{24}{col}\" xpl:return=\"colComment\"/>\n" +
  "                <!-- WI15 plan 2677 Phase 3：无注释列不渲染 COMMENT 子句（此前\n" +
  "                     displayName/comment 均为 null 时会渲染出 COMMENT 'null'）。 -->\n" +
  "                <c:if test=\"\u{24}{colComment}\">\n" +
  "                    <c:unit><![CDATA[   COMMENT \u{24}{dialect.getStringLiteral(colComment)}]]></c:unit>\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </ColCommentDef>\n" +
  "\n" +
  "        <!-- InnoDB 索引键上限 3072 字节：utf8mb4 下 VARCHAR 超过 768 字符的唯一键列改为前缀唯一索引 -->\n" +
  "        <UniqueKeyColumns outputMode=\"none\">\n" +
  "            <attr name=\"uniqueKey\" type=\"io.nop.orm.model.OrmUniqueKeyModel\"/>\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const MAX_KEY_CHARS = 768;\n" +
  "                    return uniqueKey.getColumnModelsWithTenant(table).map(col => {\n" +
  "                        let name = dialect.normalizeColumnName(col.code);\n" +
  "                        let type = col.stdSqlType.toString();\n" +
  "                        if ((type == 'VARCHAR' || type == 'CHAR') && col.precision > MAX_KEY_CHARS) {\n" +
  "                            return name + '(' + MAX_KEY_CHARS + ')';\n" +
  "                        }\n" +
  "                        return name;\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </UniqueKeyColumns>\n" +
  "\n" +
  "        <TableCollation>\n" +
  "            <source>CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_as_cs</source>\n" +
  "        </TableCollation>\n" +
  "\n" +
  "\n" +
  "        <AddTenantIdToPrimaryKey outputMode=\"text\">\n" +
  "            <attr name=\"table\" type=\"io.nop.orm.model.IEntityModel\"/>\n" +
  "            <attr name=\"dialect\" type=\"io.nop.dao.dialect.IDialect\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.escapeSQLName(table.tableName)} drop primary key</c:unit>\n" +
  "                <c:unit>;&#10;</c:unit>\n" +
  "                <c:unit>alter table \u{24}{dialect.escapeSQLName(table.tableName)} add primary key (NOP_TENANT_ID, \u{24}{\n" +
  "                table.compositePk ? table.idProp.columns.map(col=> dialect.escapeSQLName(col.code)).join(',') : dialect.escapeSQLName(table.idProp.code)})</c:unit>\n" +
  "            </source>\n" +
  "        </AddTenantIdToPrimaryKey>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_59
let xlib_text_59 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<!--\n" +
  "  WI15 plan 2677 Phase 3：mysql5.7 方言此前没有 ddl_xlib 文件（render 层经 DdlSyntax\n" +
  "  名字族分支渲染）。重接线后 DDL 唯一来源是 ddl_xlib，因此本文件继承 mysql 覆盖，\n" +
  "  保证 mysql5.7 的建表/加列/改列/索引面不退化为类型化不支持。\n" +
  "-->\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl_mysql.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <!-- WI16 plan 2678 D4 2a：mysql5.7 的 CHANGE COLUMN 需要完整列定义（change\n" +
  "             模型不携带类型），显式覆盖 RenameColumn 为类型化“不支持”，阻断从\n" +
  "             ddl_mysql.xlib 静默继承 RENAME COLUMN（空 tags 不能阻止继承）。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.api.core.exceptions.NopException;\n" +
  "                    import io.nop.dao.DaoErrors;\n" +
  "                    throw new NopException(DaoErrors.ERR_SQL_FEATURE_NOT_SUPPORTED)\n" +
  "                        .param(DaoErrors.ARG_SQL_TEXT, \"renameColumn\");\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_60
let xlib_text_60 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <!-- WI15 plan 2677 Phase 3：oracle 自增列子句（12c+ identity 形态）。 -->\n" +
  "        <AutoIncrementClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ GENERATED BY DEFAULT AS IDENTITY]]></c:unit>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "\n" +
  "        <!-- WI16 plan 2678 D4(a)：oracle 改列名语法，逐文件独立覆盖。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename column \u{24}{dialect.normalizeColumnName(colName)} to \u{24}{dialect.normalizeColumnName(newName)} </c:unit>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：oracle 的 DROP INDEX 按索引名单独解析。 -->\n" +
  "        <DropIndex>\n" +
  "            <source>\n" +
  "                <c:unit>drop index \u{24}{dialect.escapeSQLName(index.name)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropIndex>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：oracle 只支持 add，不接受 add column；\n" +
  "             整列定义在括号内。 -->\n" +
  "        <AddColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName)} add (</c:unit>\n" +
  "                <c:unit><![CDATA[ \u{24}{dialect.normalizeColumnName(col.code)} ]]></c:unit>\n" +
  "                <thisLib:ColSqlType/>\n" +
  "                <thisLib:ColAutoIncrementDef/>\n" +
  "                <thisLib:DefaultValue allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:ColNullDef allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:ColCommentDef/>\n" +
  "                <c:unit>)</c:unit>\n" +
  "            </source>\n" +
  "        </AddColumn>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：oracle 用 modify (col ...) 括号形态替换整列\n" +
  "             定义（迁移 alterColumn 语义；nullability/default 变更必须携带新类型，\n" +
  "             该行为校验在迁移侧 handler 前置检查）。 -->\n" +
  "        <ModifyColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"oldCol\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[alter table \u{24}{dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName)} modify (]]></c:unit>\n" +
  "                <c:unit><![CDATA[ \u{24}{dialect.normalizeColumnName(col.code)} ]]></c:unit>\n" +
  "                <thisLib:ColSqlType/>\n" +
  "                <thisLib:ColNullDef allNullable=\"\u{24}{false}\"/>\n" +
  "                <thisLib:DefaultValue allNullable=\"\u{24}{false}\"/>\n" +
  "                <c:unit>)</c:unit>\n" +
  "            </source>\n" +
  "        </ModifyColumn>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_61
let xlib_text_61 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" x:extends=\"ddl.xlib\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <!-- WI15 plan 2677 Phase 3：postgresql 自增列子句（标准 identity 形态）。 -->\n" +
  "        <AutoIncrementClause>\n" +
  "            <source>\n" +
  "                <c:unit><![CDATA[ GENERATED BY DEFAULT AS IDENTITY]]></c:unit>\n" +
  "            </source>\n" +
  "        </AutoIncrementClause>\n" +
  "\n" +
  "        <!-- WI16 plan 2678 D4(a)：postgresql 改列名语法，逐文件独立覆盖。 -->\n" +
  "        <RenameColumn>\n" +
  "            <source>\n" +
  "                <c:unit>alter table \u{24}{dialect.normalizeTableName(tableName)} rename column \u{24}{dialect.normalizeColumnName(colName)} to \u{24}{dialect.normalizeColumnName(newName)} </c:unit>\n" +
  "            </source>\n" +
  "        </RenameColumn>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：postgresql 的 DROP INDEX 按索引名单独解析，\n" +
  "             不接受 MySQL 的 ON TABLE 子句。 -->\n" +
  "        <DropIndex>\n" +
  "            <source>\n" +
  "                <c:unit>drop index \u{24}{dialect.escapeSQLName(index.name)}</c:unit>\n" +
  "            </source>\n" +
  "        </DropIndex>\n" +
  "\n" +
  "        <!-- WI15 plan 2677 Phase 3：postgresql 的 ALTER COLUMN 不接受链式子句，\n" +
  "             按变更面拆分多条语句（迁移 alterColumn 语义）。col 为新列状态，\n" +
  "             oldCol 为旧列状态；仅渲染发生变化的方面。 -->\n" +
  "        <ModifyColumn outputMode=\"text\">\n" +
  "            <attr name=\"col\" implicit=\"true\"/>\n" +
  "            <attr name=\"oldCol\" implicit=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let t = dialect.normalizeTableName(shardTableName ?? col.ownerEntityModel.tableName);\n" +
  "                    let c = dialect.normalizeColumnName(col.code);\n" +
  "                    let stmts = [];\n" +
  "                    let typeChanged = col.stdSqlType != oldCol.stdSqlType\n" +
  "                        or col.precision != oldCol.precision or col.scale != oldCol.scale;\n" +
  "                    if (typeChanged) {\n" +
  "                        stmts.add('alter table ' + t + ' alter column ' + c + ' type '\n" +
  "                            + dialect.stdToNativeSqlType(col.stdSqlType, col.precision, col.scale));\n" +
  "                    }\n" +
  "                    if (col.mandatory != oldCol.mandatory) {\n" +
  "                        stmts.add('alter table ' + t + ' alter column ' + c\n" +
  "                            + (col.mandatory ? ' SET NOT NULL' : ' DROP NOT NULL'));\n" +
  "                    }\n" +
  "                    if (col.defaultValue != oldCol.defaultValue and col.defaultValue != null) {\n" +
  "                        let def = col.defaultValue;\n" +
  "                        let isFunction = def instanceof String and dialect.getFunction(def) != null;\n" +
  "                        let literal = isFunction ? def : dialect.getValueLiteral(col.normalizedDefaultValue);\n" +
  "                        stmts.add('alter table ' + t + ' alter column ' + c + ' SET DEFAULT ' + literal);\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "                <c:unit>\u{24}{stmts.join(';\\n')}</c:unit>\n" +
  "            </source>\n" +
  "        </ModifyColumn>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_62
let xlib_text_62 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <diagrams outputMode=\"xml\">\n" +
  "            <attr name=\"model\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "\n" +
  "            </source>\n" +
  "        </diagrams>\n" +
  "\n" +
  "        <for-each-table outputMode=\"xml\">\n" +
  "            <attr name=\"model\" implicit=\"true\"/>\n" +
  "            <slot name=\"default\">\n" +
  "                <arg name=\"table\" implicit=\"true\"/>\n" +
  "                <arg name=\"index\" implicit=\"true\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:for var=\"table\" items=\"\u{24}{model.entities}\" index=\"index\">\n" +
  "                    <c:unit xpl:slot=\"default\" xpl:slotArgs=\"{table,index}\"/>\n" +
  "                </c:for>\n" +
  "            </source>\n" +
  "        </for-each-table>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_63
let xlib_text_63 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:i18n-en=\"i18n-en\" xmlns:thisLib=\"thisLib\" xmlns:c=\"c\" xmlns:xpl=\"xpl\"\n" +
  "     xmlns:feature=\"feature\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <!--\n" +
  "        在_app.orm.xml的<x:post-extends>段中会调用这个标签函数，从而为实体增加相应扩展支持\n" +
  "        -->\n" +
  "        <DefaultPostExtends outputMode=\"xml\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <thisLib:ForceDynamicEntitySupport/>\n" +
  "                <thisLib:DelTagSupport/>\n" +
  "                <thisLib:JsonComponentSupport/>\n" +
  "                <thisLib:XmlComponentSupport/>\n" +
  "                <thisLib:ExtFieldsSupport/>\n" +
  "                <thisLib:FileComponentSupport/>\n" +
  "                <thisLib:TenantSupport feature:on=\"nop.orm.enable-tenant-by-default\"/>\n" +
  "            </source>\n" +
  "        </DefaultPostExtends>\n" +
  "\n" +
  "        <DefaultGenExtends outputMode=\"xml\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\" />\n" +
  "            <source>\n" +
  "                <thisLib:StdSysFieldsSupport xpl:if=\"_dsl_root.attrBoolean('ext:useStdSysFields')\"/>\n" +
  "            </source>\n" +
  "        </DefaultGenExtends>\n" +
  "\n" +
  "        <StdSysFieldsSupport outputMode=\"xml\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\" />\n" +
  "            <source>\n" +
  "              <orm>\n" +
  "                <entities>\n" +
  "                  <c:for var=\"entityNode\" items=\"\u{24}{_dsl_root.childByTag('entities').children}\">\n" +
  "                    <entity name=\"\u{24}{entityNode.getAttr('name')}\" xpl:if=\"!entityNode.containsTag('no-sys-fields')\">\n" +
  "                        <column code=\"VERSION\" displayName=\"数据版本\" domain=\"version\" mandatory=\"true\" name=\"version\"\n" +
  "                                propId=\"-1\"\n" +
  "                                stdDataType=\"long\" stdSqlType=\"BIGINT\" i18n-en:displayName=\"Version\"/>\n" +
  "                        <column code=\"CREATED_BY\" displayName=\"创建人\" domain=\"createdBy\" mandatory=\"true\"\n" +
  "                                name=\"createdBy\"\n" +
  "                                precision=\"50\" propId=\"-1\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                i18n-en:displayName=\"Created By\"/>\n" +
  "                        <column code=\"CREATE_TIME\" displayName=\"创建时间\" domain=\"createTime\" mandatory=\"true\"\n" +
  "                                name=\"createTime\"\n" +
  "                                propId=\"-1\" stdDataType=\"timestamp\" stdSqlType=\"TIMESTAMP\"\n" +
  "                                i18n-en:displayName=\"Create Time\"/>\n" +
  "                        <column code=\"UPDATED_BY\" displayName=\"修改人\" domain=\"updatedBy\" mandatory=\"true\"\n" +
  "                                name=\"updatedBy\"\n" +
  "                                precision=\"50\" propId=\"-1\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                i18n-en:displayName=\"Updated By\"/>\n" +
  "                        <column code=\"UPDATE_TIME\" displayName=\"修改时间\" domain=\"updateTime\" mandatory=\"true\"\n" +
  "                                name=\"updateTime\"\n" +
  "                                propId=\"-1\" stdDataType=\"timestamp\" stdSqlType=\"TIMESTAMP\"\n" +
  "                                i18n-en:displayName=\"Update Time\"/>\n" +
  "                    </entity>\n" +
  "                  </c:for>\n" +
  "                </entities>\n" +
  "              </orm>\n" +
  "            </source>\n" +
  "        </StdSysFieldsSupport>\n" +
  "\n" +
  "        <ForceDynamicEntitySupport outputMode=\"none\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source><![CDATA[\n" +
  "               if(_dsl_root.attrBoolean('orm:forceDynamicEntity')){\n" +
  "                  _dsl_root.childByTag('entities').forEachChild(entityNode=>{\n" +
  "                     if(entityNode.attrCsvSet('tagSet')?.contains('kv-table')){\n" +
  "                        entityNode.setAttr('className', 'io.nop.orm.support.DynamicOrmKeyValueTable');\n" +
  "                     }else{\n" +
  "                        entityNode.setAttr('className','io.nop.orm.support.DynamicOrmEntity');\n" +
  "                     }\n" +
  "                  });\n" +
  "               }\n" +
  "            ]]></source>\n" +
  "        </ForceDynamicEntitySupport>\n" +
  "\n" +
  "        <ForceUseIdSupport outputMode=\"none\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    _dsl_root.childByTag('entities').forEachChild(entityNode=>{\n" +
  "                      const idCol = entityNode.childByTag('columns').childByAttr('name','id_');\n" +
  "                      if(idCol != null)\n" +
  "                         idCol.setAttr('name','id');\n" +
  "                      entityNode.childByTag('relations')?.forEachChild(relNode=>{\n" +
  "                        relNode.childByTag('join')?.forEachChild(joinNode=>{\n" +
  "                           if(joinNode.getAttr('leftProp') == 'id_'){\n" +
  "                              joinNode.setAttr('leftProp','id');\n" +
  "                           }else if(joinNode.getAttr('rightProp') == 'id_'){\n" +
  "                              joinNode.setAttr('rightProp','id');\n" +
  "                           }\n" +
  "                        });\n" +
  "                      });\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </ForceUseIdSupport>\n" +
  "\n" +
  "        <DelTagSupport>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    _dsl_root.childByTag('entities')?.children?.forEach(entity=>{\n" +
  "                      entity.childByTag('columns')?.children?.forEach(col=>{\n" +
  "                         if(col.attrCsvSet('tagSet')?.contains('del')){\n" +
  "                            col.removeAttr('propId');\n" +
  "                            col.setAttr('x:override','remove');\n" +
  "                            col.setAttr('notGenCode',true);\n" +
  "                         }\n" +
  "                      });\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DelTagSupport>\n" +
  "\n" +
  "        <JsonComponentSupport outputMode=\"node\">\n" +
  "            <!--\n" +
  "             _dsl_root为元编程阶段可访问的配置文件根节点\n" +
  "            -->\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <orm>\n" +
  "                    <entities>\n" +
  "                        <c:for var=\"entityNode\" items=\"\u{24}{_dsl_root.childByTag('entities').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                                if(entityNode.attrBoolean('x:abstract'))\n" +
  "                                    continue;\n" +
  "                                if(entityNode.attrText('x:override') == 'remove')\n" +
  "                                    continue;\n" +
  "                                let jsonCols = entityNode.childByTag('columns').children.filter(colNode=>{\n" +
  "                                      return colNode.attrCsvSet('tagSet')?.contains('json') || colNode.getAttr('stdDomain') == 'json';\n" +
  "                                   });\n" +
  "                            ]]></c:script>\n" +
  "                            <!--\n" +
  "                            标记了是json字段，则追加component定义。\n" +
  "                            -->\n" +
  "                            <entity name=\"\u{24}{entityNode.getAttr('name')}\" xpl:if=\"!jsonCols.empty\">\n" +
  "                                <components>\n" +
  "                                    <c:for var=\"colNode\" items=\"\u{24}{jsonCols}\">\n" +
  "                                        <c:script>\n" +
  "                                            const pub =\n" +
  "                                            !colNode.attrCsvSet('tagSet')?.contains('not-pub')\n" +
  "                                        </c:script>\n" +
  "                                        <component name=\"\u{24}{colNode.getAttr('name')}Component\" needFlush=\"true\"\n" +
  "                                                   notGenCode=\"\u{24}{colNode.getAttr('notGenCode')}\"\n" +
  "                                                   tagSet=\"json\u{24}{pub and ',pub,edit'}\"\n" +
  "                                                   className=\"io.nop.orm.component.JsonOrmComponent\">\n" +
  "                                            <prop name=\"_jsonText\" column=\"\u{24}{colNode.getAttr('name')}\"/>\n" +
  "                                        </component>\n" +
  "                                    </c:for>\n" +
  "                                </components>\n" +
  "                            </entity>\n" +
  "                        </c:for>\n" +
  "                    </entities>\n" +
  "                </orm>\n" +
  "            </source>\n" +
  "        </JsonComponentSupport>\n" +
  "\n" +
  "        <XmlComponentSupport outputMode=\"node\">\n" +
  "            <!--\n" +
  "             _dsl_root为元编程阶段可访问的配置文件根节点\n" +
  "            -->\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <orm>\n" +
  "                    <entities>\n" +
  "                        <c:for var=\"entityNode\" items=\"\u{24}{_dsl_root.childByTag('entities').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                                if(entityNode.attrBoolean('x:abstract'))\n" +
  "                                    continue;\n" +
  "                                if(entityNode.attrText('x:override') == 'remove')\n" +
  "                                    continue;\n" +
  "                                let xmlCols = entityNode.childByTag('columns').children.filter(colNode=>{\n" +
  "                                      return colNode.attrCsvSet('tagSet')?.contains('xml') || colNode.getAttr('stdDomain') == 'xml';\n" +
  "                                   });\n" +
  "                            ]]></c:script>\n" +
  "                            <!--\n" +
  "                            标记了是json字段，则追加component定义。\n" +
  "                            -->\n" +
  "                            <entity name=\"\u{24}{entityNode.getAttr('name')}\" xpl:if=\"!xmlCols.empty\">\n" +
  "                                <components>\n" +
  "                                    <c:for var=\"colNode\" items=\"\u{24}{xmlCols}\">\n" +
  "                                        <c:script>\n" +
  "                                            const pub =\n" +
  "                                            !colNode.attrCsvSet('tagSet')?.contains('not-pub')\n" +
  "                                        </c:script>\n" +
  "                                        <component name=\"\u{24}{colNode.getAttr('name')}XmlComponent\" needFlush=\"true\"\n" +
  "                                                   notGenCode=\"\u{24}{colNode.getAttr('notGenCode')}\"\n" +
  "                                                   tagSet=\"xml\u{24}{pub and ',pub,edit'}\"\n" +
  "                                                   className=\"io.nop.orm.component.XmlOrmComponent\">\n" +
  "                                            <prop name=\"xmlText\" column=\"\u{24}{colNode.getAttr('name')}\"/>\n" +
  "                                        </component>\n" +
  "                                    </c:for>\n" +
  "                                </components>\n" +
  "                            </entity>\n" +
  "                        </c:for>\n" +
  "                    </entities>\n" +
  "                </orm>\n" +
  "            </source>\n" +
  "        </XmlComponentSupport>\n" +
  "\n" +
  "        <!--\n" +
  "        识别use-ext-field配置，自动生成扩展字段所需要的关联属性配置\n" +
  "        -->\n" +
  "        <ExtFieldsSupport outputMode=\"node\">\n" +
  "            <!--\n" +
  "             _dsl_root为元编程阶段可访问的配置文件根节点\n" +
  "            -->\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let entityNodes = _dsl_root.childByTag('entities').children\n" +
  "                        .filter(child=> child.attrCsvSet('tagSet')?.contains('use-ext-field'));\n" +
  "                    let useSysExtFields = false;\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "                <orm xpl:if=\"!entityNodes.empty\">\n" +
  "                    <entities>\n" +
  "                        <c:for var=\"entityNode\" items=\"\u{24}{entityNodes}\">\n" +
  "                            <c:choose>\n" +
  "                                <when test=\"\u{24}{entityNode.attrCsvSet('tagSet').contains('local-ext')}\">\n" +
  "                                    <thisLib:GenLocalExtFieldSupport\n" +
  "                                            entityNode=\"\u{24}{entityNode}\"\n" +
  "                                            genExtTable=\"\u{24}{_dsl_root.childByTag('entities')\n" +
  "                                                .childByAttr('name',entityNode.getAttr('name')+'Ext') == null}\"/>\n" +
  "                                </when>\n" +
  "                                <otherwise>\n" +
  "                                    <c:script>useSysExtFields = true;</c:script>\n" +
  "                                    <entity name=\"\u{24}{entityNode.getAttr('name')}\">\n" +
  "                                        <relations>\n" +
  "                                            <to-many name=\"extFields\"\n" +
  "                                                     refEntityName=\"io.nop.sys.dao.entity.NopSysExtField\"\n" +
  "                                                     keyProp=\"fieldName\">\n" +
  "                                                <join>\n" +
  "                                                    <on leftProp=\"id\" rightProp=\"entityId\"/>\n" +
  "                                                    <on leftValue=\"\u{24}{entityNode.getAttr('name')}\"\n" +
  "                                                        rightProp=\"entityName\"/>\n" +
  "                                                </join>\n" +
  "                                            </to-many>\n" +
  "                                        </relations>\n" +
  "                                    </entity>\n" +
  "                                </otherwise>\n" +
  "                            </c:choose>\n" +
  "                        </c:for>\n" +
  "                        <c:if test=\"\u{24}{useSysExtFields and !_dsl_root.childByTag('entities').childByAttr('name','io.nop.sys.dao.entity.NopSysExtField')}\">\n" +
  "                            <!-- 引入外部表定义 -->\n" +
  "                            <entity\n" +
  "                                    displayName=\"扩展字段\" name=\"io.nop.sys.dao.entity.NopSysExtField\"\n" +
  "                                    registerShortName=\"true\" notGenCode=\"true\"\n" +
  "                                    tableName=\"nop_sys_ext_field\" i18n-en:displayName=\"Extension Field\">\n" +
  "                                <columns>\n" +
  "                                    <column code=\"ENTITY_NAME\" displayName=\"实体名\" mandatory=\"true\" name=\"entityName\"\n" +
  "                                            precision=\"200\"\n" +
  "                                            primary=\"true\" propId=\"1\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                            i18n-en:displayName=\"Entity Name\"/>\n" +
  "                                    <column code=\"ENTITY_ID\" displayName=\"实体ID\" mandatory=\"true\" name=\"entityId\"\n" +
  "                                            precision=\"100\"\n" +
  "                                            primary=\"true\" propId=\"2\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                            i18n-en:displayName=\"Entity ID\"/>\n" +
  "                                    <column code=\"FIELD_NAME\" displayName=\"字段名\" mandatory=\"true\" name=\"fieldName\"\n" +
  "                                            precision=\"100\"\n" +
  "                                            primary=\"true\" propId=\"3\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                            i18n-en:displayName=\"Field Name\"/>\n" +
  "                                </columns>\n" +
  "                            </entity>\n" +
  "                        </c:if>\n" +
  "                    </entities>\n" +
  "                </orm>\n" +
  "            </source>\n" +
  "        </ExtFieldsSupport>\n" +
  "\n" +
  "        <GenLocalExtFieldSupport outputMode=\"node\">\n" +
  "            <attr name=\"entityNode\"/>\n" +
  "            <attr name=\"genExtTable\">\n" +
  "                <description>是否自动生成扩展表定义</description>\n" +
  "            </attr>\n" +
  "\n" +
  "            <source>\n" +
  "                <entity name=\"\u{24}{entityNode.getAttr('name')}\">\n" +
  "                    <relations>\n" +
  "                        <to-many name=\"extFields\" refEntityName=\"\u{24}{entityNode.getAttr('name')}Ext\" keyProp=\"fieldName\">\n" +
  "                            <join>\n" +
  "                                <on leftProp=\"id\" rightProp=\"entityId\"/>\n" +
  "                            </join>\n" +
  "                        </to-many>\n" +
  "                    </relations>\n" +
  "                </entity>\n" +
  "\n" +
  "                <!-- 自动生成一个扩展表配置 -->\n" +
  "                <entity name=\"\u{24}{entityNode.getAttr('name')}Ext\" tableName=\"\u{24}{entityNode.getAttr('tableName')}_ext\"\n" +
  "                        className=\"io.nop.orm.support.DynamicOrmKeyValueTable\" versionProp=\"version\"\n" +
  "                        createTimeProp=\"createTime\" createrProp=\"createdBy\" tagSet=\"kv-table\" kvTable=\"true\"\n" +
  "                        updateTimeProp=\"updateTime\" updaterProp=\"updatedBy\" notGenCode=\"true\"\n" +
  "                        displayName=\"扩展属性\" i18n-en:displayName=\"Extension Fields\" xpl:if=\"genExtTable\"\n" +
  "                >\n" +
  "                    <columns>\n" +
  "                        <column code=\"ENTITY_ID\" displayName=\"实体ID\" mandatory=\"true\" name=\"entityId\" precision=\"100\"\n" +
  "                                primary=\"true\" propId=\"2\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                i18n-en:displayName=\"Entity ID\"/>\n" +
  "                        <column code=\"FIELD_NAME\" displayName=\"字段名\" mandatory=\"true\" name=\"fieldName\" precision=\"100\"\n" +
  "                                primary=\"true\" propId=\"3\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                i18n-en:displayName=\"Field Name\"/>\n" +
  "                        <column code=\"FIELD_TYPE\" displayName=\"字段类型\" mandatory=\"true\" name=\"fieldType\" propId=\"4\"\n" +
  "                                stdDataType=\"int\" stdSqlType=\"INTEGER\" i18n-en:displayName=\"Field Type\"/>\n" +
  "                        <column code=\"DECIMAL_SCALE\" displayName=\"浮点精度\" name=\"decimalScale\" propId=\"5\"\n" +
  "                                stdDataType=\"byte\"\n" +
  "                                stdSqlType=\"TINYINT\" i18n-en:displayName=\"Decimal Scale\"/>\n" +
  "                        <column code=\"DECIMAL_VALUE\" displayName=\"浮点值\" name=\"decimalValue\" precision=\"24\" propId=\"6\"\n" +
  "                                scale=\"8\"\n" +
  "                                stdDataType=\"decimal\" stdSqlType=\"DECIMAL\" i18n-en:displayName=\"Decimal Value\"/>\n" +
  "                        <column code=\"DATE_VALUE\" displayName=\"日期值\" name=\"dateValue\" propId=\"7\" stdDataType=\"date\"\n" +
  "                                stdSqlType=\"DATE\" i18n-en:displayName=\"Date Value\"/>\n" +
  "                        <column code=\"TIMESTAMP_VALUE\" displayName=\"时间点值\" name=\"timestampValue\" propId=\"8\"\n" +
  "                                stdDataType=\"timestamp\" stdSqlType=\"TIMESTAMP\" i18n-en:displayName=\"Timestamp Value\"/>\n" +
  "                        <column code=\"STRING_VALUE\" displayName=\"字符串值\" name=\"stringValue\" precision=\"4000\"\n" +
  "                                propId=\"9\"\n" +
  "                                stdDataType=\"string\" stdSqlType=\"VARCHAR\" i18n-en:displayName=\"String Value\"/>\n" +
  "                        <column code=\"VERSION\" displayName=\"数据版本\" domain=\"version\" mandatory=\"true\" name=\"version\"\n" +
  "                                propId=\"10\"\n" +
  "                                stdDataType=\"int\" stdSqlType=\"INTEGER\" i18n-en:displayName=\"Version\"/>\n" +
  "                        <column code=\"CREATED_BY\" displayName=\"创建人\" domain=\"createdBy\" mandatory=\"true\"\n" +
  "                                name=\"createdBy\"\n" +
  "                                precision=\"50\" propId=\"11\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                i18n-en:displayName=\"Created By\"/>\n" +
  "                        <column code=\"CREATE_TIME\" displayName=\"创建时间\" domain=\"createTime\" mandatory=\"true\"\n" +
  "                                name=\"createTime\"\n" +
  "                                propId=\"12\" stdDataType=\"timestamp\" stdSqlType=\"TIMESTAMP\"\n" +
  "                                i18n-en:displayName=\"Create Time\"/>\n" +
  "                        <column code=\"UPDATED_BY\" displayName=\"修改人\" domain=\"updatedBy\" mandatory=\"true\"\n" +
  "                                name=\"updatedBy\"\n" +
  "                                precision=\"50\" propId=\"13\" stdDataType=\"string\" stdSqlType=\"VARCHAR\"\n" +
  "                                i18n-en:displayName=\"Updated By\"/>\n" +
  "                        <column code=\"UPDATE_TIME\" displayName=\"修改时间\" domain=\"updateTime\" mandatory=\"true\"\n" +
  "                                name=\"updateTime\"\n" +
  "                                propId=\"14\" stdDataType=\"timestamp\" stdSqlType=\"TIMESTAMP\"\n" +
  "                                i18n-en:displayName=\"Update Time\"/>\n" +
  "                        <column code=\"REMARK\" displayName=\"备注\" name=\"remark\" precision=\"200\" propId=\"15\"\n" +
  "                                stdDataType=\"string\"\n" +
  "                                stdSqlType=\"VARCHAR\" i18n-en:displayName=\"Remark\"/>\n" +
  "                    </columns>\n" +
  "                </entity>\n" +
  "            </source>\n" +
  "        </GenLocalExtFieldSupport>\n" +
  "\n" +
  "        <FileComponentSupport outputMode=\"node\">\n" +
  "            <!--\n" +
  "             _dsl_root为元编程阶段可访问的配置文件根节点\n" +
  "            -->\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <orm>\n" +
  "                    <entities>\n" +
  "                        <c:for var=\"entityNode\" items=\"\u{24}{_dsl_root.childByTag('entities').children}\">\n" +
  "                            <c:script><![CDATA[\n" +
  "                                if(entityNode.attrBoolean('x:abstract'))\n" +
  "                                    continue;\n" +
  "                                if(entityNode.attrText('x:override') == 'remove')\n" +
  "                                    continue;\n" +
  "                                let fileCols = entityNode.childByTag('columns').children.filter(colNode=>{\n" +
  "                                      return colNode.getAttr('stdDomain') == 'file' || colNode.getAttr('stdDomain') == 'file-list';\n" +
  "                                   });\n" +
  "                            ]]></c:script>\n" +
  "                            <!--\n" +
  "                            标记了是json字段，则追加component定义。\n" +
  "                            -->\n" +
  "                            <entity name=\"\u{24}{entityNode.getAttr('name')}\" xpl:if=\"!fileCols.empty\">\n" +
  "                                <components>\n" +
  "                                    <c:for var=\"colNode\" items=\"\u{24}{fileCols}\">\n" +
  "                                        <c:script>\n" +
  "                                            const pub =\n" +
  "                                            !colNode.attrCsvSet('tagSet')?.contains('not-pub')\n" +
  "                                        </c:script>\n" +
  "                                        <component name=\"\u{24}{colNode.getAttr('name')}Component\" needFlush=\"true\"\n" +
  "                                                   notGenCode=\"\u{24}{colNode.getAttr('notGenCode')}\"\n" +
  "                                                   className=\"io.nop.orm.component.\u{24}{colNode.getAttr('stdDomain') == 'file-list' ? 'OrmFileListComponent' : 'OrmFileComponent'}\">\n" +
  "                                            <prop name=\"filePath\" column=\"\u{24}{colNode.getAttr('name')}\"/>\n" +
  "                                        </component>\n" +
  "                                    </c:for>\n" +
  "                                </components>\n" +
  "                            </entity>\n" +
  "                        </c:for>\n" +
  "                    </entities>\n" +
  "                </orm>\n" +
  "            </source>\n" +
  "        </FileComponentSupport>\n" +
  "\n" +
  "        <TenantSupport>\n" +
  "            <!--\n" +
  "               _dsl_root为元编程阶段可访问的配置文件根节点\n" +
  "            -->\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                明确标注了标注no-tenant标签的表不会启用tenant过滤，例如租户表和用户表缺省情况下标注了no-tenant。\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                for(let entityNode of _dsl_root.childByTag('entities').children){\n" +
  "                    if(xpl('thisLib:NotAutoTenant',entityNode))\n" +
  "                       continue;\n" +
  "\n" +
  "                    // 如果没有明确指定是否启用tenant，则缺省启用\n" +
  "                    if(entityNode.getAttr('useTenant') == null){\n" +
  "                       entityNode.setAttr('useTenant',true);\n" +
  "                    }\n" +
  "                }\n" +
  "              ]]></c:script>\n" +
  "            </source>\n" +
  "        </TenantSupport>\n" +
  "\n" +
  "        <NotAutoTenant>\n" +
  "            <attr name=\"entityNode\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    return entityNode.attrCsvSet('tagSet')?.contains('no-tenant')\n" +
  "             ]]></c:script>\n" +
  "            </source>\n" +
  "        </NotAutoTenant>\n" +
  "\n" +
  "        <GenModelFromExcel outputMode=\"node\">\n" +
  "            <attr name=\"path\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"markDelta\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"defaultValueAsNull\" stdDomain=\"boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.xlang.xdsl.DslModelHelper;\n" +
  "                    import io.nop.core.resource.component.ResourceComponentManager;\n" +
  "\n" +
  "                    const ormModel =  ResourceComponentManager.instance().loadComponentModel(path);\n" +
  "                    const ormNode = DslModelHelper.dslModelToXNode('/nop/schema/orm/orm.xdef',ormModel, defaultValueAsNull ?? true);\n" +
  "\n" +
  "                    ormNode.removeAttr('ext:extends');\n" +
  "                    ormNode.setAttr('xmlns:i18n-en','i18n-en');\n" +
  "                    ormNode.setAttr('xmlns:ref-i18n-en','ref-i18n-en');\n" +
  "                    ormNode.setAttr('xmlns:ext','ext');\n" +
  "                    ormNode.setAttr('xmlns:orm-gen','orm-gen');\n" +
  "                    ormNode.setAttr('xmlns:xpl','xpl');\n" +
  "                    ormNode.setAttr('xmlns:ui','ui');\n" +
  "                    ormNode.prependBodyXml(`<x:post-extends x:override=\"replace\"><orm-gen:DefaultPostExtends xpl:lib=\"/nop/orm/xlib/orm-gen.xlib\" /></x:post-extends>`);\n" +
  "\n" +
  "                    if(markDelta){\n" +
  "                        ormNode.makeChild(\"entities\").forEachChild(child=>child.addTagSet('delta'));\n" +
  "                    }\n" +
  "                    \u{24}out.appendChild(ormNode);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenModelFromExcel>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_64
let xlib_text_64 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <GenOrm outputMode=\"xml\">\n" +
  "            <description>根据PDMiner的设计文件生成orm模型</description>\n" +
  "\n" +
  "            <attr name=\"src\" type=\"String\" stdDomain=\"v-path\"/>\n" +
  "            <attr name=\"versionCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"tenantCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"createrCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"createTimeCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"updaterCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"updateTimeCol\" type=\"String\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.lang.json.JsonTool;\n" +
  "                    let json = JsonTool.loadJson(src);\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "                <thisLib:GenOrmFromJson json=\"\u{24}{json}\"\n" +
  "                                        versionCol=\"\u{24}{versionCol}\"\n" +
  "                                        tenantCol=\"\u{24}{tenantCol}\"\n" +
  "                                        createrCol=\"\u{24}{createrCol}\"\n" +
  "                                        createTimeCol=\"\u{24}{createTimeCol}\"\n" +
  "                                        updaterCol=\"\u{24}{updaterCol}\"\n" +
  "                                        updateTimeCol=\"\u{24}{updateTimeCol}\" />\n" +
  "            </source>\n" +
  "        </GenOrm>\n" +
  "\n" +
  "        <GenOrmFromJson outputMode=\"xml\">\n" +
  "            <description>根据PDMiner的设计文件生成orm模型</description>\n" +
  "\n" +
  "            <attr name=\"json\" type=\"any\" />\n" +
  "            <attr name=\"versionCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"tenantCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"createrCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"createTimeCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"updaterCol\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"updateTimeCol\" type=\"String\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.dao.dialect.DialectManager;\n" +
  "\n" +
  "                    const dialect = DialectManager.instance().getDialect(\"mysql\");\n" +
  "\n" +
  "                    const mySQLId = _.findWhere(json.profile.dataTypeSupports, 'defKey', 'MYSQL').id;\n" +
  "                    logDebug(\"mySQLId={}\",mySQLId);\n" +
  "\n" +
  "                    // 从dataType的id映射到MySQL数据库的数据类型\n" +
  "                    const mapping = _.pluckAsMap(json.dataTypeMapping.mappings,\"id\",mySQLId);\n" +
  "                    logDebug(\"mapping={}\",mapping);\n" +
  "\n" +
  "                    const domains = _.indexBy(json.domains,\"id\");\n" +
  "                    json.domains.forEach(domain=>{\n" +
  "                    domain.stdSqlType = dialect.getNativeType(mapping[domain.applyFor]).stdSqlType;\n" +
  "                    });\n" +
  "\n" +
  "                    // 根据id映射到表定义\n" +
  "                    const tables = _.indexBy(json.entities,\"id\");\n" +
  "                    const views = _.indexBy(json.views,\"id\");\n" +
  "                    const fields = {}\n" +
  "                    tables.values().forEach(table=> table.fields.forEach(field=>{\n" +
  "                    fields[field.id] = field; field.defKey = field.defKey.toUpperCase();\n" +
  "                    }));\n" +
  "                    views.values().forEach(view=> view.fields.forEach(field=>{\n" +
  "                    fields[field.id] = field; field.defKey= field.defKey.toUpperCase();\n" +
  "                    }));\n" +
  "\n" +
  "                    const tablePackages = {}\n" +
  "                    json.viewGroups.forEach(viewGroup =>{\n" +
  "                    // defKey如果是java包名，则\n" +
  "                    if(viewGroup.defKey.indexOf('.') > 0 and viewGroup.defKey.\u{24}isValidClassName()){\n" +
  "                    viewGroup.refEntities.forEach(refEntity=> {\n" +
  "                    tablePackages[refEntity] = viewGroup.defKey;\n" +
  "                    });\n" +
  "                    viewGroup.refViews.forEach(refView => {\n" +
  "                    tablePackages[refView] = viewGroup.defKey;\n" +
  "                    });\n" +
  "                    }\n" +
  "                    });\n" +
  "\n" +
  "                    tables.values().forEach(table=>{\n" +
  "                    if(table.env?.namespace)\n" +
  "                    tablePackages[table.id] = table.env.namespace + '.entity';\n" +
  "                    });\n" +
  "                    views.values().forEach(view=>{\n" +
  "                    if(view.env?.namespace)\n" +
  "                    tablePackages[view.id] = view.env.namespace + '.entity';\n" +
  "                    });\n" +
  "\n" +
  "                    /****\n" +
  "                    const cellToTables = {};\n" +
  "                    const refs = [];\n" +
  "                    json.diagrams.forEach(diagram=>{\n" +
  "                    diagram.canvasData.cells.forEach(cell=>{\n" +
  "                    if(cell.shape == 'table'){\n" +
  "                    cellToTables[cell.id] = tables[cell.originKey];\n" +
  "                    }else if(cell.shape == 'erdRelation'){\n" +
  "                    refs.push(cell);\n" +
  "                    }\n" +
  "                    });\n" +
  "                    });\n" +
  "\n" +
  "                    refs.forEach(ref=>{\n" +
  "                    let leftTable = tables[ref.source.cell];\n" +
  "                    let leftCol = fields[ref.source.port.\u{24}removeTail('%out').\u{24}removeTail('%in')];\n" +
  "                    let rightTable = tables[ref.target.cell];\n" +
  "                    let rightCol = fields[ref.source.port.\u{24}removeTail('%out').\u{24}removeTail('%in')];\n" +
  "                    ref.leftTable = leftTable;\n" +
  "                    ref.leftCol = leftCol;\n" +
  "                    ref.rightTable = rightTable;\n" +
  "                    ref.rightCol = rightCol;\n" +
  "                    leftTable.relations = leftTable.relations || [];\n" +
  "                    leftTable.relations.push(ref);\n" +
  "                    });\n" +
  "                    */\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "                <orm>\n" +
  "                    <domains>\n" +
  "                        <c:for var=\"domain\" items=\"\u{24}{domains.values()}\">\n" +
  "                            <domain name=\"\u{24}{domain.defKey}\" displayName=\"\u{24}{domain.defName}\"\n" +
  "                                    stdSqlType=\"\u{24}{domain.stdSqlType}\"\n" +
  "                                    precision=\"\u{24}{domain.len || null}\" scale=\"\u{24}{domain.scale || null}\"\n" +
  "                            />\n" +
  "                        </c:for>\n" +
  "                    </domains>\n" +
  "\n" +
  "                    <entities>\n" +
  "                        <c:for var=\"entity\" items=\"\u{24}{json.entities}\">\n" +
  "                            <c:script>\n" +
  "                                const colCodeMap = _.indexBy(entity.fields,\"defKey\");\n" +
  "                            </c:script>\n" +
  "                            <entity name=\"\u{24}{tablePackages[entity.id] || 'app'}.\u{24}{entity.defKey.\u{24}camelCase(true)}\"\n" +
  "                                    versionProp=\"\u{24}{colCodeMap[versionCol] ? versionCol.\u{24}camelCase(false):null}\"\n" +
  "                                    useTenant=\"\u{24}{colCodeMap[tenantCol] ? true: null}\"\n" +
  "                                    tenantProp=\"\u{24}{colCodeMap[tenantCol] ? tenantCol.\u{24}camelCase(false) : null}\"\n" +
  "                                    createrProp=\"\u{24}{colCodeMap[createrCol] ? createrCol.\u{24}camelCase(false) : null}\"\n" +
  "                                    createTimeProp=\"\u{24}{colCodeMap[createTimeCol] ? createTimeCol.\u{24}camelCase(false):null}\"\n" +
  "                                    updaterProp=\"\u{24}{colCodeMap[updaterCol] ? updaterCol.\u{24}camelCase(false) : null}\"\n" +
  "                                    updateTimeProp=\"\u{24}{colCodeMap[updateTimeCol]?updateTimeCol.\u{24}camelCase(false):null}\"\n" +
  "                                    tableName=\"\u{24}{entity.defKey.toLowerCase()}\" displayName=\"\u{24}{entity.defName}\">\n" +
  "                                <comment>\u{24}{entity.comment}</comment>\n" +
  "                                <thisLib:GenColumns/>\n" +
  "\n" +
  "                                <thisLib:GenRelations/>\n" +
  "\n" +
  "                                <indexes>\n" +
  "                                    <c:for var=\"index\" items=\"\u{24}{entity.indexes}\">\n" +
  "                                        <index name=\"\u{24}{index.defKey.toLowerCase()}\" displayName=\"\u{24}{index.defName}\"\n" +
  "                                               unique=\"\u{24}{index.unique}\">\n" +
  "                                            <c:for var=\"field\" items=\"\u{24}{index.fields}\">\n" +
  "                                                <column name=\"\u{24}{fields[field.fieldDefKey].defKey.\u{24}camelCase(false)}\"\n" +
  "                                                        desc=\"\u{24}{field.ascOrDesc == 'D'}\"/>\n" +
  "                                            </c:for>\n" +
  "                                        </index>\n" +
  "                                    </c:for>\n" +
  "                                </indexes>\n" +
  "                            </entity>\n" +
  "                        </c:for>\n" +
  "\n" +
  "                        <c:for var=\"entity\" items=\"\u{24}{json.views}\">\n" +
  "                            <c:if test=\"\u{24}{entity.fields.some(fld=>fld.primaryKey)}\">\n" +
  "                                <entity name=\"\u{24}{tablePackages[entity.id]}.\u{24}{entity.defKey.\u{24}camelCase(true)}\"\n" +
  "                                        readonly=\"true\"\n" +
  "                                        tableView=\"true\"\n" +
  "                                        tableName=\"\u{24}{entity.defKey.toLowerCase()}\" displayName=\"\u{24}{entity.defName}\">\n" +
  "\n" +
  "                                    <thisLib:GenColumns/>\n" +
  "                                </entity>\n" +
  "                            </c:if>\n" +
  "                        </c:for>\n" +
  "                    </entities>\n" +
  "                </orm>\n" +
  "            </source>\n" +
  "        </GenOrmFromJson>\n" +
  "\n" +
  "        <GenColumns outputMode=\"xml\">\n" +
  "            <attr name=\"entity\" implicit=\"true\"/>\n" +
  "            <attr name=\"domains\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <columns>\n" +
  "                    <c:for var=\"field\" items=\"\u{24}{entity.fields}\" index=\"idx\">\n" +
  "                        <!--\n" +
  "                        \u{24}{domain.primaryKey || null} 当primaryKey为false时返回null，而代码生成器会自动忽略所有null属性，简化输出内容。\n" +
  "                        -->\n" +
  "                        <column name=\"\u{24}{field.defKey.\u{24}camelCase(false).\u{24}beanPropName()}\" displayName=\"\u{24}{field.defName}\"\n" +
  "                                code=\"\u{24}{field.defKey}\" propId=\"\u{24}{idx+1}\"\n" +
  "                                stdSqlType=\"\u{24}{domains[field.domain]?.stdSqlType ?? field.type}\"\n" +
  "                                stdDataType=\"\u{24}{domains[field.domain]?.stdSqlType?.stdDataType}\"\n" +
  "                                precision=\"\u{24}{field.len || domains[field.domain]?.len || null}\"\n" +
  "                                scale=\"\u{24}{field.scale || domains[field.domain]?.scale || null}\"\n" +
  "                                primary=\"\u{24}{field.primaryKey || null}\"\n" +
  "                                mandatory=\"\u{24}{field.notNull || null}\"\n" +
  "                                tagSet=\"\u{24}{field.autoIncrement? 'seq': null}\" defaultValue=\"\u{24}{field.defaultValue || null}\"\n" +
  "                                uiHint=\"\u{24}{field.uiHint || null}\" comment=\"\u{24}{field.comment || null}\"\n" +
  "                        />\n" +
  "                    </c:for>\n" +
  "                </columns>\n" +
  "            </source>\n" +
  "        </GenColumns>\n" +
  "\n" +
  "        <GenRelations outputMode=\"xml\">\n" +
  "            <attr name=\"entity\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <relations>\n" +
  "\n" +
  "                </relations>\n" +
  "            </source>\n" +
  "        </GenRelations>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_65
let xlib_text_65 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <filter macro=\"true\" outputMode=\"node\">\n" +
  "            <description><![CDATA[\n" +
  "             将 <sql:filter> and o.fld = :param </sql:filter>变换为\n" +
  "                <c:if test=\"\u{24}{!_.isEmpty(param)}\">\n" +
  "                   and o.fld = \u{24}{param}\n" +
  "                </c:if>\n" +
  "            ]]></description>\n" +
  "\n" +
  "            <slot name=\"default\" slotType=\"node\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.core.lang.sql.SqlHelper;\n" +
  "                    import io.nop.core.lang.sql.SQL;\n" +
  "\n" +
  "                    const sb = SqlHelper.markNamedParam(slot_default.contentValue);\n" +
  "                    const cond = sb.markers.map(marker=> \"!_.isEmpty(\"+marker.name.\u{24}replace('.',\"?.\")+\")\").join(\" and \");\n" +
  "                    const sqlText = sb.renderText(marker =>{\n" +
  "                    return \"\u{24}{\" + marker.name.\u{24}replace('.',\"?.\") + \"}\";\n" +
  "                    });\n" +
  "                </c:script>\n" +
  "\n" +
  "                <c:if xpl:ignoreTag=\"true\" test=\"\u{24}{'\u{24}'}{\u{24}{cond}}\">\n" +
  "                    \u{24}{sqlText}\n" +
  "                </c:if>\n" +
  "            </source>\n" +
  "        </filter>\n" +
  "\n" +
  "        <fragment outputMode=\"sql\">\n" +
  "            <attr name=\"id\" mandatory=\"true\"/>\n" +
  "            <attr name=\"sqlLibModel\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>嵌入当前sql-lib库中定义的SQL片段</description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:unit>\u{24}{sqlLibModel.buildFragment(id,\u{24}scope)}</c:unit>\n" +
  "            </source>\n" +
  "        </fragment>\n" +
  "\n" +
  "        <when-dialect conditionTag=\"true\">\n" +
  "            <attr name=\"name\" mandatory=\"true\"/>\n" +
  "            <attr name=\"dialect\" implicit=\"true\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <description>当数据库方言类型为指定类型时返回true</description>\n" +
  "\n" +
  "            <source>\n" +
  "                return dialect.name == name\n" +
  "            </source>\n" +
  "        </when-dialect>\n" +
  "\n" +
  "        <invoke>\n" +
  "            <attr name=\"sqlName\" mandatory=\"true\"/>\n" +
  "            <attr name=\"offset\" type=\"Long\" />\n" +
  "            <attr name=\"limit\" type=\"Long\" />\n" +
  "            <attr name=\"args\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.api.core.beans.LongRangeBean;\n" +
  "                const range = limit > 0 ? new LongRangeBean(offset, limit) : null;\n" +
  "                const sqlLibManager = inject(\"nopSqlLibManager\");\n" +
  "                return sqlLibManager.invoke(sqlName, range, args, \u{24}scope);\n" +
  "            </source>\n" +
  "        </invoke>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_66
let xlib_text_66 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <JdbcDataSet>\n" +
  "            <attr name=\"queryTimeout\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"fetchSize\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"streaming\" type=\"Boolean\" optional=\"true\" />\n" +
  "            <attr name=\"querySpace\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"xptRt\" type=\"io.nop.report.core.engine.IXptRuntime\" implicit=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"source\" outputMode=\"sql\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.dao.jdbc.impl.JdbcDataSetHelper;\n" +
  "                    import io.nop.dao.dialect.DialectManager;\n" +
  "\n" +
  "                    const dataSource = JdbcDataSetHelper.getDataSource(querySpace);\n" +
  "                    const connection = dataSource.connection;\n" +
  "                    const dialect = DialectManager.instance().getDialectForConnection(connection);\n" +
  "                    let sql = slot_source().extend().timeout(queryTimeout)\n" +
  "                          .fetchSize(fetchSize || streaming ? dialect.streamingFetchSize : null).end();\n" +
  "                    sql = xptRt.applyRowCondition(sql, 'ds1');\n" +
  "\n" +
  "                    xptRt.addWorkbookCleanup(()=> connection.close());\n" +
  "                    const ds = JdbcDataSetHelper.newDataSet(connection, sql);\n" +
  "                    xptRt.addWorkbookCleanup(()=> ds.close());\n" +
  "                    return ds;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "\n" +
  "        </JdbcDataSet>\n" +
  "\n" +
  "        <UseJdbcDataSet>\n" +
  "            <attr name=\"dsName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"queryTimeout\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"fetchSize\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"querySpace\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"rowType\" stdDomain=\"generic-type\" optional=\"true\"/>\n" +
  "            <attr name=\"xptRt\" type=\"io.nop.report.core.engine.IXptRuntime\" implicit=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"source\" outputMode=\"sql\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let sql = slot_source().extend().timeout(queryTimeout)\n" +
  "                          .fetchSize(fetchSize).querySpace(querySpace).end();\n" +
  "                    sql = xptRt.applyRowCondition(sql, dsName || 'ds1');\n" +
  "\n" +
  "                    const jdbcTemplate = inject('nopJdbcTemplate');\n" +
  "                    const data = jdbcTemplate.findAll(sql,jdbcTemplate.getRowMapper(rowType,true));\n" +
  "                    return xptRt.makeDs(dsName || 'ds1',data);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </UseJdbcDataSet>\n" +
  "\n" +
  "        <UseOrmDataSet>\n" +
  "            <attr name=\"dsName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"queryTimeout\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"fetchSize\" type=\"Integer\" optional=\"true\"/>\n" +
  "            <attr name=\"disableLogicalDelete\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"rowType\" stdDomain=\"generic-type\" optional=\"true\"/>\n" +
  "            <attr name=\"xptRt\" type=\"io.nop.report.core.engine.IXptRuntime\" implicit=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"source\" outputMode=\"sql\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    let sql = slot_source().extend().timeout(queryTimeout)\n" +
  "                          .fetchSize(fetchSize).disableLogicalDelete(disableLogicalDelete).end();\n" +
  "                    sql = xptRt.applyRowCondition(sql, dsName || 'ds1');\n" +
  "\n" +
  "                    const ormTemplate = inject('nopOrmTemplate');\n" +
  "                    const data = ormTemplate.findAll(sql,ormTemplate.getRowMapper(rowType,false));\n" +
  "                    return xptRt.makeDs(dsName || 'ds1',data);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </UseOrmDataSet>\n" +
  "\n" +
  "        <UseQueryDataSet>\n" +
  "            <attr name=\"dsName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"rowType\" stdDomain=\"generic-type\" implicit=\"true\"/>\n" +
  "            <attr name=\"xptRt\" type=\"io.nop.report.core.engine.IXptRuntime\" implicit=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"source\" outputMode=\"node\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.model.query.QueryBeanHelper;\n" +
  "\n" +
  "                    const queryNode = slot_source();\n" +
  "                    const query = QueryBeanHelper.buildQueryBeanFromTreeBean(queryNode);\n" +
  "                    const ormTemplate = inject('nopOrmTemplate');\n" +
  "                    const mapper = ormTemplate.getRowMapper(rowType,false);\n" +
  "                    const data = ormTemplate.findListByQuery(query,mapper);\n" +
  "                    return xptRt.makeDs(dsName || 'ds1',data);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </UseQueryDataSet>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_67
let xlib_text_67 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <GenReport>\n" +
  "            <attr name=\"template\" type=\"String\" stdDomain=\"v-path\" mandatory=\"true\"/>\n" +
  "            <attr name=\"outputFile\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"args\" type=\"Map\" optional=\"true\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.commons.util.StringHelper;\n" +
  "                    import java.io.File;\n" +
  "\n" +
  "                    const reportEngine = inject('nopReportEngine');\n" +
  "                    const fileType = StringHelper.fileExt(outputFile);\n" +
  "                    const renderer = reportEngine.getRenderer(template, fileType || 'xlsx');\n" +
  "                    renderer.generateToFile(new File(outputFile), newChildScope(args));\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </GenReport>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_68
let xlib_text_68 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <Validate>\n" +
  "            <attr name=\"xptRt\" implicit=\"true\" />\n" +
  "            <slot name=\"default\" slotType=\"node\" />\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.report.demo.TableValidateHelper;\n" +
  "\n" +
  "                    TableValidateHelper.validateSheet(xptRt.sheet, slot_default.text());\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </Validate>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_69
let xlib_text_69 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <GenXptTable macro=\"true\">\n" +
  "           <attr name=\"dump\" stdDomain=\"boolean\" />\n" +
  "           <slot name=\"default\" slotType=\"node\"/>\n" +
  "\n" +
  "           <source>\n" +
  "             <c:script><![CDATA[\n" +
  "                import io.nop.report.docx.parse.XptWordTableParser;\n" +
  "\n" +
  "                const output = XptWordTableParser.fromCompileScope(\u{24}scope).compileTable(slot_default.child(0), get('ofcPkg'),dump);\n" +
  "                let ast = xpl `<c:ast>\u{24}{output.generateToWriter(\u{24}out.writer,\u{24}scope)}</c:ast>`;\n" +
  "                return ast.replaceIdentifier('output', output);\n" +
  "             ]]></c:script>\n" +
  "           </source>\n" +
  "        </GenXptTable>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_70
let xlib_text_70 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpl=\"xpl\"\n" +
  ">\n" +
  "\n" +
  "    <tags>\n" +
  "\n" +
  "        <Execute>\n" +
  "            <attr name=\"ruleModelPath\" stdDomain=\"v-path\" optional=\"true\" />\n" +
  "            <attr name=\"ruleName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"ruleVersion\" type=\"Long\" optional=\"true\"/>\n" +
  "            <attr name=\"inputs\" type=\"Map\" optional=\"true\" />\n" +
  "\n" +
  "            <attr name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const ruleManager = inject('nopRuleManager');\n" +
  "                const rule = ruleModelPath? ruleManager.loadRuleFromPath(ruleModelPath) :\n" +
  "                            ruleManager.getRule(ruleName,ruleVersion);\n" +
  "\n" +
  "                const ruleRt = ruleManager.newRuleRuntime(svcCtx, \u{24}scope);\n" +
  "                if(inputs != null){\n" +
  "                    ruleRt.setInputs(inputs);\n" +
  "                }\n" +
  "                return rule.executeForOutputs(ruleRt);\n" +
  "            ]]></source>\n" +
  "        </Execute>\n" +
  "\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_71
let xlib_text_71 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <DefaultActionAuthPostExtends outputMode=\"node\">\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    let renderMode = \u{24}config.var('nop.web.render-mode', 'amis');\n" +
  "                    if (renderMode == 'flux') {\n" +
  "                        function convertResource(node) {\n" +
  "                            if (node.getAttr('component') == 'AMIS') {\n" +
  "                                node.setAttr('component', 'FLUX');\n" +
  "                            }\n" +
  "                            let children = node.getChildren();\n" +
  "                            if (children) {\n" +
  "                                for (let child of children) {\n" +
  "                                    convertResource(child);\n" +
  "                                }\n" +
  "                            }\n" +
  "                        }\n" +
  "                        convertResource(_dsl_root);\n" +
  "                    }\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DefaultActionAuthPostExtends>\n" +
  "        <GenDataAuthFromModules outputMode=\"node\">\n" +
  "            <attr name=\"excludeModuleNames\" optional=\"true\" stdDomain=\"csv-set\" displayName=\"排除的模块列表\">\n" +
  "            </attr>\n" +
  "\n" +
  "            <description>\n" +
  "                收集所有模块中的数据权限配置文件，自动引入。可以通过配置排除一些模块，忽略这些模块中的数据权限配置文件\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.module.ModuleManager;\n" +
  "                    import io.nop.core.resource.VirtualFileSystem;\n" +
  "\n" +
  "                    const moduleAuthFiles = [];\n" +
  "                    ModuleManager.instance().enabledModules.forEach(module=>{\n" +
  "                        const moduleId = module.moduleId\n" +
  "                        const moduleName = module.moduleName\n" +
  "                        if(!excludeModuleNames?.contains(moduleName)){\n" +
  "                            const path = '/' + moduleId + '/auth/' + moduleName + '.data-auth.xml';\n" +
  "                            const resource = VirtualFileSystem.instance().getResource(path);\n" +
  "                            if(resource.exists())\n" +
  "                              moduleAuthFiles.push(path)\n" +
  "                        }\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "                <data-auth xdsl:extends=\"\u{24}{_.join(moduleAuthFiles,',')}\"/>\n" +
  "            </source>\n" +
  "        </GenDataAuthFromModules>\n" +
  "\n" +
  "        <GenActionAuthFromModules outputMode=\"node\">\n" +
  "            <attr name=\"excludeModuleNames\" optional=\"true\" stdDomain=\"csv-set\" displayName=\"排除的模块列表\">\n" +
  "            </attr>\n" +
  "\n" +
  "            <description>\n" +
  "                收集所有模块中的操作权限配置文件，自动引入。可以通过配置排除一些模块，忽略这些模块中的权限配置文件\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.module.ModuleManager;\n" +
  "                    import io.nop.core.resource.VirtualFileSystem;\n" +
  "\n" +
  "                    const moduleAuthFiles = [];\n" +
  "                    ModuleManager.instance().enabledModules.forEach(module=>{\n" +
  "                        const moduleId = module.moduleId\n" +
  "                        const moduleName = module.moduleName\n" +
  "                        if(!excludeModuleNames?.contains(moduleName)){\n" +
  "                            const path = '/' + moduleId + '/auth/' + moduleName + '.action-auth.xml';\n" +
  "                            const resource = VirtualFileSystem.instance().getResource(path);\n" +
  "                            if(resource.exists())\n" +
  "                              moduleAuthFiles.push(path)\n" +
  "                        }\n" +
  "                    });\n" +
  "                ]]></c:script>\n" +
  "\n" +
  "                <auth xdsl:extends=\"\u{24}{_.join(moduleAuthFiles,',')}\"/>\n" +
  "            </source>\n" +
  "        </GenActionAuthFromModules>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_72
let xlib_text_72 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"  xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <TransformBizObjTag>\n" +
  "            <attr name=\"node\" implicit=\"true\" type=\"io.nop.core.lang.xml.XNode\" />\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const bizObjName = node.attrText('bizObjName');\n" +
  "                    if(bizObjName != null){\n" +
  "                       \u{24}.checkArgument(bizObjName.\u{24}isValidSimpleVarName(),\"bizObjName\");\n" +
  "                       node.setAttr(node.attrLoc('bizObjName'),'thisObj', \"\u{24}{inject('nopBizObjectManager').getBizObject('\" +bizObjName+\"')}\");\n" +
  "                    }\n" +
  "                    const selection = node.attrText('selection');\n" +
  "                    if(selection and !selection.contains('\u{24}{')){\n" +
  "                        node.setAttr(node.attrLoc('selection'),'selection', \"\u{24}{selection('\"+selection+\"')}\");\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </TransformBizObjTag>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_73
let xlib_text_73 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:bo-gen=\"bo-gen\"\n" +
  "     xmlns:xpl=\"xpl\" xmlns:thisLib=\"thisLib\">\n" +
  "    <tags>\n" +
  "        <GetBizObject>\n" +
  "            <attr name=\"bizObjName\" mandatory=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const bizObjManager = inject('nopBizObjectManager');\n" +
  "                    return bizObjManager.getBizObject(bizObjName)\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </GetBizObject>\n" +
  "\n" +
  "        <Get>\n" +
  "            <attr name=\"id\"/>\n" +
  "            <attr name=\"ignoreUnknown\" optional=\"true\"/>\n" +
  "            <attr name=\"selection\" optional=\"true\" type=\"io.nop.api.core.beans.FieldSelectionBean\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\"/>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "\n" +
  "            <description>\n" +
  "                根据id获取实体，会自动验证数据权限\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const ret = thisObj.invoke('get',{id,ignoreUnknown},null,svcCtx);\n" +
  "                    if(ret and selection)\n" +
  "                    inject('nopOrmTemplate').batchLoadSelectionForEntity(ret, selection);\n" +
  "                    return ret;\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </Get>\n" +
  "\n" +
  "        <BatchGet>\n" +
  "            <attr name=\"ids\"/>\n" +
  "            <attr name=\"ignoreUnknown\" optional=\"true\"/>\n" +
  "            <attr name=\"selection\" optional=\"true\" type=\"io.nop.api.core.beans.FieldSelectionBean\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                根据id获取实体，会自动验证数据权限\n" +
  "            </description>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const ret = thisObj.invoke('batchGet',{ids},null,svcCtx);\n" +
  "                    if(ret and selection)\n" +
  "                    inject('nopOrmTemplate').batchLoadSelection(ret, selection);\n" +
  "                    return ret;\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </BatchGet>\n" +
  "\n" +
  "\n" +
  "        <DoFindPage>\n" +
  "            <attr name=\"query\" optional=\"true\" type=\"io.nop.api.core.beans.query.QueryBean\"/>\n" +
  "            <attr name=\"authObjName\" optional=\"true\" type=\"String\"/>\n" +
  "            <attr name=\"selection\" optional=\"true\" type=\"io.nop.api.core.beans.FieldSelectionBean\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "\n" +
  "            <slot name=\"filter\" outputMode=\"node\">\n" +
  "                <arg name=\"query\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "\n" +
  "                <description>\n" +
  "                    过滤条件，一般符合filter-bean格式要求，元模型为filter.xdef\n" +
  "                </description>\n" +
  "            </slot>\n" +
  "\n" +
  "            <slot name=\"orderBy\" outputMode=\"node\"/>\n" +
  "\n" +
  "            <slot name=\"prepareQuery\" outputMode=\"none\">\n" +
  "                <arg name=\"query\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByQuery query=\"\u{24}{query}\" authObjName=\"\u{24}{authObjName}\" action=\"doFindPage0\"\n" +
  "                                        filter=\"\u{24}{slot_filter}\"\n" +
  "                                        orderBy=\"\u{24}{slot_orderBy}\" prepareQuery=\"\u{24}{slot_prepareQuery}\" xpl:return=\"ret\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(ret.items and selection)\n" +
  "                        inject('nopOrmTemplate').batchLoadSelection(ret.items, selection);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DoFindPage>\n" +
  "\n" +
  "        <DoFindFirst x:prototype=\"DoFindPage\">\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByQuery query=\"\u{24}{query}\" authObjName=\"\u{24}{authObjName}\" action=\"doFindFirst0\"\n" +
  "                                        filter=\"\u{24}{slot_filter}\"\n" +
  "                                        orderBy=\"\u{24}{slot_orderBy}\" prepareQuery=\"\u{24}{slot_prepareQuery}\" xpl:return=\"ret\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(ret and selection)\n" +
  "                        inject('nopOrmTemplate').batchLoadSelectionForEntity(ret, selection);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DoFindFirst>\n" +
  "\n" +
  "        <DoFindList x:prototype=\"DoFindPage\">\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByQuery query=\"\u{24}{query}\" authObjName=\"\u{24}{authObjName}\" action=\"doFindList0\"\n" +
  "                                        filter=\"\u{24}{slot_filter}\"\n" +
  "                                        orderBy=\"\u{24}{slot_orderBy}\" prepareQuery=\"\u{24}{slot_prepareQuery}\" xpl:return=\"ret\"/>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(ret and selection)\n" +
  "                        inject('nopOrmTemplate').batchLoadSelection(ret, selection);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DoFindList>\n" +
  "\n" +
  "\n" +
  "        <_DoFindByQuery>\n" +
  "            <attr name=\"query\"/>\n" +
  "            <attr name=\"authObjName\"/>\n" +
  "            <attr name=\"filter\"/>\n" +
  "            <attr name=\"orderBy\"/>\n" +
  "            <attr name=\"prepareQuery\"/>\n" +
  "            <attr name=\"action\"/>\n" +
  "            <attr name=\"selection\" implicit=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.api.core.beans.query.QueryBean;\n" +
  "                    query = query || new QueryBean();\n" +
  "\n" +
  "                    const ret = thisObj.invoke(action,{query,authObjName,prepareQuery:(qry,ctx)=>{\n" +
  "                        if(filter){\n" +
  "                            query.addFilter(filter(query,svcCtx));\n" +
  "                        }\n" +
  "\n" +
  "                        if(orderBy){\n" +
  "                            query.addOrderByNode(orderBy(svcCtx));\n" +
  "                        }\n" +
  "\n" +
  "                        if(prepareQuery != null){\n" +
  "                            prepareQuery(query,svcCtx);\n" +
  "                        }\n" +
  "                    }},selection,svcCtx);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </_DoFindByQuery>\n" +
  "\n" +
  "        <DoSave>\n" +
  "            <attr name=\"data\" type=\"Map\"/>\n" +
  "            <attr name=\"inputSelection\" optional=\"true\" type=\"io.nop.api.core.beans.FieldSelectionBean\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "            <slot name=\"prepareSave\" outputMode=\"none\">\n" +
  "                <arg name=\"entityData\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    thisObj.invoke('doSave',{data,inputSelection,prepareSave:slot_prepareSave}, null,svcCtx);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DoSave>\n" +
  "\n" +
  "        <DoUpdate>\n" +
  "            <attr name=\"data\" type=\"Map\"/>\n" +
  "            <attr name=\"inputSelection\" optional=\"true\" type=\"io.nop.api.core.beans.FieldSelectionBean\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "            <slot name=\"prepareSave\" outputMode=\"none\">\n" +
  "                <arg name=\"entityData\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    thisObj.invoke('doUpdate',{data,inputSelection,prepareUpdate:slot_prepareSave}, null,svcCtx);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DoUpdate>\n" +
  "\n" +
  "        <DoDelete>\n" +
  "            <attr name=\"id\" type=\"String\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "            <slot name=\"prepareDelete\" outputMode=\"none\">\n" +
  "                <arg name=\"entity\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    thisObj.invoke('doDelete',{data,inputSelection,prepareDelete:slot_prepareDelete}, null,svcCtx);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </DoDelete>\n" +
  "\n" +
  "        <DoFindTreeEntityPage x:prototype=\"DoFindPage\">\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByQuery query=\"\u{24}{query}\" authObjName=\"\u{24}{authObjName}\" action=\"doFindTreeEntityPage\"\n" +
  "                                        filter=\"\u{24}{slot_filter}\"\n" +
  "                                        orderBy=\"\u{24}{slot_orderBy}\" prepareQuery=\"\u{24}{slot_prepareQuery}\" xpl:return=\"ret\"/>\n" +
  "                <c:script>ret</c:script>\n" +
  "            </source>\n" +
  "        </DoFindTreeEntityPage>\n" +
  "\n" +
  "        <DoFindTreeEntityList x:prototype=\"DoFindPage\">\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByQuery query=\"\u{24}{query}\" authObjName=\"\u{24}{authObjName}\" action=\"doFindTreeEntityList\"\n" +
  "                                        filter=\"\u{24}{slot_filter}\"\n" +
  "                                        orderBy=\"\u{24}{slot_orderBy}\" prepareQuery=\"\u{24}{slot_prepareQuery}\" xpl:return=\"ret\"/>\n" +
  "                <c:script>ret</c:script>\n" +
  "            </source>\n" +
  "        </DoFindTreeEntityList>\n" +
  "\n" +
  "\n" +
  "        <_DoByQuery x:abstract=\"true\">\n" +
  "            <attr name=\"query\" type=\"io.nop.api.core.beans.query.QueryBean\"/>\n" +
  "            <attr name=\"data\" mandatory=\"true\" x:abstract=\"true\"/>\n" +
  "            <attr name=\"authObjName\" optional=\"true\" type=\"String\"/>\n" +
  "            <attr name=\"bizObjName\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "            <slot name=\"filter\" outputMode=\"node\">\n" +
  "                <arg name=\"query\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "\n" +
  "                <description>\n" +
  "                    过滤条件，一般符合filter-bean格式要求，元模型为filter.xdef\n" +
  "                </description>\n" +
  "            </slot>\n" +
  "\n" +
  "            <slot name=\"orderBy\" outputMode=\"node\"/>\n" +
  "\n" +
  "            <slot name=\"prepareQuery\" outputMode=\"none\">\n" +
  "                <arg name=\"query\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <transform>\n" +
  "                <bo-gen:TransformBizObjTag xpl:lib=\"bo-gen.xlib\"/>\n" +
  "            </transform>\n" +
  "        </_DoByQuery>\n" +
  "\n" +
  "        <DoUpdateByQuery x:prototype=\"_DoByQuery\">\n" +
  "            <attr name=\"data\" mandatory=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"prepareUpdate\" outputMode=\"none\">\n" +
  "                <arg name=\"entityData\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.api.core.beans.query.QueryBean;\n" +
  "                    query = query || new QueryBean();\n" +
  "\n" +
  "                    const ret = thisObj.invoke('doUpdateByQuery',{query,authObjName,data, prepareQuery:(qry,ctx)=>{\n" +
  "                        if(filter){\n" +
  "                            query.addFilter(filter(query,svcCtx));\n" +
  "                        }\n" +
  "\n" +
  "                        if(orderBy){\n" +
  "                            query.addOrderByNode(orderBy(svcCtx));\n" +
  "                        }\n" +
  "\n" +
  "                        if(prepareQuery != null){\n" +
  "                            prepareQuery(query,svcCtx);\n" +
  "                        }\n" +
  "                    }, prepareUpdate:(entityData,ctx)=>{\n" +
  "                       if(prepareUpdate)\n" +
  "                          prepareUpdate(entityData,svcCtx);\n" +
  "                    }},null, svcCtx);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DoUpdateByQuery>\n" +
  "\n" +
  "        <DoDeleteByQuery x:prototype=\"_DoByQuery\">\n" +
  "            <attr name=\"refNamesToCheck\" stdDomain=\"csv-set\" optional=\"true\"/>\n" +
  "\n" +
  "            <slot name=\"prepareDelete\" outputMode=\"none\">\n" +
  "                <arg name=\"entity\"/>\n" +
  "                <arg name=\"svcCtx\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.api.core.beans.query.QueryBean;\n" +
  "                    query = query || new QueryBean();\n" +
  "\n" +
  "                    const ret = thisObj.invoke('doDeleteByQuery',{query,authObjName,refNamesToCheck, prepareQuery:(qry,ctx)=>{\n" +
  "                        if(filter){\n" +
  "                            query.addFilter(filter(query,svcCtx));\n" +
  "                        }\n" +
  "\n" +
  "                        if(orderBy){\n" +
  "                            query.addOrderByNode(orderBy(svcCtx));\n" +
  "                        }\n" +
  "\n" +
  "                        if(prepareQuery != null){\n" +
  "                            prepareQuery(query,svcCtx);\n" +
  "                        }\n" +
  "                    }, prepareDelete: (entity,ctx)=>{\n" +
  "                       if(prepareDelete)\n" +
  "                          prepareDelete(entity,svcCtx);\n" +
  "                    }}, null, svcCtx);\n" +
  "                    return ret;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </DoDeleteByQuery>\n" +
  "\n" +
  "        <DoFindListByMdxQuery>\n" +
  "            <slot name=\"query\" outputMode=\"node\" slotType=\"renderer\"/>\n" +
  "            <attr name=\"rowType\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByMdxQuery queryBuilder=\"\u{24}{slot_query}\" method=\"findListByQuery\"/>\n" +
  "            </source>\n" +
  "        </DoFindListByMdxQuery>\n" +
  "\n" +
  "        <DoFindFirstByMdxQuery>\n" +
  "            <slot name=\"query\" outputMode=\"node\" slotType=\"renderer\"/>\n" +
  "            <attr name=\"rowType\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <thisLib:_DoFindByMdxQuery queryBuilder=\"\u{24}{slot_query}\" method=\"findFirstByQuery\"/>\n" +
  "            </source>\n" +
  "        </DoFindFirstByMdxQuery>\n" +
  "\n" +
  "        <_DoFindByMdxQuery>\n" +
  "            <attr name=\"method\" type=\"String\"/>\n" +
  "            <attr name=\"queryBuilder\"/>\n" +
  "            <attr name=\"rowType\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.core.model.query.QueryBeanHelper;\n" +
  "\n" +
  "                    const queryNode = queryBuilder();\n" +
  "                    const query = QueryBeanHelper.buildQueryBeanFromTreeBean(queryNode);\n" +
  "                    const ormTemplate = inject('nopOrmTemplate');\n" +
  "                    const mapper = ormTemplate.getRowMapper(rowType,false);\n" +
  "                    if(method == 'findListByQuery')\n" +
  "                        return ormTemplate.findListByQuery(query,mapper);\n" +
  "                    return ormTemplate.findFirstByQuery(query, mapper);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </_DoFindByMdxQuery>\n" +
  "\n" +
  "        <RequireEntity>\n" +
  "            <attr name=\"id\" implicit=\"true\"/>\n" +
  "            <attr name=\"action\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    return thisObj.invoke(\"requireEntity\",{id,action: action || 'get'},null,svcCtx);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </RequireEntity>\n" +
  "\n" +
  "        <TriggerStateChange>\n" +
  "            <attr name=\"entity\" optional=\"true\"/>\n" +
  "            <attr name=\"id\" type=\"String\" optional=\"true\" />\n" +
  "            <attr name=\"event\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"thisObj\" implicit=\"true\" type=\"io.nop.biz.api.IBizObject\"/>\n" +
  "            <attr name=\"svcCtx\" implicit=\"true\" type=\"io.nop.core.context.IServiceContext\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(!entity)\n" +
  "                      entity = thisObj.invoke(\"requireEntity\",{id,action:event},null,svcCtx);\n" +
  "                    thisObj.stateMachine!.triggerStateChange(entity,event,svcCtx);\n" +
  "                    return entity;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </TriggerStateChange>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_74
let xlib_text_74 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  ">\n" +
  "    <tags>\n" +
  "        <WriteText>\n" +
  "            <attr name=\"fileName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"text\" type=\"String\"/>\n" +
  "            <attr name=\"outputDir\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"encoding\" type=\"String\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                const file = ResourceHelper.resolveResourceInDir(outputDir, fileName);\n" +
  "                ResourceHelper.writeText(file, text, encoding);\n" +
  "            </source>\n" +
  "        </WriteText>\n" +
  "\n" +
  "        <ReadText>\n" +
  "            <attr name=\"fileName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"encoding\" type=\"String\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                const file = ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "                return ResourceHelper.readText(file, encoding);\n" +
  "            </source>\n" +
  "        </ReadText>\n" +
  "\n" +
  "        <ResolveResource>\n" +
  "            <attr name=\"fileName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"inputDir\" type=\"String\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.core.resource.ResourceHelper;\n" +
  "                return ResourceHelper.resolveResourceInDir(inputDir, fileName);\n" +
  "            </source>\n" +
  "        </ResolveResource>\n" +
  "\n" +
  "        <FindFilePaths>\n" +
  "            <attr name=\"pattern\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"baseDir\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"returnRelativePath\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"recursive\" type=\"Boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.commons.util.FileHelper;\n" +
  "\n" +
  "                const file = FileHelper.resolveFile(baseDir);\n" +
  "                return FileHelper.findFilePaths(file, pattern, recursive, returnRelativePath);\n" +
  "            </source>\n" +
  "        </FindFilePaths>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_75
let xlib_text_75 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:c=\"c\" xmlns:thisLib=\"thisLib\">\n" +
  "    <tags>\n" +
  "        <DefaultPostExtends>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <thisLib:TransformCustomType/>\n" +
  "            </source>\n" +
  "        </DefaultPostExtends>\n" +
  "\n" +
  "        <TransformCustomType>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.task.utils.TaskGenHelper;\n" +
  "                    import io.nop.task.builder.TransformCustomStepHelper;\n" +
  "\n" +
  "                    const steps = _dsl_root.childByTag('steps');\n" +
  "                    steps?.transformChild(node=> node.attrText('customType') and (node.tagName == 'step' || node.tagName == 'custom'), node=>{\n" +
  "                       return TransformCustomStepHelper.transformCustomStep(_dsl_root, node);\n" +
  "                    }, true);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </TransformCustomType>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_76
let xlib_text_76 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\" xmlns:xpl=\"xpl\"\n" +
  ">\n" +
  "\n" +
  "    <tags>\n" +
  "\n" +
  "        <GenActionFromTaskFlow>\n" +
  "            <attr name=\"name\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"taskName\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"taskVersion\" type=\"Long\" optional=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    import io.nop.task.utils.TaskFlowModelHelper;\n" +
  "\n" +
  "                    const taskFlowModel = TaskFlowModelHelper.loadTaskFlowModel(taskName,taskVersion);\n" +
  "                </c:script>\n" +
  "\n" +
  "                <query xpl:is=\"\u{24}{stepModel.graphqlOperationType}\" name=\"\u{24}{name}\" displayName=\"\u{24}{stepModel.displayName}\">\n" +
  "                    <arg name=\"request\" kind=\"RequestBean\">\n" +
  "                        \u{24}{taskFlowModel.inputsSchemaNode}\n" +
  "                    </arg>\n" +
  "                    <arg name=\"selection\" type=\"io.nop.api.core.beans.FieldSelectionBean\"\n" +
  "                         kind=\"FieldSelection\"/>\n" +
  "                    <arg name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" kind=\"ServiceContext\"/>\n" +
  "\n" +
  "                    <return>\n" +
  "                        \u{24}{taskFlowModel.outputsSchemaNode}\n" +
  "                    </return>\n" +
  "\n" +
  "                    <source><![CDATA[\n" +
  "                        const taskFlowManager = inject('nopTaskFlowManager');\n" +
  "                        const task = taskFlowManager.getTask(taskName,taskVersion);\n" +
  "                        const taskRt = taskFlowManager.newTaskRuntime(task, false, svcCtx,\u{24}scope);\n" +
  "                        return task.execute(taskRt, selection?.sourceFields).asyncOutputs();\n" +
  "                    ]]></source>\n" +
  "                </query>\n" +
  "            </source>\n" +
  "        </GenActionFromTaskFlow>\n" +
  "\n" +
  "        <Execute>\n" +
  "            <attr name=\"taskModelPath\" stdDomain=\"v-path\" optional=\"true\"/>\n" +
  "            <attr name=\"taskName\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"taskVersion\" type=\"Long\" optional=\"true\"/>\n" +
  "            <attr name=\"inputs\" type=\"Map\" optional=\"true\"/>\n" +
  "            <attr name=\"outputNames\" optional=\"true\"/>\n" +
  "            <attr name=\"asyncExec\" type=\"Boolean\" optional=\"true\"/>\n" +
  "\n" +
  "            <attr name=\"svcCtx\" type=\"io.nop.core.context.IServiceContext\" implicit=\"true\" optional=\"true\"/>\n" +
  "\n" +
  "            <source><![CDATA[\n" +
  "                const taskFlowManager = inject('nopTaskFlowManager');\n" +
  "                const task = taskModelPath? taskFlowManager.loadTaskFromPath(taskModelPath) :\n" +
  "                            taskFlowManager.getTask(taskName,taskVersion);\n" +
  "\n" +
  "                const taskRt = taskFlowManager.newTaskRuntime(task, false, svcCtx, \u{24}scope);\n" +
  "                if(inputs != null){\n" +
  "                    taskRt.setInputs(inputs);\n" +
  "                }\n" +
  "                if(asyncExec){\n" +
  "                    return task.execute(taskRt, outputNames).asyncOutputs();\n" +
  "                }else{\n" +
  "                    return task.execute(taskRt, outputNames).syncGetOutputs();\n" +
  "                }\n" +
  "            ]]></source>\n" +
  "        </Execute>\n" +
  "\n" +
  "        <output>\n" +
  "            <attr name=\"name\" mandatory=\"true\"/>\n" +
  "            <attr name=\"value\"/>\n" +
  "            <attr name=\"taskRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                taskRt.assign(name,value);\n" +
  "            </source>\n" +
  "        </output>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_77
let xlib_text_77 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <Run>\n" +
  "            <attr name=\"a\"/>\n" +
  "            <attr name=\"b\" />\n" +
  "\n" +
  "            <!-- slot_exec编译为具有两个参数的函数，参数名为x和y -->\n" +
  "            <slot name=\"exec\">\n" +
  "                <arg name=\"x\" implicit=\"true\"/>\n" +
  "                <arg name=\"y\" implicit=\"true\"/>\n" +
  "            </slot>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return slot_exec(a,b);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </Run>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_78
let xlib_text_78 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <Run>\n" +
  "            <attr name=\"command\" mandatory=\"true\" type=\"String\"/>\n" +
  "            <attr name=\"workDir\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"inheritEnv\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"timeout\" type=\"Long\" optional=\"true\"/>\n" +
  "            <attr name=\"binaryOutput\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"encoding\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"redirectErrorStream\" type=\"Boolean\" optional=\"true\"/>\n" +
  "            <attr name=\"envs\" type=\"Map\" optional=\"true\"/>\n" +
  "            <attr name=\"inputBytes\" optional=\"true\"/>\n" +
  "\n" +
  "            <return type=\"io.nop.shell.ShellResult\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                import io.nop.shell.ShellCommand;\n" +
  "\n" +
  "                const cmd = ShellCommand.create(command);\n" +
  "                cmd.inheritEnv = inheritEnv;\n" +
  "                cmd.timeout = timeout;\n" +
  "                cmd.encoding = encoding;\n" +
  "                cmd.redirectErrorStream = redirectErrorStream;\n" +
  "                cmd.envs = envs;\n" +
  "                cmd.inputBytes = inputBytes;\n" +
  "                cmd.workDir = workDir;\n" +
  "\n" +
  "                const shellRunner = inject(\"nopShellRunner\");\n" +
  "                return shellRunner.run(cmd);\n" +
  "            </source>\n" +
  "        </Run>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_79
let xlib_text_79 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <decide>\n" +
  "            <attr name=\"prompt\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"confidenceThreshold\" type=\"Double\" optional=\"true\"/>\n" +
  "            <attr name=\"onLowConfidence\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"onError\" type=\"String\" optional=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.ai.WfAiHelper;\n" +
  "                    return WfAiHelper.decide(prompt, confidenceThreshold, onLowConfidence, onError, wfRt);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </decide>\n" +
  "\n" +
  "        <route>\n" +
  "            <attr name=\"prompt\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.ai.WfAiHelper;\n" +
  "                    return WfAiHelper.route(prompt, wfRt);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </route>\n" +
  "\n" +
  "        <extract>\n" +
  "            <attr name=\"prompt\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.ai.WfAiHelper;\n" +
  "                    return WfAiHelper.extract(prompt, wfRt);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </extract>\n" +
  "\n" +
  "        <judge>\n" +
  "            <attr name=\"prompt\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    import io.nop.wf.ai.WfAiHelper;\n" +
  "                    return WfAiHelper.judge(prompt, wfRt);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </judge>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_80
let xlib_text_80 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <GenWorkflow>\n" +
  "            <attr name=\"flow\" />\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-tran/impl_GenWorkflow.xpl\" />\n" +
  "            </source>\n" +
  "        </GenWorkflow>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_81
let xlib_text_81 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <ExitCosignStep>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                离开会签步骤时如果是退回操作，则会自动关闭同名的步骤以及join步骤\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const actionModel = wfRt.actionModel;\n" +
  "                    if(actionModel.forReject){\n" +
  "                        const currentStep = wfRt.currentStep;\n" +
  "                        const otherSteps = currentStep.getStepsInSameExecGroup(false, false);\n" +
  "                        otherSteps.forEach(otherStep=> otherStep.killStep(null, wfRt.svcCtx));\n" +
  "                        wfRt.wf.getLatestStepByName(currentStep.name + '_join_')?.killStep(null, wfRt.svcCtx);\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </ExitCosignStep>\n" +
  "\n" +
  "        <SelectFirstActorAssignment>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <description>\n" +
  "                选择第一个备选actor\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const first = wfRt.currentActorAssignments[0];\n" +
  "                    if(first){\n" +
  "                        wfRt.currentActorAssignments = [first];\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </SelectFirstActorAssignment>\n" +
  "\n" +
  "        <FilterWhenStarter>\n" +
  "            <attr name=\"processType\" type=\"Integer\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                1. 由发起人自己审批 2. 自动跳过 3. 转交给直接上级审批 4. 转交给部门负责人审批\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    if(processType == 2){\n" +
  "                        // 自动跳过不需要在这里处理\n" +
  "                    }else if(processType == 3){\n" +
  "                        // 转交给直接上级\n" +
  "                        const assign = wfRt.getActorAssignmentForUser(wfRt.starter.userId)\n" +
  "                        if(assign){\n" +
  "                          const manager = wfRt.wf.getManager(wfRt.starter,0);\n" +
  "                          if(manager)\n" +
  "                            wfRt.replaceActorAssignment(assign, manager);\n" +
  "                        }\n" +
  "                    }else if(processType == 4){\n" +
  "                       const assign = wfRt.getActorAssignmentForUser(wfRt.starterId);\n" +
  "                       if(assign){\n" +
  "                          // 转交给部门负责人\n" +
  "                          const manager = wfRt.wf.getDeptManager(wfRt.starter,0);\n" +
  "                          if(manager){\n" +
  "                             wfRt.replaceActorAssignment(assign, manager);\n" +
  "                          }\n" +
  "                       }\n" +
  "                    }\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </FilterWhenStarter>\n" +
  "\n" +
  "        <AutoAgreeWhenStarter>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <description>\n" +
  "                当是流程发起者时自动设置步骤状态为agree\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    if(wfRt.currentStep.actor.isUser(wfRt.starterId)){\n" +
  "                    wfRt.currentStep.record.setAppState('agree');\n" +
  "                    }\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </AutoAgreeWhenStarter>\n" +
  "\n" +
  "        <WhenStartStep>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.currentStep.startStep\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenStartStep>\n" +
  "\n" +
  "        <WhenAllowDisagree>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    // 传阅步骤不允许同意\n" +
  "                    return specialType != 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowDisagree>\n" +
  "\n" +
  "        <WhenAllowAgree>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    // 传阅步骤不允许同意\n" +
  "                    return specialType != 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowAgree>\n" +
  "\n" +
  "        <WhenAllowReject>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    // 传阅步骤不允许退回\n" +
  "                    return specialType != 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowReject>\n" +
  "\n" +
  "        <WhenAllowConfirm>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    return specialType == 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowConfirm>\n" +
  "\n" +
  "        <WhenAllowDelegate>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    return specialType == 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowDelegate>\n" +
  "\n" +
  "        <WhenAllowComplete>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    return specialType != 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowComplete>\n" +
  "\n" +
  "        <WhenAllowDelegateReturn>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const specialType = wfRt.currentStep.specialType;\n" +
  "                    return specialType == 'cc'\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </WhenAllowDelegateReturn>\n" +
  "\n" +
  "    </tags>\n" +
  "\n" +
  "</lib>"

///|
///文本常量 xlib_text_82
let xlib_text_82 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <CurrentCaller displayName=\"当前执行用户\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.caller\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </CurrentCaller>\n" +
  "\n" +
  "        <PrevStepActor displayName=\"前一步骤的actor\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.prevStep.actor\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </PrevStepActor>\n" +
  "\n" +
  "        <ManagerActorOrSysUser displayName=\"流程的管理员或者系统用户\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.managerActor || wfRt.sysUser\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </ManagerActorOrSysUser>\n" +
  "\n" +
  "        <SysUser displayName=\"系统用户\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.sysUser\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </SysUser>\n" +
  "\n" +
  "        <ManagerActor displayName=\"流程管理员\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.managerActor\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </ManagerActor>\n" +
  "\n" +
  "        <Starter displayName=\"流程发起者\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.wf.starter\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </Starter>\n" +
  "\n" +
  "        <StepActorManager displayName=\"上级\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const actor = wfRt.currentStep.actor\n" +
  "                    return wfRt.wf.getManager(actor, actorModel['wf:upLevel'] || 0)\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </StepActorManager>\n" +
  "\n" +
  "        <StepActorDeptManager displayName=\"部门负责人\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const actor = wfRt.currentStep.actor\n" +
  "                    return wfRt.wf.getDeptManager(actor, actorModel['wf:upLevel'] || 0)\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </StepActorDeptManager>\n" +
  "\n" +
  "        <StarterManager displayName=\"发起人的上级\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const actor = wfRt.wf.starter\n" +
  "                    return wfRt.wf.getManager(actor, actorModel['wf:upLevel'] || 0)\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </StarterManager>\n" +
  "\n" +
  "        <StarterDeptManager displayName=\"发起人的部门负责人\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    const actor = wfRt.wf.starter\n" +
  "                    return wfRt.wf.getDeptManager(actor, actorModel['wf:upLevel'] || 0)\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </StarterDeptManager>\n" +
  "\n" +
  "        <AllUser displayName=\"所有可选用户\">\n" +
  "            <attr name=\"actorModel\" implicit=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return wfRt.wf.resolveActor('all','all',null);\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </AllUser>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_83
let xlib_text_83 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "\n" +
  "    <tags>\n" +
  "        <notifyResult>\n" +
  "            <attr name=\"bizObj\" type=\"String\" mandatory=\"true\"/>\n" +
  "            <attr name=\"approved\" type=\"Boolean\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "\n" +
  "            <description>\n" +
  "                [DEPRECATED] 死标签——全仓无消费方（真实引擎回调为各 xwf 的内联 *end listener，\n" +
  "                经 ATTR_WF_ENGINE_CALLBACK 标记窗口〔set→invoke→finally remove〕落点，\n" +
  "                plan 2379 P1-3.1-001）。保留仅为兼容 TestUseApprovalComponents 的结构断言；\n" +
  "                新流程不得使用本标签，应在 listener 脚本中以内联 try/finally 标记窗口\n" +
  "                包裹 entityBizObj.invoke（写法见 workflow-configuration.md 审批落点契约）。\n" +
  "            </description>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const bizObjManager = inject('nopBizObjectManager');\n" +
  "                    const entityBizObj = bizObjManager.getBizObject(bizObj);\n" +
  "                    const entityId = wfRt.wf.bizEntityId;\n" +
  "                    const actionName = approved ? 'approve' : 'reject';\n" +
  "                    entityBizObj.invoke(actionName, {id: entityId}, null, wfRt.svcCtx);\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </notifyResult>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_84
let xlib_text_84 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <CosignSupport>\n" +
  "            <attr name=\"_dsl_root\" implicit=\"true\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                   const steps = _dsl_root.childByTag('steps');\n" +
  "                   const cosignSteps = steps.children.filter(step=>{\n" +
  "                        return step.attrText('specialType') == 'co-sign'\n" +
  "                    });\n" +
  "\n" +
  "                   const actions = _dsl_root.childByTag('actions');\n" +
  "\n" +
  "                   cosignSteps.forEach(step=>{\n" +
  "                       step.setTagName('step');\n" +
  "                       step.makeChild(\"on-exit\").prependBodyXml(\"<oa:ExitCosignStep xpl:lib='/nop/wf/xlib/oa.xlib'/>\");\n" +
  "\n" +
  "                       step.childByTag('ref-actions')?.children.forEach(ref=>{\n" +
  "                           // 跳过不导致步骤迁移的操作\n" +
  "                           if(ref.attrBoolean('local'))\n" +
  "                               return;\n" +
  "\n" +
  "                           const actionName = ref.attrText('name');\n" +
  "                           const action = actions.childByAttr('name',actionName);\n" +
  "                           if(action == null)\n" +
  "                               return;\n" +
  "\n" +
  "                           const joinStepName = step.attrText('name') + '_join_';\n" +
  "                           const transition = action.childByTag('transition').detach()\n" +
  "\n" +
  "                           if(transition == null)\n" +
  "                               return;\n" +
  "\n" +
  "                           action.makeChild(\"transition\").appendBodyXml(\"<to-step stepName='\"+joinStepName+\"'></to-step>\");\n" +
  "\n" +
  "                           steps.addChild(\"join\")\n" +
  "                                .withAttr(\"internal\",true)\n" +
  "                                .withAttr(\"joinType\",'and').withAttr(\"waitStepNames\", step.attrText('name'))\n" +
  "                                .withAttr(\"name\",joinStepName).appendChild(transition);\n" +
  "                       });\n" +
  "                   });\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </CosignSupport>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_85
let xlib_text_85 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <passCount>\n" +
  "            <attr name=\"count\" type=\"Integer\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const steps = wfRt.currentStep.getStepsInSameExecGroup(true, true);\n" +
  "                    let passed = 0;\n" +
  "                    steps.forEach(step => {\n" +
  "                        if(step.isExcludeInExecGroup())\n" +
  "                            return;\n" +
  "                        if(step == wfRt.currentStep || step.isCompleted())\n" +
  "                            passed++;\n" +
  "                    });\n" +
  "                    return passed >= count;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </passCount>\n" +
  "\n" +
  "        <passPercent>\n" +
  "            <attr name=\"percent\" type=\"Double\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const steps = wfRt.currentStep.getStepsInSameExecGroup(true, true);\n" +
  "                    let total = 0;\n" +
  "                    let passed = 0;\n" +
  "                    steps.forEach(step => {\n" +
  "                        if(step.isExcludeInExecGroup())\n" +
  "                            return;\n" +
  "                        total++;\n" +
  "                        if(step == wfRt.currentStep || step.isCompleted())\n" +
  "                            passed++;\n" +
  "                    });\n" +
  "                    return total > 0 && passed * 1.0 / total >= percent;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </passPercent>\n" +
  "\n" +
  "        <rejectCount>\n" +
  "            <attr name=\"count\" type=\"Integer\" mandatory=\"true\"/>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script><![CDATA[\n" +
  "                    const steps = wfRt.currentStep.getStepsInSameExecGroup(true, true);\n" +
  "                    let rejected = 0;\n" +
  "                    steps.forEach(step => {\n" +
  "                        if(step.isExcludeInExecGroup())\n" +
  "                            return;\n" +
  "                        if(step == wfRt.currentStep || step.isRejected())\n" +
  "                            rejected++;\n" +
  "                    });\n" +
  "                    return rejected >= count;\n" +
  "                ]]></c:script>\n" +
  "            </source>\n" +
  "        </rejectCount>\n" +
  "\n" +
  "        <expr>\n" +
  "            <attr name=\"wfRt\" implicit=\"true\"/>\n" +
  "            <source>\n" +
  "                <c:script>\n" +
  "                    return value\n" +
  "                </c:script>\n" +
  "            </source>\n" +
  "        </expr>\n" +
  "    </tags>\n" +
  "</lib>\n" +
  ""

///|
///文本常量 xlib_text_86
let xlib_text_86 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <tags>\n" +
  "        <TransformToWorkflow>\n" +
  "            <attr name=\"flowObj\" type=\"Map\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <workflow>\n" +
  "                    <c:script>\n" +
  "                        \n" +
  "                    </c:script>\n" +
  "                    <steps>\n" +
  "\n" +
  "                    </steps>\n" +
  "                </workflow>\n" +
  "            </source>\n" +
  "        </TransformToWorkflow>\n" +
  "    </tags>\n" +
  "</lib>"

///|
///文本常量 xlib_text_87
let xlib_text_87 : String = "<lib x:schema=\"/nop/schema/xlib.xdef\"\n" +
  "     xmlns:x=\"/nop/schema/xdsl.xdef\" xmlns:c=\"c\">\n" +
  "    <tags>\n" +
  "        <GenComponents outputMode=\"text\">\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\"/>\n" +
  "\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-gen/impl_GenComponents.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenComponents>\n" +
  "\n" +
  "        <GenFlowEditorSchema outputMode=\"text\">\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\"/>\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-gen/impl_GenFlowEditorSchema.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenFlowEditorSchema>\n" +
  "\n" +
  "        <GenFlowEditorPage outputMode=\"xjson\">\n" +
  "            <attr name=\"modelPath\" stdDomain=\"v-path\"/>\n" +
  "            <source>\n" +
  "                <c:include src=\"dingflow-gen/impl_GenFlowEditorPage.xpl\"/>\n" +
  "            </source>\n" +
  "        </GenFlowEditorPage>\n" +
  "    </tags>\n" +
  "</lib>"

///|
/// `xlib` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xlib_corpus_items() -> Array[XlibCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/ai/xlib/ai-coder.xlib",
      rel_path: "nop/ai/xlib/ai-coder.xlib",
      sha256: "5296564825a3a26fad1e9c9dfb123aebf94419c02dabb855c006d7abf9373ff2",
      text: xlib_text_0,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/ai/xlib/ai.xlib",
      rel_path: "nop/ai/xlib/ai.xlib",
      sha256: "d5cd44408d2c59ca85bdbe73998bf1255ec6c46a0ca26ed9d2ad07310c844bc8",
      text: xlib_text_1,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/main/resources/_vfs/nop/batch/xlib/batch-gen.xlib",
      rel_path: "nop/batch/xlib/batch-gen.xlib",
      sha256: "8a036d3b5ade95053e25e2379e4ec666420782e3c1abb196e27fb9ef5ddb9df8",
      text: xlib_text_2,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/main/resources/_vfs/nop/batch/xlib/batch-record.xlib",
      rel_path: "nop/batch/xlib/batch-record.xlib",
      sha256: "9089ddc37f5c9089b4be206047602ac9952402775d69ee0a378b066b8a20cde5",
      text: xlib_text_3,
    },
    {
      path: "nop-batch/nop-batch-dsl/src/main/resources/_vfs/nop/batch/xlib/batch.xlib",
      rel_path: "nop/batch/xlib/batch.xlib",
      sha256: "b5c91328e1225c61e65f7d9c425b2de4e4f44f694667f5e418ce5e5e7e51884c",
      text: xlib_text_4,
    },
    {
      path: "nop-cluster/nop-rpc-cluster/src/main/resources/_vfs/nop/rpc/xlib/rpc.xlib",
      rel_path: "nop/rpc/xlib/rpc.xlib",
      sha256: "724c62259ff6695a59a05c12e25d2bf82248c3fbc00fd0b00e75840f97e469b9",
      text: xlib_text_5,
    },
    {
      path: "nop-compat/nop-compat-suite/src/main/resources/nop/compat/suite/cases/dsl/xdsl/wf-dingflow-xlib-load/input/_vfs/nop/wf/xlib/dingflow-gen.xlib",
      rel_path: "nop/wf/xlib/dingflow-gen.xlib",
      sha256: "b545faff3195057c6a3d698704cff91aed4e6852a95a82ef119c9e8682ab7fa5",
      text: xlib_text_6,
    },
    {
      path: "nop-core-framework/nop-plugin/nop-plugin-manager/src/main/resources/_vfs/nop/plugin/xlib/plugin.xlib",
      rel_path: "nop/plugin/xlib/plugin.xlib",
      sha256: "bccbc28769b4f3a718111c2fa39e65d2db0396e6e0e13022c560cbba00d8398f",
      text: xlib_text_7,
    },
    {
      path: "nop-demo/nop-delta-demo/src/main/resources/_vfs/_delta/default/nop/core/xlib/meta-gen.xlib",
      rel_path: "_delta/default/nop/core/xlib/meta-gen.xlib",
      sha256: "91e3c34c1b4c3cedd585d5eceb51a5a0c700e1806163dd969406e5e7f877c53f",
      text: xlib_text_8,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/reference/a.xlib",
      rel_path: "test/reference/a.xlib",
      sha256: "5ff6da5a0d7676469da9b5ec793fde609e731861ca0bdd1e7b46109bea6224b0",
      text: xlib_text_9,
    },
    {
      path: "nop-dev-tools/nop-maven-shaded-plugin/src/test/resources/_vfs/nop/auth/xlib/test.xlib",
      rel_path: "nop/auth/xlib/test.xlib",
      sha256: "a5d9c0d2fbcc3d5a72dcb6b28ff2e82d413d8665cc0a703b8c3da07ed23406cc",
      text: xlib_text_10,
    },
    {
      path: "nop-dyn/nop-dyn-service/src/test/resources/_vfs/_delta/default/nop/core/xlib/meta-reload.xlib",
      rel_path: "_delta/default/nop/core/xlib/meta-reload.xlib",
      sha256: "92b0eb1365bc1073a5acc5f438b6b6046c8cc1eb5e9dec9a85da79a470f05488",
      text: xlib_text_11,
    },
    {
      path: "nop-format/nop-excel/src/main/resources/_vfs/nop/excel/xlib/imp-gen.xlib",
      rel_path: "nop/excel/xlib/imp-gen.xlib",
      sha256: "f0a8ce4208804d8dffcd118fd9d7d395faa6fffc840b595bda880608f756f058",
      text: xlib_text_12,
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-docx/src/main/resources/_vfs/nop/ooxml/xlib/docx-gen.xlib",
      rel_path: "nop/ooxml/xlib/docx-gen.xlib",
      sha256: "12d2172f91c5ea189f614cf4b10c2ce61301310649e42df95f2aa96167b8b0ea",
      text: xlib_text_13,
    },
    {
      path: "nop-format/nop-ooxml/nop-ooxml-docx/src/test/resources/_vfs/nop/test/orm-docx.xlib",
      rel_path: "nop/test/orm-docx.xlib",
      sha256: "3265790fcd6c584084753095093cecd266e930fbed70316a2a1adb731ddee692",
      text: xlib_text_14,
    },
    {
      path: "nop-frontend-support/nop-web-page/src/main/resources/_vfs/nop/web/xlib/ofd-gen.xlib",
      rel_path: "nop/web/xlib/ofd-gen.xlib",
      sha256: "1fbb1bfb4778bf54d2d64228eca07f75182010ed6fa02b2b371e96188cb75d88",
      text: xlib_text_15,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/api-web.xlib",
      rel_path: "nop/web/xlib/api-web.xlib",
      sha256: "7e732a792ebb030cf7801f5d16b4c26a6c91df2c73558ef1bacc5ac7f4e541cd",
      text: xlib_text_16,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/control.xlib",
      rel_path: "nop/web/xlib/control.xlib",
      sha256: "7aaaa8af947d640ab6ae6a8f1b982c2697ade18b1b2491d5fc57796d68ccb179",
      text: xlib_text_17,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-control.xlib",
      rel_path: "nop/web/xlib/flux-control.xlib",
      sha256: "95e0765640a5c2e6bd562b1d2cca084187fd6113bed6efe0ff4ffba49cdeb535",
      text: xlib_text_18,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/flux-web.xlib",
      rel_path: "nop/web/xlib/flux-web.xlib",
      sha256: "811756ddc072472514a6621e48b2a962e2da6c09c6b62f814daf040b8e47c0ee",
      text: xlib_text_19,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/std.xlib",
      rel_path: "nop/web/xlib/std.xlib",
      sha256: "dd4468007f49bdb7c421ffc59513909ed87607c1359f93f464287ac2b67c8e6c",
      text: xlib_text_20,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/view-gen.xlib",
      rel_path: "nop/web/xlib/view-gen.xlib",
      sha256: "ad2d838d0466d68410f8e64c53fb1a065c37b17c9e5bbc152231c7cccc8d09ea",
      text: xlib_text_21,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/web/xlib/web.xlib",
      rel_path: "nop/web/xlib/web.xlib",
      sha256: "4f35dda0b85314674bdb742f23c087c68e348e21add36da883df544131e5073f",
      text: xlib_text_22,
    },
    {
      path: "nop-frontend-support/nop-web/src/test/resources/_vfs/nop/test/xlib/my.xlib",
      rel_path: "nop/test/xlib/my.xlib",
      sha256: "2e7ca80ce22122b6288a194440df9ff5ccdaf06f0134d9d72bd1ae42a563e9d5",
      text: xlib_text_23,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/codegen/xlib/gen.xlib",
      rel_path: "nop/codegen/xlib/gen.xlib",
      sha256: "890929a69b088e3b614092b55767cca825ee96c6791893288166fb71cdc8c0ab",
      text: xlib_text_24,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/codegen/xlib/meta-gen.xlib",
      rel_path: "nop/codegen/xlib/meta-gen.xlib",
      sha256: "b5fc6669a873af9ecf7521047963a9094a386ea14d825176772d7f55deedd5a5",
      text: xlib_text_25,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/codegen/xlib/run.xlib",
      rel_path: "nop/codegen/xlib/run.xlib",
      sha256: "4ac1c5671b54e4cf7725370432599a5ddc60a7ffea925ddb2adaa53be6f2f12e",
      text: xlib_text_26,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/codegen/xlib/web-gen.xlib",
      rel_path: "nop/codegen/xlib/web-gen.xlib",
      sha256: "6f685e77d700333751b2e3cca4a46cae2502edb2e61f7efe231be47283fb854e",
      text: xlib_text_27,
    },
    {
      path: "nop-kernel/nop-codegen/src/main/resources/_vfs/nop/templates/xdsl/@lib/gen-xdsl.xlib",
      rel_path: "nop/templates/xdsl/@lib/gen-xdsl.xlib",
      sha256: "f6fdf04074db3401176d5feef84085075be448e5bf2fe0f5b6919adf1b07a728",
      text: xlib_text_28,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/nop/core/xlib/file.xlib",
      rel_path: "nop/core/xlib/file.xlib",
      sha256: "665b2ffdff37bea7a29738d7eb22bf7aa28a5c57c611b9bbb9d1b54fc45910b1",
      text: xlib_text_29,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/xlib/mapper-gen.xlib",
      rel_path: "xlib/mapper-gen.xlib",
      sha256: "ec0a365ac9b10de4916b9e7bb16929eaa7152b03205e73e0d7c9b49391879fde",
      text: xlib_text_30,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/xlib/orm-gen.xlib",
      rel_path: "xlib/orm-gen.xlib",
      sha256: "6ab06d2ebe572f24a188954ea6cb3f45fdef805d7dbd76f4290a2c9ddc902ee4",
      text: xlib_text_31,
    },
    {
      path: "nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/record/xlib/record-mapping-gen.xlib",
      rel_path: "nop/record/xlib/record-mapping-gen.xlib",
      sha256: "f6f0f57e9313d89d95eef02aac2c22456d3bdb19800eca376d9b75bcf4c546d2",
      text: xlib_text_32,
    },
    {
      path: "nop-kernel/nop-xlang-java-e2e/src/main/resources/_vfs/test/xlang/e2e/e2e.xlib",
      rel_path: "test/xlang/e2e/e2e.xlib",
      sha256: "aa71c1bb2c488045c7d1ab3c3a4b8a44d67601e9485ec5123058b6078318d29f",
      text: xlib_text_33,
    },
    {
      path: "nop-kernel/nop-xlang-java/src/test/resources/_vfs/test/xlang-java-gen/tags.xlib",
      rel_path: "test/xlang-java-gen/tags.xlib",
      sha256: "a964f41247d83775f0c95d039630ce7c34ae0e971fa7d7ddd25a4050668c1023",
      text: xlib_text_34,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/bean-gen.xlib",
      rel_path: "nop/core/xlib/bean-gen.xlib",
      sha256: "f64a125f27c69c9178811066d4c36ca75500ddf02e29e52f5aeea25526cd54d9",
      text: xlib_text_35,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz!check.xlib",
      rel_path: "nop/core/xlib/biz!check.xlib",
      sha256: "03d907ae0866a23d99dabe5bad7994ae38d91b7b192c077ece56eb64ad051a18",
      text: xlib_text_36,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz!filter.xlib",
      rel_path: "nop/core/xlib/biz!filter.xlib",
      sha256: "8873dba1d2263db251b6fdef390ec3a2faa378d5d79ff73e3681506c224d0309",
      text: xlib_text_37,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz!value.xlib",
      rel_path: "nop/core/xlib/biz!value.xlib",
      sha256: "8873dba1d2263db251b6fdef390ec3a2faa378d5d79ff73e3681506c224d0309",
      text: xlib_text_38,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz!when.xlib",
      rel_path: "nop/core/xlib/biz!when.xlib",
      sha256: "38776f872e23887eec68c2960656c8e4f466d67e4ec80f04c4bd57b0d854d798",
      text: xlib_text_39,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz-gen.xlib",
      rel_path: "nop/core/xlib/biz-gen.xlib",
      sha256: "6950a413f6a6e8e4ad18e6a85d7cadafb981dd00703c661710d7ae3c1d9388ab",
      text: xlib_text_40,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/biz.xlib",
      rel_path: "nop/core/xlib/biz.xlib",
      sha256: "54b4b8980a79fac4464dad588c07910022c36abadaf4811d79373b3ef1ec9a5b",
      text: xlib_text_41,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/dsl-gen.xlib",
      rel_path: "nop/core/xlib/dsl-gen.xlib",
      sha256: "d35441cf220befceb88f0510ae014aad6ccf6751af0ae9fd4014856d39b6ee25",
      text: xlib_text_42,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/filter.xlib",
      rel_path: "nop/core/xlib/filter.xlib",
      sha256: "8b9d6844ab8a17d5376e4d45b711eb418136d3323455f08cc254905a0f26c873",
      text: xlib_text_43,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/meta-gen.xlib",
      rel_path: "nop/core/xlib/meta-gen.xlib",
      sha256: "5e593faf3a4f352011ce79f5c1e0d22abcea5eb4b20e8a85916235b7a1ca6d7f",
      text: xlib_text_44,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/xlib/meta-prop.xlib",
      rel_path: "nop/core/xlib/meta-prop.xlib",
      sha256: "3ac584875b1bce0fd399f8128fc8834ed03753309c7ff83e916ff43a2b38bd58",
      text: xlib_text_45,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/cond.xlib",
      rel_path: "test/cond.xlib",
      sha256: "8e85c27b2a2cbdfec5bdaba7c43060070b332597db92408e5d5b14a8b587a12c",
      text: xlib_text_46,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/my-ext.xlib",
      rel_path: "test/my-ext.xlib",
      sha256: "3c7bb8a41b42b8e4ec2f1c553baeaa920ca4b257a6fe790c23da5d61b2e124a3",
      text: xlib_text_47,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/test/my.xlib",
      rel_path: "test/my.xlib",
      sha256: "85d5aaf67fa996710088495d54a39056cf6e25a8342179410c6893f49400264f",
      text: xlib_text_48,
    },
    {
      path: "nop-persistence/nop-db-migration/src/main/resources/_vfs/nop/db-migration/xlib/lock.xlib",
      rel_path: "nop/db-migration/xlib/lock.xlib",
      sha256: "63a69f25693931255a919c3191b85aedfebdc1e6f5774a945f6b9445598a5b2b",
      text: xlib_text_49,
    },
    {
      path: "nop-persistence/nop-db-migration/src/test/resources/_vfs/nop/db-migration/xlib/lock_es.xlib",
      rel_path: "nop/db-migration/xlib/lock_es.xlib",
      sha256: "5fed9d6323c237dd4c637db0dadc09ef4beedd14b249ccd5e02b0b16c65af2ec",
      text: xlib_text_50,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/dao.xlib",
      rel_path: "nop/orm/xlib/dao.xlib",
      sha256: "f17fcb530f80cbd0ecb55c696dc29df02ead256adaa84406b101d999e552fc6a",
      text: xlib_text_51,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl.xlib",
      sha256: "e5ff923052a71f04455cc63dea0c39a7b0c241a44cdb55e3c3d94c8decf9ac97",
      text: xlib_text_52,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_duckdb.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_duckdb.xlib",
      sha256: "2096f224a55aebb724e76afdbf7e7353852ba6a423d729ed8ecd3392fec7dedd",
      text: xlib_text_53,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_h2.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_h2.xlib",
      sha256: "5b0b319f267d6eb76096196e2127057e8b9016bdd1aea164370fa84775d88ecc",
      text: xlib_text_54,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_h2gis.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_h2gis.xlib",
      sha256: "5bb62a8f191c4140be2ccaaf3bf1d3af5f7ebfe1e826ef128752018c111c64e2",
      text: xlib_text_55,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_mariadb.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_mariadb.xlib",
      sha256: "b923585076b3399bbf7f9d3f8e6cc25b1b48d3e40cec82889ddca06270018560",
      text: xlib_text_56,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_mssql.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_mssql.xlib",
      sha256: "6ac84a6a32a9e445779dab2e696e3b9f074877b2d38fc4fe9c922efe7c6a2917",
      text: xlib_text_57,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_mysql.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_mysql.xlib",
      sha256: "bf2b86d50264d9ee50199f0be1efe34d735123967bb5a53205f4367b1b87cf51",
      text: xlib_text_58,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_mysql5.7.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_mysql5.7.xlib",
      sha256: "471afc84c4d206c585a1afa6ffe3ce6b352c3c666896824e6f6e08f71a3b71a8",
      text: xlib_text_59,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_oracle.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_oracle.xlib",
      sha256: "bf38ef43054daebf0bd682d2a7822867416dc3975b91460e7372379940ab020e",
      text: xlib_text_60,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/ddl/ddl_postgresql.xlib",
      rel_path: "nop/orm/xlib/ddl/ddl_postgresql.xlib",
      sha256: "3d449877cf94be42a40cd9275b11d50878d7d085a6f207171e209155bcefb9a2",
      text: xlib_text_61,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/orm-docx.xlib",
      rel_path: "nop/orm/xlib/orm-docx.xlib",
      sha256: "3945d45394bc53796d2fa96078cb3591fe68d8116cd071e87927daa2674b38bb",
      text: xlib_text_62,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/orm-gen.xlib",
      rel_path: "nop/orm/xlib/orm-gen.xlib",
      sha256: "2ada90ffcb0b2b71913a1a84d8225a592f186e6433c5d101ecbcafa0e50bea39",
      text: xlib_text_63,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/pdman.xlib",
      rel_path: "nop/orm/xlib/pdman.xlib",
      sha256: "6fa7d9f297b251e037a2b4d0be4a60bf15f11369a75dd30e74f815017f7f1e11",
      text: xlib_text_64,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/orm/xlib/sql.xlib",
      rel_path: "nop/orm/xlib/sql.xlib",
      sha256: "a41789bbfdfd831f59f9ea24fa689bc84c97fcd42a6d6d22c9491c035ca83bb9",
      text: xlib_text_65,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/nop/report/xlib/xpt-rt.xlib",
      rel_path: "nop/report/xlib/xpt-rt.xlib",
      sha256: "550a5c3dbffc68e9c9c68f512f4a96e73888fc954a11ba2238d8360fb4eec28f",
      text: xlib_text_66,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/nop/report/xlib/xpt.xlib",
      rel_path: "nop/report/xlib/xpt.xlib",
      sha256: "890b79b7ec9e0f29aca7b47680e631698ba8bbcf3e959ca17b3431a613aca14e",
      text: xlib_text_67,
    },
    {
      path: "nop-report/nop-report-demo/src/test/resources/_vfs/report/report.xlib",
      rel_path: "report/report.xlib",
      sha256: "ec326dbaaf2f6b2daa0db9992fcd9be05b8750542070c1f1df97a6b1f1a4b776",
      text: xlib_text_68,
    },
    {
      path: "nop-report/nop-report-docx/src/main/resources/_vfs/nop/report/xlib/docx-gen.xlib",
      rel_path: "nop/report/xlib/docx-gen.xlib",
      sha256: "6afb542ed88e764cf93afb70036040b3112f43f36dd60e3dc0fa1b36af5b7676",
      text: xlib_text_69,
    },
    {
      path: "nop-rule/nop-rule-core/src/main/resources/_vfs/nop/rule/xlib/rule.xlib",
      rel_path: "nop/rule/xlib/rule.xlib",
      sha256: "64b629c06218ba33b63e9dfe7dbfd1d5828e217ddc0e2a17b8127ab42ec56cb8",
      text: xlib_text_70,
    },
    {
      path: "nop-service-framework/nop-biz-auth-core/src/main/resources/_vfs/nop/auth/xlib/auth-gen.xlib",
      rel_path: "nop/auth/xlib/auth-gen.xlib",
      sha256: "35184616c6b5641634b73e3beaee74e36d815bdcf7bfdb66fa7aeae5cb04952a",
      text: xlib_text_71,
    },
    {
      path: "nop-service-framework/nop-biz/src/main/resources/_vfs/nop/biz/xlib/bo-gen.xlib",
      rel_path: "nop/biz/xlib/bo-gen.xlib",
      sha256: "f3855410f8fef48e23360735254abf200588752095b4dd322d74223d35336fe1",
      text: xlib_text_72,
    },
    {
      path: "nop-service-framework/nop-biz/src/main/resources/_vfs/nop/biz/xlib/bo.xlib",
      rel_path: "nop/biz/xlib/bo.xlib",
      sha256: "d7edb9d16a3503f75e634b8a401ca5c3f10ea378c54ac8af5d84e070a763c9eb",
      text: xlib_text_73,
    },
    {
      path: "nop-task/nop-task-core/src/main/resources/_vfs/nop/task/xlib/file-utils.xlib",
      rel_path: "nop/task/xlib/file-utils.xlib",
      sha256: "8d7c7f5fbe6c7d915714e6a97b3c697f983619330fe2f624b3f3f1caa886900e",
      text: xlib_text_74,
    },
    {
      path: "nop-task/nop-task-core/src/main/resources/_vfs/nop/task/xlib/task-gen.xlib",
      rel_path: "nop/task/xlib/task-gen.xlib",
      sha256: "0e50da2d6a7f5b51d647ccd9b616560c118e6e3456cdc900822f11882e91669b",
      text: xlib_text_75,
    },
    {
      path: "nop-task/nop-task-core/src/main/resources/_vfs/nop/task/xlib/task.xlib",
      rel_path: "nop/task/xlib/task.xlib",
      sha256: "4fcf43565d022756a75ff3f10d1614672931ac18f052ce4d582fbba0897790cf",
      text: xlib_text_76,
    },
    {
      path: "nop-task/nop-task-core/src/test/resources/_vfs/nop/test/test.xlib",
      rel_path: "nop/test/test.xlib",
      sha256: "73ab1ac7c685c2ccb8990d786c97a13d132ee62ce6c70a9653df90dff904b03a",
      text: xlib_text_77,
    },
    {
      path: "nop-utils/nop-shell/src/main/resources/_vfs/nop/shell/xlib/shell.xlib",
      rel_path: "nop/shell/xlib/shell.xlib",
      sha256: "033382a4cf8dc6d8fc5e5164b6d1f9ab376ab3575c2096dd6125865a0b65af03",
      text: xlib_text_78,
    },
    {
      path: "nop-wf/nop-wf-ai/src/main/resources/_vfs/nop/wf/ai/xlib/wf-ai.xlib",
      rel_path: "nop/wf/ai/xlib/wf-ai.xlib",
      sha256: "65d7b8332deff5bbd952dc30d1c107e769cc18262cc65349c3ef4f333761ab6a",
      text: xlib_text_79,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/dingflow-tran.xlib",
      rel_path: "nop/wf/xlib/dingflow-tran.xlib",
      sha256: "05f20f4998658c4f1f46ef4de2bf58fc8a879e8d33d87644c21e4f40ea5e3a32",
      text: xlib_text_80,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/oa.xlib",
      rel_path: "nop/wf/xlib/oa.xlib",
      sha256: "6c34235d60a9aa7620359fab0d12e6c489912db41c59b2f5da4f96bf3477e1f5",
      text: xlib_text_81,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/wf-actor.xlib",
      rel_path: "nop/wf/xlib/wf-actor.xlib",
      sha256: "af57722513eea774591fcdeb76781d56cff3e30c6f0eee7dcf28cc6fe57ff99c",
      text: xlib_text_82,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/wf-approval.xlib",
      rel_path: "nop/wf/xlib/wf-approval.xlib",
      sha256: "14bc8d09834d9889804ebb898b2fbec135b1c1eaf6b9a1ccd4539b519c02f04d",
      text: xlib_text_83,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/wf-gen.xlib",
      rel_path: "nop/wf/xlib/wf-gen.xlib",
      sha256: "97e5171325806359b6d2830c909b12eaf8ee820cda52a23e5a3202e74d202085",
      text: xlib_text_84,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/wf/xlib/wf-vote.xlib",
      rel_path: "nop/wf/xlib/wf-vote.xlib",
      sha256: "5a3aae1a14ffd23dce0958ea5a9b7208ddfb8833d8900c110b9593d3f52faf20",
      text: xlib_text_85,
    },
    {
      path: "nop-wf/nop-wf-service/src/main/resources/_vfs/nop/wf/xlib/beeflow.xlib",
      rel_path: "nop/wf/xlib/beeflow.xlib",
      sha256: "8b4c1d371cf849f3d8eb0fdabbe179ee14ff79cd1fa20659aeb36c8ed7d53f8d",
      text: xlib_text_86,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/wf/xlib/dingflow-gen.xlib",
      rel_path: "nop/wf/xlib/dingflow-gen.xlib",
      sha256: "b545faff3195057c6a3d698704cff91aed4e6852a95a82ef119c9e8682ab7fa5",
      text: xlib_text_87,
    },
  ]
}

///|
/// inventory `xlib` family 全量 item 数（total = src + build）。
pub const EXPECTED_XLIB_COUNT : Int32 = 173

///|
/// src 侧 item 数（可检出、逐文件加载/校验断言面）。
pub const EXPECTED_XLIB_SRC_COUNT : Int32 = 88

///|
/// 构建副本数（registered carrier parity-wi4：只登记计数，不做加载断言）。
pub const EXPECTED_XLIB_BUILD_COUNT : Int32 = 85

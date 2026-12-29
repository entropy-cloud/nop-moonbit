/// inventory `api` family 全量语料（4 items = 2 唯一 relPath × src/target/classes 双路径）。
/// nopDir=../nop-entropy-wt/nop-entropy-master（READ-ONLY，pin 5b0e96ca2489a6df411fd9bd87d782e1d67149e2，
/// HEAD 7ade1ff65c 祖先亲验）；逐 item 从 nopDir live 文件原样嵌入（零抽样 §4.5），
/// sha256 与 nop-compat/suite/inventories/nop-builtin-models.json 逐位合验（见 compat_wbtest）。
/// MoonBit 测试面无文件系统：live-load 在执行期由执行者读取并 verbatim 嵌入（本工具链
/// 无块字符串语法，逐行转义拼接承载），哈希守卫承载保真。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct CorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|

///|
let rule_text : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--__XGEN_FORCE_OVERRIDE__-->\n" +
  "<api apiPackageName=\"io.nop.rule.api\" ext:appName=\"nop-rule\" ext:serviceModuleName=\"nop-rule-core\"\n" +
  "     ext:servicePackageName=\"io.nop.rule.core.service\" ext:apiModuleName=\"nop-rule-api\"\n" +
  "     ext:mavenGroupId=\"io.github.entropy-cloud\" ext:mavenArtifactId=\"nop-rule\" ext:mavenVersion=\"2.0.0-SNAPSHOT\"\n" +
  "     ext:platformVersion=\"2.0.0-SNAPSHOT\" x:schema=\"/nop/schema/api.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:i18n-en=\"i18n-en\" xmlns:ref-i18n-en=\"ref-i18n-en\" xmlns:ext=\"ext\" xmlns:xpl=\"xpl\" xmlns:ui=\"ui\">\n" +
  "\n" +
  "    <messages>\n" +
  "        <message displayName=\"规则执行请求\" name=\"RuleRequestBean\" i18n-en:displayName=\"Rule Request\">\n" +
  "            <field displayName=\"规则名称\" mandatory=\"true\" name=\"ruleName\" propId=\"1\" i18n-en:displayName=\"Rule Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"规则版本\" name=\"ruleVersion\" propId=\"2\" i18n-en:displayName=\"Rule Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"输入参数\" name=\"inputs\" propId=\"3\" i18n-en:displayName=\"Inputs\">\n" +
  "                <schema precision=\"160000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"规则执行结果\" name=\"RuleResultBean\" i18n-en:displayName=\"Rule Response\">\n" +
  "            <field displayName=\"规则名称\" mandatory=\"true\" name=\"ruleName\" propId=\"1\" i18n-en:displayName=\"Rule Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"规则版本\" mandatory=\"true\" name=\"ruleVersion\" propId=\"2\" i18n-en:displayName=\"Rule Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"是否匹配\" mandatory=\"true\" name=\"ruleMatch\" propId=\"3\" i18n-en:displayName=\"Rule Match\">\n" +
  "                <description>是否匹配了所有业务条件</description>\n" +
  "                <schema type=\"boolean\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"输出结果\" name=\"outputs\" propId=\"4\" i18n-en:displayName=\"Outputs\">\n" +
  "                <schema precision=\"160000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"日志消息\" name=\"logMessages\" propId=\"5\" i18n-en:displayName=\"Log Messages\">\n" +
  "                <schema precision=\"160000\" type=\"List&lt;io.nop.rule.api.beans.RuleLogMessageBean&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"日志消息\" name=\"RuleLogMessageBean\" i18n-en:displayName=\"Rule Log Message\">\n" +
  "            <field displayName=\"日志时间\" mandatory=\"true\" name=\"logTime\" propId=\"1\" i18n-en:displayName=\"Log Time\">\n" +
  "                <schema type=\"Timestamp\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"消息\" name=\"message\" propId=\"2\" i18n-en:displayName=\"Message\">\n" +
  "                <schema precision=\"2000\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"规则节点Id\" name=\"ruleNodeId\" propId=\"3\" i18n-en:displayName=\"Rule Node Id\">\n" +
  "                <schema precision=\"200\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"规则节点标题\" name=\"ruleNodeLabel\" propId=\"4\" i18n-en:displayName=\"Rule Node Label\">\n" +
  "                <schema precision=\"200\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"上下文\" name=\"context\" propId=\"5\" i18n-en:displayName=\"Context\">\n" +
  "                <schema precision=\"160000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"规则唯一标识\" name=\"RuleKeyBean\" i18n-en:displayName=\"Rule Key\">\n" +
  "            <field displayName=\"规则名称\" mandatory=\"true\" name=\"ruleName\" propId=\"1\" i18n-en:displayName=\"Rule Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"规则版本\" name=\"ruleVersion\" propId=\"2\" i18n-en:displayName=\"Rule Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"规则元数据\" name=\"RuleMetaBean\" i18n-en:displayName=\"Rule Meta\">\n" +
  "            <field displayName=\"规则名称\" mandatory=\"true\" name=\"ruleName\" propId=\"1\" i18n-en:displayName=\"Rule Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"规则版本\" name=\"ruleVersion\" propId=\"2\" i18n-en:displayName=\"Rule Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"显示名称\" name=\"displayName\" propId=\"3\" i18n-en:displayName=\"Display Name\">\n" +
  "                <schema precision=\"200\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"描述\" name=\"description\" propId=\"4\" i18n-en:displayName=\"Description\">\n" +
  "                <schema precision=\"2000\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"输入数据类型\" name=\"inputs\" propId=\"5\" i18n-en:displayName=\"Inputs\">\n" +
  "                <schema precision=\"4000\" type=\"List&lt;io.nop.api.core.beans.VarMetaBean&gt;\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"输出数据类型\" name=\"outputs\" propId=\"6\" i18n-en:displayName=\"Outputs\">\n" +
  "                <schema precision=\"4000\" type=\"List&lt;io.nop.api.core.beans.VarMetaBean&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "    </messages>\n" +
  "\n" +
  "    <services>\n" +
  "        <service className=\"io.nop.rule.api.RuleService\" displayName=\"规则引擎服务\" name=\"RuleService\"\n" +
  "                 i18n-en:displayName=\"Rule Service\">\n" +
  "            <method displayName=\"执行规则\" mutation=\"true\" name=\"executeRule\"\n" +
  "                    requestMessage=\"io.nop.rule.api.beans.RuleRequestBean\"\n" +
  "                    responseMessage=\"io.nop.rule.api.beans.RuleResultBean\" tagSet=\"sync\"\n" +
  "                    i18n-en:displayName=\"Execute Rule\"/>\n" +
  "            <method displayName=\"得到规则元数据\" name=\"getRuleMeta\" requestMessage=\"io.nop.rule.api.beans.RuleKeyBean\"\n" +
  "                    responseMessage=\"io.nop.rule.api.beans.RuleMetaBean\" tagSet=\"sync\"\n" +
  "                    i18n-en:displayName=\"Get Rule Meta\"/>\n" +
  "        </service>\n" +
  "    </services>\n" +
  "</api>"

///|
let wf_text : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!--__XGEN_FORCE_OVERRIDE__-->\n" +
  "<api apiPackageName=\"io.nop.wf.api\" ext:appName=\"nop-wf\" ext:serviceModuleName=\"nop-wf-core\"\n" +
  "     ext:servicePackageName=\"io.nop.wf.core.service\" ext:apiModuleName=\"nop-wf-api\"\n" +
  "     ext:mavenGroupId=\"io.github.entropy-cloud\" ext:mavenArtifactId=\"nop-wf\" ext:mavenVersion=\"2.0.0-SNAPSHOT\"\n" +
  "     ext:platformVersion=\"2.0.0-SNAPSHOT\" x:schema=\"/nop/schema/api.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "     xmlns:i18n-en=\"i18n-en\" xmlns:ref-i18n-en=\"ref-i18n-en\" xmlns:ext=\"ext\" xmlns:xpl=\"xpl\" xmlns:ui=\"ui\">\n" +
  "\n" +
  "    <messages>\n" +
  "        <message displayName=\"启动工作流请求消息\" name=\"WfStartRequestBean\" i18n-en:displayName=\"Workflow Start Request\">\n" +
  "            <field displayName=\"工作流名称\" mandatory=\"true\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" mandatory=\"true\" name=\"wfVersion\" propId=\"2\"\n" +
  "                   i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"启动参数\" name=\"wfParams\" propId=\"3\" i18n-en:displayName=\"Workflow Params\">\n" +
  "                <schema precision=\"4000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流名称\" name=\"parentWfName\" propId=\"4\" i18n-en:displayName=\"Parent Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流版本\" name=\"parentWfVersion\" propId=\"5\" i18n-en:displayName=\"Parent Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流ID\" name=\"parentWfId\" propId=\"6\" i18n-en:displayName=\"Parent Workflow ID\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流步骤ID\" name=\"parentWfStepId\" propId=\"7\" i18n-en:displayName=\"Parent Workflow Step ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"启动工作流响应消息\" name=\"WfStartResponseBean\" i18n-en:displayName=\"Workflow Start Response\">\n" +
  "            <field displayName=\"工作流名称\" mandatory=\"true\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" mandatory=\"true\" name=\"wfVersion\" propId=\"2\"\n" +
  "                   i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" mandatory=\"true\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"管理者类型\" name=\"managerType\" propId=\"4\" i18n-en:displayName=\"Manager Type\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"管理者名称\" name=\"managerName\" propId=\"5\" i18n-en:displayName=\"Manager Name\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"管理者ID\" name=\"managerId\" propId=\"6\" i18n-en:displayName=\"Manager ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"管理者部门ID\" name=\"managerDeptId\" propId=\"7\" i18n-en:displayName=\"Manager Dept ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"通知子工作流完成请求消息\" name=\"WfSubFlowEndRequestBean\"\n" +
  "                 i18n-en:displayName=\"Notify SubFlow End Request\">\n" +
  "            <field displayName=\"工作流名称\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" name=\"wfVersion\" propId=\"2\" i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" mandatory=\"true\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"状态\" mandatory=\"true\" name=\"status\" propId=\"4\" i18n-en:displayName=\"Status\">\n" +
  "                <schema type=\"Integer\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"结果数据\" name=\"results\" propId=\"5\" i18n-en:displayName=\"Results\">\n" +
  "                <schema precision=\"4000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流名称\" name=\"parentWfName\" propId=\"6\" i18n-en:displayName=\"Parent Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流版本\" name=\"parentWfVersion\" propId=\"7\" i18n-en:displayName=\"Parent Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流ID\" name=\"parentWfId\" propId=\"8\" i18n-en:displayName=\"Parent Workflow ID\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"父工作流步骤ID\" name=\"parentWfStepId\" propId=\"9\" i18n-en:displayName=\"Parent Workflow Step ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"执行动作请求消息\" name=\"WfChangeActorRequestBean\" i18n-en:displayName=\"Change Actor Request\">\n" +
  "            <field displayName=\"工作流名称\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" name=\"wfVersion\" propId=\"2\" i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" mandatory=\"true\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流步骤ID\" mandatory=\"true\" name=\"stepId\" propId=\"4\" i18n-en:displayName=\"Step ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"参与者类型\" name=\"actorType\" propId=\"5\" i18n-en:displayName=\"Action Type\">\n" +
  "                <schema precision=\"100\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"参与者ID\" name=\"actorId\" propId=\"6\" i18n-en:displayName=\"Action ID\">\n" +
  "                <schema precision=\"100\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"参与者部门ID\" name=\"actorDeptId\" propId=\"6\" i18n-en:displayName=\"Action Dept ID\">\n" +
  "                <schema precision=\"100\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"拥有者ID\" name=\"ownerId\" propId=\"7\" i18n-en:displayName=\"Owner ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"扩展属性\" name=\"attrs\" propId=\"9\" i18n-en:displayName=\"Attributes\">\n" +
  "                <schema precision=\"200\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"执行动作请求消息\" name=\"WfActionRequestBean\" i18n-en:displayName=\"Workflow Action Request\">\n" +
  "            <field displayName=\"工作流名称\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" name=\"wfVersion\" propId=\"2\" i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" mandatory=\"true\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流步骤ID\" mandatory=\"true\" name=\"stepId\" propId=\"4\" i18n-en:displayName=\"Step ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"执行动作\" mandatory=\"true\" name=\"actionName\" propId=\"5\" i18n-en:displayName=\"Action Name\">\n" +
  "                <schema precision=\"100\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"执行参数\" name=\"args\" propId=\"6\" i18n-en:displayName=\"Action Args\">\n" +
  "                <schema precision=\"4000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"执行命令请求消息\" name=\"WfCommandRequestBean\" i18n-en:displayName=\"Workflow Command Request\">\n" +
  "            <field displayName=\"工作流名称\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" name=\"wfVersion\" propId=\"2\" i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" mandatory=\"true\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"执行参数\" name=\"args\" propId=\"5\" i18n-en:displayName=\"Action Args\">\n" +
  "                <schema precision=\"4000\" type=\"Map&lt;java.lang.String,java.lang.Object&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"流程信号请求消息\" name=\"WfSignalRequestBean\" i18n-en:displayName=\"Workflow Signal Request\">\n" +
  "            <field displayName=\"工作流名称\" mandatory=\"true\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" mandatory=\"true\" name=\"wfVersion\" propId=\"2\"\n" +
  "                   i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" mandatory=\"true\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"信号集合\" mandatory=\"true\" name=\"signals\" propId=\"4\" i18n-en:displayName=\"Signals\">\n" +
  "                <schema precision=\"2000\" type=\"Set&lt;java.lang.String&gt;\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"是否开启\" mandatory=\"true\" name=\"on\" propId=\"5\" i18n-en:displayName=\"On\">\n" +
  "                <schema type=\"boolean\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"批量转办请求消息\" name=\"WfTransferActorsRequestBean\" i18n-en:displayName=\"Transfer Actors Request\">\n" +
  "            <field displayName=\"原处理人ID\" mandatory=\"true\" name=\"fromUserId\" propId=\"1\" i18n-en:displayName=\"From User ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"目标处理人ID\" mandatory=\"true\" name=\"toUserId\" propId=\"2\" i18n-en:displayName=\"To User ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"限定工作流ID集合\" name=\"wfIds\" propId=\"3\" i18n-en:displayName=\"Workflow IDs\">\n" +
  "                <schema precision=\"4000\" type=\"Set&lt;java.lang.String&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"批量转办结果消息\" name=\"WfTransferResultBean\" i18n-en:displayName=\"Transfer Actors Result\">\n" +
  "            <field displayName=\"成功数量\" mandatory=\"true\" name=\"successCount\" propId=\"1\"\n" +
  "                   i18n-en:displayName=\"Success Count\">\n" +
  "                <schema type=\"int\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"失败明细\" name=\"failedItems\" propId=\"2\" i18n-en:displayName=\"Failed Items\">\n" +
  "                <schema precision=\"4000\" type=\"List&lt;io.nop.wf.api.beans.WfTransferFailedItemBean&gt;\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "        <message displayName=\"批量转办失败项\" name=\"WfTransferFailedItemBean\" i18n-en:displayName=\"Transfer Actors Failed Item\">\n" +
  "            <field displayName=\"工作流名称\" name=\"wfName\" propId=\"1\" i18n-en:displayName=\"Workflow Name\">\n" +
  "                <schema precision=\"500\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流版本\" name=\"wfVersion\" propId=\"2\" i18n-en:displayName=\"Workflow Version\">\n" +
  "                <schema type=\"Long\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"工作流ID\" name=\"wfId\" propId=\"3\" i18n-en:displayName=\"Workflow ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"步骤ID\" name=\"stepId\" propId=\"4\" i18n-en:displayName=\"Step ID\">\n" +
  "                <schema precision=\"50\" type=\"String\"/>\n" +
  "            </field>\n" +
  "            <field displayName=\"失败原因\" name=\"reason\" propId=\"5\" i18n-en:displayName=\"Reason\">\n" +
  "                <schema precision=\"4000\" type=\"String\"/>\n" +
  "            </field>\n" +
  "        </message>\n" +
  "    </messages>\n" +
  "\n" +
  "    <services>\n" +
  "        <service className=\"io.nop.wf.api.WorkflowService\" displayName=\"工作流服务\" name=\"WorkflowService\"\n" +
  "                 i18n-en:displayName=\"Workflow Service\">\n" +
  "            <method displayName=\"启动工作流\" mutation=\"true\" name=\"startWorkflow\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfStartRequestBean\"\n" +
  "                    responseMessage=\"io.nop.wf.api.beans.WfStartResponseBean\" i18n-en:displayName=\"Start\"/>\n" +
  "            <method displayName=\"通知子工作流结束\" mutation=\"true\" name=\"notifySubFlowEnd\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfSubFlowEndRequestBean\" responseMessage=\"void\"\n" +
  "                    i18n-en:displayName=\"Notify SubFlow End\"/>\n" +
  "            <method displayName=\"执行动作\" mutation=\"true\" name=\"invokeAction\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfActionRequestBean\" responseMessage=\"Object\"\n" +
  "                    i18n-en:displayName=\"Invoke Action\"/>\n" +
  "            <method displayName=\"中止工作流\" mutation=\"true\" name=\"killWorkflow\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfCommandRequestBean\" responseMessage=\"void\"\n" +
  "                    i18n-en:displayName=\"Kill\"/>\n" +
  "            <method displayName=\"暂停工作流\" mutation=\"true\" name=\"suspendWorkflow\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfCommandRequestBean\" responseMessage=\"void\"\n" +
  "                    i18n-en:displayName=\"Suspend\"/>\n" +
  "            <method displayName=\"继续工作流\" mutation=\"true\" name=\"resumeWorkflow\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfCommandRequestBean\" responseMessage=\"void\"\n" +
  "                    i18n-en:displayName=\"Resume\"/>\n" +
  "            <method displayName=\"流程信号\" mutation=\"true\" name=\"signalWf\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfSignalRequestBean\" responseMessage=\"void\"\n" +
  "                    i18n-en:displayName=\"Signal Workflow\"/>\n" +
  "            <method displayName=\"批量转办\" mutation=\"true\" name=\"transferActors\"\n" +
  "                    requestMessage=\"io.nop.wf.api.beans.WfTransferActorsRequestBean\"\n" +
  "                    responseMessage=\"io.nop.wf.api.beans.WfTransferResultBean\" i18n-en:displayName=\"Transfer Actors\"/>\n" +
  "        </service>\n" +
  "    </services>\n" +
  "</api>"

///|
/// 全 4 item（inventory 顺序：rule src、rule target/classes、wf src、wf target/classes）。
pub fn api_corpus_items() -> Array[CorpusItem] {
  [
    {
      path: "nop-rule/nop-rule-api/src/main/resources/_vfs/nop/rule/model/nop-rule.api.xml",
      rel_path: "nop/rule/model/nop-rule.api.xml",
      sha256: "bf9c5f0e1f8de19df8e543f54e1c15e75a64910bd1b10bb5709db0c963fd1be5",
      text: rule_text,
    },
    {
      path: "nop-rule/nop-rule-api/target/classes/_vfs/nop/rule/model/nop-rule.api.xml",
      rel_path: "nop/rule/model/nop-rule.api.xml",
      sha256: "bf9c5f0e1f8de19df8e543f54e1c15e75a64910bd1b10bb5709db0c963fd1be5",
      text: rule_text,
    },
    {
      path: "nop-wf/nop-wf-api/src/main/resources/_vfs/nop/wf/model/nop-wf.api.xml",
      rel_path: "nop/wf/model/nop-wf.api.xml",
      sha256: "779ccbff877c52e403807777492f868551ca9997c2b9e55087e32869ab1c55ad",
      text: wf_text,
    },
    {
      path: "nop-wf/nop-wf-api/target/classes/_vfs/nop/wf/model/nop-wf.api.xml",
      rel_path: "nop/wf/model/nop-wf.api.xml",
      sha256: "779ccbff877c52e403807777492f868551ca9997c2b9e55087e32869ab1c55ad",
      text: wf_text,
    },
  ]
}

///|
/// 唯一 relPath 数（family 口径：2）。
pub const API_FAMILY_UNIQUE_REL_PATHS : Int32 = 2

///|
/// inventory `api` family 全量 item 数（4/4 全量，零抽样）。
pub const API_FAMILY_ITEM_COUNT : Int32 = 4

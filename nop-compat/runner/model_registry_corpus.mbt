/// nop-compat runner — WI16 四族（mapper / register-model / xdoc / xpt）
/// 逐 path 语料 harness 数据面（WI11 OA-2，plan
/// docs/plans/nop-model-compat/2026-12-31-15300-wi11-open-audit-findings-fix-plan.md）。
///
/// 诚实披露（强度分层，与 WI16 P1/P2 裁定正文逐字口径一致）：本面 = 声明子集
/// 良构解析（XML well-formedness + `x:schema` 可挂载 + 顶层结构可挂载外部可
/// 观察面）；**本裁定是支持子集裁定与唯一 carrier 登记，不是加载兼容声明**——
/// 这四族的加载兼容声明只能由 owner 计划的 suite 通道 case 证据承载
///（nop-compatibility-scope §4.2/§4.5；WI16 冻结裁定原文锚定）。OA-9 强度分层
/// 披露：本 face 与「真加载器逐文件语义校验」不同强度——良构/挂载/形状锚是
/// 外部可观察面在场检查，处置表 class=`full-load` 的语义强度以本头注披露为准
///（不冒充语义 recompute；WI15 xjs 文本面同档先例）。
///
/// path 清单权威 = WI16 P1/P2 裁定表 = 固定 pin inventory 四族 items 全量
///（137 = mapper 6 + register-model 105 + xdoc 2 + xpt 24 = src 70 + build 67）；
/// src 项从 nopDir live 文件原样嵌入（零抽样；本工具链无块字符串语法，逐行
/// 转义拼接承载），sha256 与 nop-compat/suite/inventories/nop-builtin-models.json
/// 逐位合验（wbtest sha256_hex 守卫 + check-model-hashes.mjs live-disk 守卫）。
/// 构建副本（mapper 3 / register-model 52 / xpt 12 / xdoc 0）= registered carrier
/// parity-wi4：生成器逐 path 在盘配对背书——67/67 build copy 与其 src 项
/// relPath 同 suffix、盘上 sha256 恒等（配对背书 ≠ 语义 recompute；只登记
/// 计数 EXPECTED_*_BUILD_COUNT + 配对数常量，不做加载断言）。
/// GENERATED FILE — _tmp/gen-registry-corpus.mjs（WI11 executor scratch，
/// 再生不手改）。放非测试文件以承载 moon.pkg 既有依赖（runner 测试铁律
/// 不变：测试本体零宿主读取）。

///|
/// inventory item 记录（path=nopDir 相对路径，sha256=inventory verbatim）。
#derive(Eq, Debug)
pub(all) struct RegistryCorpusItem {
  path : String
  rel_path : String
  sha256 : String
  text : String
}

///|
///文本常量 mapper_text_0
let mapper_text_0 : String = "<mapper x:extends=\"super\" x:schema=\"/nop/spring/schema/mapper.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <!-- 定制使用nop_auth_user表 -->\n" +
  "    <sql id=\"selectUserVo\">\n" +
  "        select u.user_id, u.dept_id, u.user_name, u.nick_name\n" +
  "        from nop_auth_user u\n" +
  "    </sql>\n" +
  "\n" +
  "    <delete id=\"deleteUserByIds\" parameterType=\"Long\">\n" +
  "        update sys_user set del_flag = '2' where user_id in\n" +
  "        <foreach collection=\"array\" item=\"userId\" open=\"(\" separator=\",\" close=\")\">\n" +
  "            #{userId}\n" +
  "        </foreach>\n" +
  "    </delete>\n" +
  "</mapper>"

///|
///文本常量 mapper_text_1
let mapper_text_1 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "\n" +
  "<mapper namespace=\"io.nop.demo.spring.SysUserMapper\" x:schema=\"/nop/spring/schema/mapper.xdef\"\n" +
  "        xmlns:x=\"/nop/schema/xdsl.xdef\" x:extends=\"_gen/_SysUser.mapper.xml\">\n" +
  "\n" +
  "    <resultMap id=\"SysUserResult\">\n" +
  "        <association property=\"dept\" column=\"dept_id\" javaType=\"io.nop.demo.spring.domain.SysDept\"\n" +
  "                     resultMap=\"deptResult\"/>\n" +
  "        <collection property=\"roles\" javaType=\"java.util.List\" resultMap=\"RoleResult\"/>\n" +
  "    </resultMap>\n" +
  "\n" +
  "    <update id=\"resetUserPwd\" parameterType=\"io.nop.demo.spring.domain.SysUser\">\n" +
  "        update sys_user set password = #{password} where user_name = #{userName}\n" +
  "    </update>\n" +
  "</mapper>"

///|
///文本常量 mapper_text_2
let mapper_text_2 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<!DOCTYPE mapper\n" +
  "        PUBLIC \"-//mybatis.org//DTD Mapper 3.0//EN\"\n" +
  "        \"http://mybatis.org/dtd/mybatis-3-mapper.dtd\">\n" +
  "<mapper namespace=\"io.nop.demo.spring.SysUserMapper\" x:schema=\"/nop/spring/schema/mapper.xdef\"\n" +
  "        xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "\n" +
  "    <resultMap type=\"io.nop.demo.spring.domain.SysUser\" id=\"SysUserResult\">\n" +
  "        <id property=\"userId\" column=\"user_id\"/>\n" +
  "        <result property=\"deptId\" column=\"dept_id\"/>\n" +
  "        <result property=\"userName\" column=\"user_name\"/>\n" +
  "        <result property=\"nickName\" column=\"nick_name\"/>\n" +
  "        <result property=\"email\" column=\"email\"/>\n" +
  "        <result property=\"phonenumber\" column=\"phonenumber\"/>\n" +
  "        <result property=\"sex\" column=\"sex\"/>\n" +
  "        <result property=\"avatar\" column=\"avatar\"/>\n" +
  "        <result property=\"password\" column=\"password\"/>\n" +
  "        <result property=\"status\" column=\"status\"/>\n" +
  "        <result property=\"delFlag\" column=\"del_flag\"/>\n" +
  "        <result property=\"loginIp\" column=\"login_ip\"/>\n" +
  "        <result property=\"loginDate\" column=\"login_date\"/>\n" +
  "        <result property=\"createBy\" column=\"create_by\"/>\n" +
  "        <result property=\"createTime\" column=\"create_time\"/>\n" +
  "        <result property=\"updateBy\" column=\"update_by\"/>\n" +
  "        <result property=\"updateTime\" column=\"update_time\"/>\n" +
  "        <result property=\"remark\" column=\"remark\"/>\n" +
  "    </resultMap>\n" +
  "\n" +
  "    <resultMap id=\"deptResult\" type=\"io.nop.demo.spring.domain.SysDept\">\n" +
  "        <id property=\"deptId\" column=\"dept_id\"/>\n" +
  "        <result property=\"parentId\" column=\"parent_id\"/>\n" +
  "        <result property=\"deptName\" column=\"dept_name\"/>\n" +
  "        <result property=\"ancestors\" column=\"ancestors\"/>\n" +
  "        <result property=\"orderNum\" column=\"order_num\"/>\n" +
  "        <result property=\"leader\" column=\"leader\"/>\n" +
  "        <result property=\"status\" column=\"dept_status\"/>\n" +
  "    </resultMap>\n" +
  "\n" +
  "    <resultMap id=\"RoleResult\" type=\"io.nop.demo.spring.domain.SysRole\">\n" +
  "        <id property=\"roleId\" column=\"role_id\"/>\n" +
  "        <result property=\"roleName\" column=\"role_name\"/>\n" +
  "        <result property=\"roleKey\" column=\"role_key\"/>\n" +
  "        <result property=\"roleSort\" column=\"role_sort\"/>\n" +
  "        <result property=\"dataScope\" column=\"data_scope\"/>\n" +
  "        <result property=\"status\" column=\"role_status\"/>\n" +
  "    </resultMap>\n" +
  "\n" +
  "    <sql id=\"selectUserVo\">\n" +
  "        select u.user_id, u.dept_id, u.user_name, u.nick_name, u.email, u.avatar, u.phonenumber, u.password, u.sex,\n" +
  "        u.status, u.del_flag, u.login_ip, u.login_date, u.create_by, u.create_time, u.remark,\n" +
  "        d.dept_id, d.parent_id, d.ancestors, d.dept_name, d.order_num, d.leader, d.status as dept_status,\n" +
  "        r.role_id, r.role_name, r.role_key, r.role_sort, r.data_scope, r.status as role_status\n" +
  "        from sys_user u\n" +
  "        left join sys_dept d on u.dept_id = d.dept_id\n" +
  "        left join sys_user_role ur on u.user_id = ur.user_id\n" +
  "        left join sys_role r on r.role_id = ur.role_id\n" +
  "    </sql>\n" +
  "\n" +
  "    <select id=\"selectUserList\" parameterType=\"io.nop.demo.spring.domain.SysUser\" resultMap=\"SysUserResult\">\n" +
  "        select u.user_id, u.dept_id, u.nick_name, u.user_name, u.email, u.avatar, u.phonenumber, u.sex, u.status,\n" +
  "        u.del_flag, u.login_ip, u.login_date, u.create_by, u.create_time, u.remark, d.dept_name, d.leader from sys_user\n" +
  "        u\n" +
  "        left join sys_dept d on u.dept_id = d.dept_id\n" +
  "        where u.del_flag = '0'\n" +
  "        <if test=\"userId != null and userId != 0\">\n" +
  "            AND u.user_id = #{userId}\n" +
  "        </if>\n" +
  "        <if test=\"userName != null and userName != ''\">\n" +
  "            AND u.user_name like concat('%', #{userName}, '%')\n" +
  "        </if>\n" +
  "        <if test=\"status != null and status != ''\">\n" +
  "            AND u.status = #{status}\n" +
  "        </if>\n" +
  "        <if test=\"phonenumber != null and phonenumber != ''\">\n" +
  "            AND u.phonenumber like concat('%', #{phonenumber}, '%')\n" +
  "        </if>\n" +
  "        <if test=\"params.beginTime != null and params.beginTime != ''\"><!-- 开始时间检索 -->\n" +
  "            AND date_format(u.create_time,'%y%m%d') &gt;= date_format(#{params.beginTime},'%y%m%d')\n" +
  "        </if>\n" +
  "        <if test=\"params.endTime != null and params.endTime != ''\"><!-- 结束时间检索 -->\n" +
  "            AND date_format(u.create_time,'%y%m%d') &lt;= date_format(#{params.endTime},'%y%m%d')\n" +
  "        </if>\n" +
  "        <if test=\"deptId != null and deptId != 0\">\n" +
  "            AND (u.dept_id = #{deptId} OR u.dept_id IN ( SELECT t.dept_id FROM sys_dept t WHERE find_in_set(#{deptId},\n" +
  "            ancestors) ))\n" +
  "        </if>\n" +
  "        <!-- 数据范围过滤 -->\n" +
  "        \u{24}{params.dataScope}\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"selectAllocatedList\" parameterType=\"io.nop.demo.spring.domain.SysUser\" resultMap=\"SysUserResult\">\n" +
  "        select distinct u.user_id, u.dept_id, u.user_name, u.nick_name, u.email, u.phonenumber, u.status, u.create_time\n" +
  "        from sys_user u\n" +
  "        left join sys_dept d on u.dept_id = d.dept_id\n" +
  "        left join sys_user_role ur on u.user_id = ur.user_id\n" +
  "        left join sys_role r on r.role_id = ur.role_id\n" +
  "        where u.del_flag = '0' and r.role_id = #{roleId}\n" +
  "        <if test=\"userName != null and userName != ''\">\n" +
  "            AND u.user_name like concat('%', #{userName}, '%')\n" +
  "        </if>\n" +
  "        <if test=\"phonenumber != null and phonenumber != ''\">\n" +
  "            AND u.phonenumber like concat('%', #{phonenumber}, '%')\n" +
  "        </if>\n" +
  "        <!-- 数据范围过滤 -->\n" +
  "        \u{24}{params.dataScope}\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"selectUnallocatedList\" parameterType=\"io.nop.demo.spring.domain.SysUser\" resultMap=\"SysUserResult\">\n" +
  "        select distinct u.user_id, u.dept_id, u.user_name, u.nick_name, u.email, u.phonenumber, u.status, u.create_time\n" +
  "        from sys_user u\n" +
  "        left join sys_dept d on u.dept_id = d.dept_id\n" +
  "        left join sys_user_role ur on u.user_id = ur.user_id\n" +
  "        left join sys_role r on r.role_id = ur.role_id\n" +
  "        where u.del_flag = '0' and (r.role_id != #{roleId} or r.role_id IS NULL)\n" +
  "        and u.user_id not in (select u.user_id from sys_user u inner join sys_user_role ur on u.user_id = ur.user_id and\n" +
  "        ur.role_id = #{roleId})\n" +
  "        <if test=\"userName != null and userName != ''\">\n" +
  "            AND u.user_name like concat('%', #{userName}, '%')\n" +
  "        </if>\n" +
  "        <if test=\"phonenumber != null and phonenumber != ''\">\n" +
  "            AND u.phonenumber like concat('%', #{phonenumber}, '%')\n" +
  "        </if>\n" +
  "        <!-- 数据范围过滤 -->\n" +
  "        \u{24}{params.dataScope}\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"selectUserByUserName\" parameterType=\"String\" resultMap=\"SysUserResult\">\n" +
  "        <include refid=\"selectUserVo\"/>\n" +
  "        where u.user_name = #{userName} and u.del_flag = '0'\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"selectUserById\" parameterType=\"String\" resultMap=\"SysUserResult\">\n" +
  "        <include refid=\"selectUserVo\"/>\n" +
  "        where u.user_id = #{userId}\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"checkUserNameUnique\" parameterType=\"String\" resultMap=\"SysUserResult\">\n" +
  "        select user_id, user_name from sys_user where user_name = #{userName} and del_flag = '0' limit 1\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"checkPhoneUnique\" parameterType=\"String\" resultMap=\"SysUserResult\">\n" +
  "        select user_id, phonenumber from sys_user where phonenumber = #{phonenumber} and del_flag = '0' limit 1\n" +
  "    </select>\n" +
  "\n" +
  "    <select id=\"checkEmailUnique\" parameterType=\"String\" resultMap=\"SysUserResult\">\n" +
  "        select user_id, email from sys_user where email = #{email} and del_flag = '0' limit 1\n" +
  "    </select>\n" +
  "\n" +
  "    <insert id=\"insertEntity\" parameterType=\"io.nop.demo.spring.domain.SysUser\" useGeneratedKeys=\"true\" keyProperty=\"userId\">\n" +
  "        insert into sys_user(\n" +
  "        <if test=\"userId != null and userId != 0\">user_id,</if>\n" +
  "        <if test=\"deptId != null and deptId != 0\">dept_id,</if>\n" +
  "        <if test=\"userName != null and userName != ''\">user_name,</if>\n" +
  "        <if test=\"nickName != null and nickName != ''\">nick_name,</if>\n" +
  "        <if test=\"email != null and email != ''\">email,</if>\n" +
  "        <if test=\"avatar != null and avatar != ''\">avatar,</if>\n" +
  "        <if test=\"phonenumber != null and phonenumber != ''\">phonenumber,</if>\n" +
  "        <if test=\"sex != null and sex != ''\">sex,</if>\n" +
  "        <if test=\"password != null and password != ''\">password,</if>\n" +
  "        <if test=\"status != null and status != ''\">status,</if>\n" +
  "        <if test=\"createBy != null and createBy != ''\">create_by,</if>\n" +
  "        <if test=\"remark != null and remark != ''\">remark,</if>\n" +
  "        create_time\n" +
  "        )values(\n" +
  "        <if test=\"userId != null and userId != ''\">#{userId},</if>\n" +
  "        <if test=\"deptId != null and deptId != ''\">#{deptId},</if>\n" +
  "        <if test=\"userName != null and userName != ''\">#{userName},</if>\n" +
  "        <if test=\"nickName != null and nickName != ''\">#{nickName},</if>\n" +
  "        <if test=\"email != null and email != ''\">#{email},</if>\n" +
  "        <if test=\"avatar != null and avatar != ''\">#{avatar},</if>\n" +
  "        <if test=\"phonenumber != null and phonenumber != ''\">#{phonenumber},</if>\n" +
  "        <if test=\"sex != null and sex != ''\">#{sex},</if>\n" +
  "        <if test=\"password != null and password != ''\">#{password},</if>\n" +
  "        <if test=\"status != null and status != ''\">#{status},</if>\n" +
  "        <if test=\"createBy != null and createBy != ''\">#{createBy},</if>\n" +
  "        <if test=\"remark != null and remark != ''\">#{remark},</if>\n" +
  "        sysdate()\n" +
  "        )\n" +
  "    </insert>\n" +
  "\n" +
  "    <update id=\"updateUser\" parameterType=\"io.nop.demo.spring.domain.SysUser\">\n" +
  "        update sys_user\n" +
  "        <set>\n" +
  "            <if test=\"deptId != null and deptId != 0\">dept_id = #{deptId},</if>\n" +
  "            <if test=\"userName != null and userName != ''\">user_name = #{userName},</if>\n" +
  "            <if test=\"nickName != null and nickName != ''\">nick_name = #{nickName},</if>\n" +
  "            <if test=\"email != null \">email = #{email},</if>\n" +
  "            <if test=\"phonenumber != null \">phonenumber = #{phonenumber},</if>\n" +
  "            <if test=\"sex != null and sex != ''\">sex = #{sex},</if>\n" +
  "            <if test=\"avatar != null and avatar != ''\">avatar = #{avatar},</if>\n" +
  "            <if test=\"password != null and password != ''\">password = #{password},</if>\n" +
  "            <if test=\"status != null and status != ''\">status = #{status},</if>\n" +
  "            <if test=\"loginIp != null and loginIp != ''\">login_ip = #{loginIp},</if>\n" +
  "            <if test=\"loginDate != null\">login_date = #{loginDate},</if>\n" +
  "            <if test=\"updateBy != null and updateBy != ''\">update_by = #{updateBy},</if>\n" +
  "            <if test=\"remark != null\">remark = #{remark},</if>\n" +
  "            update_time = sysdate()\n" +
  "        </set>\n" +
  "        where user_id = #{userId}\n" +
  "    </update>\n" +
  "\n" +
  "    <update id=\"updateUserStatus\" parameterType=\"io.nop.demo.spring.domain.SysUser\">\n" +
  "        update sys_user set status = #{status} where user_id = #{userId}\n" +
  "    </update>\n" +
  "\n" +
  "    <update id=\"updateUserAvatar\" parameterType=\"io.nop.demo.spring.domain.SysUser\">\n" +
  "        update sys_user set avatar = #{avatar} where user_name = #{userName}\n" +
  "    </update>\n" +
  "\n" +
  "    <update id=\"resetUserPwd\" parameterType=\"io.nop.demo.spring.domain.SysUser\">\n" +
  "        update sys_user set password = #{password} where user_name = #{userName}\n" +
  "    </update>\n" +
  "\n" +
  "    <delete id=\"deleteUserById\" parameterType=\"Long\">\n" +
  "        update sys_user set del_flag = '2' where user_id = #{userId}\n" +
  "    </delete>\n" +
  "\n" +
  "    <delete id=\"deleteUserByIds\" parameterType=\"Long\">\n" +
  "        update sys_user set del_flag = '2' where user_id in\n" +
  "        <foreach collection=\"array\" item=\"userId\" open=\"(\" separator=\",\" close=\")\">\n" +
  "            #{userId}\n" +
  "        </foreach>\n" +
  "    </delete>\n" +
  "\n" +
  "</mapper>"

///|
/// `mapper` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn mapper_corpus_items() -> Array[RegistryCorpusItem] {
  [
    {
      path: "nop-demo/nop-spring-demo/src/test/resources/_vfs/_delta/default/nop/spring/mapper/SysUser.mapper.xml",
      rel_path: "_delta/default/nop/spring/mapper/SysUser.mapper.xml",
      sha256: "3bb6481ce8e897f43260c2973f3360d58a55247f89e166a16a29009c1a4fa9bb",
      text: mapper_text_0,
    },
    {
      path: "nop-demo/nop-spring-demo/src/test/resources/_vfs/nop/spring/mapper/SysUser.mapper.xml",
      rel_path: "nop/spring/mapper/SysUser.mapper.xml",
      sha256: "68da85e8aed4b5029fa6e5e3f50104dd8dfcd07c46fa6f8f96b377c2f72ea0c6",
      text: mapper_text_1,
    },
    {
      path: "nop-demo/nop-spring-demo/src/test/resources/_vfs/nop/spring/mapper/_gen/_SysUser.mapper.xml",
      rel_path: "nop/spring/mapper/_gen/_SysUser.mapper.xml",
      sha256: "f1fa5b7a5b8b16dc2f5b20f99875c443492e3709a6f1b33185792800d290b976",
      text: mapper_text_2,
    },
  ]
}

///|
/// inventory `mapper` family 全量 item 数（total = src + build）。
pub const EXPECTED_MAPPER_COUNT : Int32 = 6

///|
/// src 侧 item 数（逐文件语料断言面）。
pub const EXPECTED_MAPPER_SRC_COUNT : Int32 = 3

///|
/// 构建副本数（registered carrier parity-wi4；生成器逐 path 在盘同 sha 配对背书）。
pub const EXPECTED_MAPPER_BUILD_COUNT : Int32 = 3

///|
///文本常量 regmodel_text_0
let regmodel_text_0 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"agent-plan\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"agent-plan.xml\" schemaPath=\"/nop/schema/ai/agent-plan.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"agent-plan.yaml\" schemaPath=\"/nop/schema/ai/agent-plan.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_1
let regmodel_text_1 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"agent\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"agent.xml\" schemaPath=\"/nop/schema/ai/agent.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_2
let regmodel_text_2 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"recipe\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"recipe.xml\" schemaPath=\"/nop/schema/ai/recipe.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_3
let regmodel_text_3 : String = "<!--\n" +
  "  Test-only delta for the \"agent-plan\" register-model.\n" +
  "  使用与 main agent-plan.register-model.xml 相同的 name=\"agent-plan\"，\n" +
  "  RegisterModelDiscovery.discover() 会按 name 聚合并经 DeltaMerger 合并，\n" +
  "  因此本文件声明的 .agent-plan.md loader 会被追加到 main 的 xml/yaml loader 之后，\n" +
  "  仅在 test classpath（含 nop-record-mapping）下注册。\n" +
  "  文件名与 main 不同（agent-plan-md vs agent-plan），避免 VFS 同路径去重。\n" +
  "-->\n" +
  "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"agent-plan\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"agent-plan.md\" mappingName=\"agentPlan.Markdown_to_AgentPlanModel\"\n" +
  "                class=\"io.nop.record_mapping.md.MarkdownDslResourceLoaderFactory\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_4
let regmodel_text_4 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"ai-api\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"ai-api.xml\" schemaPath=\"/nop/schema/coder/api.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_5
let regmodel_text_5 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"ai-auth\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"ai-auth.xml\" schemaPath=\"/nop/schema/coder/auth.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_6
let regmodel_text_6 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"ai-orm\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"ai-orm.xml\" schemaPath=\"/nop/ai/schema/coder/orm.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_7
let regmodel_text_7 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"llm\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"llm.xml\" schemaPath=\"/nop/schema/ai/llm.xdef\"/>\n" +
  "        <!--\n" +
  "        [跨 provider 故障转移声明（plan 2026-08-01-1905-3）+ 模型类路由组声明（plan 2026-08-15-0849-2）]\n" +
  "        两个 opt-in 全局配置文件：_default.llm-failover.xml / _default.model-class.xml。\n" +
  "        llm-failover.xml 注册补上了 W1/W2 时代未登记的 fileType（无文件 = 零回归，不影响既有行为）；\n" +
  "        model-class.xml 为 W5 新配置面（Q8 裁定）。\n" +
  "        -->\n" +
  "        <xdsl-loader fileType=\"llm-failover.xml\" schemaPath=\"/nop/schema/ai/llm-failover.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"model-class.xml\" schemaPath=\"/nop/schema/ai/model-class.xdef\"/>\n" +
  "        <!--\n" +
  "        [cost-aware 定价配置面（plan 2682 Phase 1，设计 D1）]\n" +
  "        opt-in 全局配置文件 /nop/ai/pricing/_default.pricing.xml；无文件 = 无定价视图 = 零回归直通。\n" +
  "        -->\n" +
  "        <xdsl-loader fileType=\"pricing.xml\" schemaPath=\"/nop/schema/ai/ai-pricing.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_8
let regmodel_text_8 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"prompt\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"prompt.xml\" schemaPath=\"/nop/schema/ai/prompt.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"prompt.yaml\" schemaPath=\"/nop/schema/ai/prompt.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_9
let regmodel_text_9 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"ai-tool\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"tool.xml\" schemaPath=\"/nop/schema/ai/tool/tool.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_10
let regmodel_text_10 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"batch\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"batch.xml\" schemaPath=\"/nop/schema/task/batch.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_11
let regmodel_text_11 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"export-db\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"export-db.xml\" schemaPath=\"/nop/schema/db/export-db.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_12
let regmodel_text_12 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"import-db\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"import-db.xml\" schemaPath=\"/nop/schema/db/import-db.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_13
let regmodel_text_13 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"batch-gen\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xlsx-loader fileType=\"batch-gen.xlsx\" impPath=\"/nop/batch/imp/batch-gen.imp.xml\"/>\n" +
  "        <loader fileType=\"batch-gen.json\" class=\"io.nop.batch.gen.model.BatchGenModelLoader\"/>\n" +
  "        <loader fileType=\"batch-gen.json5\" class=\"io.nop.batch.gen.model.BatchGenModelLoader\"/>\n" +
  "        <loader fileType=\"batch-gen.yaml\" class=\"io.nop.batch.gen.model.BatchGenModelLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_14
let regmodel_text_14 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"code-semantics\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"code-semantics.xml\" schemaPath=\"/nop/code/schema/code-semantics.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_15
let regmodel_text_15 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"credential-type\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"credential-type.xml\" schemaPath=\"/nop/schema/credential/credential-type.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_16
let regmodel_text_16 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"imp\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"imp.xml\" schemaPath=\"/nop/schema/excel/imp.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_17
let regmodel_text_17 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"packet-codec\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"packet-codec.xml\" schemaPath=\"/nop/schema/record/packet-codec.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_18
let regmodel_text_18 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"record-file\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"record-file.xml\" schemaPath=\"/nop/schema/record/record-file.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"record-file.yaml\" schemaPath=\"/nop/schema/record/record-file.xdef\"/>\n" +
  "        <xlsx-loader fileType=\"record-file.xlsx\" impPath=\"/nop/record/imp/record-file.imp.xml\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_19
let regmodel_text_19 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"record\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"record.xml\" schemaPath=\"/nop/schema/record/record.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_20
let regmodel_text_20 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"css\">\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"css\" class=\"io.nop.web.page.DynamicCssModelLoader\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_21
let regmodel_text_21 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"js\">\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"js\" class=\"io.nop.web.page.DynamicJsModelLoader\"/>\n" +
  "        <loader fileType=\"mjs\" class=\"io.nop.web.page.DynamicJsModelLoader\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_22
let regmodel_text_22 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xpage\">\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"page.xml\" class=\"io.nop.web.page.PageModelLoaderFactory\"/>\n" +
  "        <loader fileType=\"page.json\" class=\"io.nop.web.page.PageModelLoaderFactory\"/>\n" +
  "        <loader fileType=\"page.json5\" class=\"io.nop.web.page.PageModelLoaderFactory\"/>\n" +
  "        <loader fileType=\"page.yaml\" class=\"io.nop.web.page.PageModelLoaderFactory\"/>\n" +
  "        <loader fileType=\"flux.yaml\" class=\"io.nop.web.page.PageModelLoaderFactory\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_23
let regmodel_text_23 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xview\" xdefPath=\"/nop/schema/xui/xview.xdef\">\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"view.xml\" class=\"io.nop.web.page.ViewModelLoaderFactory\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_24
let regmodel_text_24 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"table-validator\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"table-validator.xml\" schemaPath=\"/nop/schema/table-validator.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_25
let regmodel_text_25 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"validator\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"validator.xml\" schemaPath=\"/nop/schema/validator.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_26
let regmodel_text_26 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"orm\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"orm.xml\" schemaPath=\"/nop/schema/orm/orm.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"orm.json\" schemaPath=\"/nop/schema/orm/orm.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"orm.yaml\" schemaPath=\"/nop/schema/orm/orm.xdef\"/>\n" +
  "        <loader fileType=\"orm.md\" mappingName=\"orm.Md_to_OrmModel\" class=\"io.nop.record_mapping.md.MarkdownDslResourceLoaderFactory\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_27
let regmodel_text_27 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"markdown\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"tpl.md\" class=\"io.nop.markdown.simple.MarkdownDocumentLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_28
let regmodel_text_28 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"record-mappings\">\n" +
  "\n" +
  "    <resolve-handler resolveInDir=\"/nop/record/mapping\"/>\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"record-mappings.xml\" schemaPath=\"/nop/schema/record/record-mappings.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"record-mappings.yaml\" schemaPath=\"/nop/schema/record/record-mappings.xdef\"/>\n" +
  "        <xlsx-loader fileType=\"record-mappings.xlsx\" impPath=\"/nop/record/imp/record-mappings.imp.xml\" />\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_29
let regmodel_text_29 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"dict\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"dict.xml\" schemaPath=\"/nop/schema/orm/dict.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"dict.yaml\" schemaPath=\"/nop/schema/orm/dict.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_30
let regmodel_text_30 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xlib\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"xlib\" schemaPath=\"/nop/schema/xlib.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_31
let regmodel_text_31 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xmeta\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"xmeta\" schemaPath=\"/nop/schema/xmeta.xdef\"/>\n" +
  "\n" +
  "        <loader fileType=\"xjava\" class=\"io.nop.xlang.xmeta.xjava.JavaObjMetaLoader\" optional=\"true\"/>\n" +
  "\n" +
  "    </loaders>\n" +
  "\n" +
  "    <transformers>\n" +
  "        <transformer target=\"xdef\" class=\"io.nop.xlang.xmeta.impl.ObjMetaToXDef\"/>\n" +
  "    </transformers>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_32
let regmodel_text_32 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xpl\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"xpl\" class=\"io.nop.xlang.xpl.loader.HtmlXplModelLoader\"/>\n" +
  "        <loader fileType=\"xgen\" class=\"io.nop.xlang.xpl.loader.HtmlXplModelLoader\"/>\n" +
  "        <loader fileType=\"xrun\" class=\"io.nop.xlang.xpl.loader.NoneXplModelLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_33
let regmodel_text_33 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xt\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"xt.xml\" schemaPath=\"/nop/schema/xt.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_34
let regmodel_text_34 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xtask\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"xtask\" class=\"io.nop.xlang.xpl.impl.XplTaskLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_35
let regmodel_text_35 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xdef\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"xdef\" class=\"io.nop.xlang.xdef.parse.XDefinitionLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "    <transformers>\n" +
  "        <transformer target=\"xmeta\" class=\"io.nop.xlang.xdef.impl.XDefToObjMeta\"/>\n" +
  "    </transformers>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_36
let regmodel_text_36 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"simple\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"simple.xml\" schemaPath=\"/schema/simple.xdef\"/>\n" +
  "        <loader fileType=\"simple\" class=\"io.nop.xlang.xdsl.SimpleDslLoader\" />\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_37
let regmodel_text_37 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"api\">\n" +
  "    <loaders>\n" +
  "        <xlsx-loader fileType=\"api.xlsx\" impPath=\"/nop/rpc/imp/api.imp.xml\"/>\n" +
  "        <xdsl-loader fileType=\"api.xml\" schemaPath=\"/nop/schema/api.xdef\"/>\n" +
  "        <loader fileType=\"proto\" class=\"io.nop.rpc.model.proto.ProtoApiModelLoader\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_38
let regmodel_text_38 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"dialect\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"dialect.xml\" class=\"io.nop.dao.dialect.loader.DialectModelLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_39
let regmodel_text_39 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"orm\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"orm.xml\" schemaPath=\"/nop/schema/orm/orm.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"orm.json\" schemaPath=\"/nop/schema/orm/orm.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"orm.yaml\" schemaPath=\"/nop/schema/orm/orm.xdef\"/>\n" +
  "        <xlsx-loader fileType=\"orm.xlsx\" impPath=\"/nop/orm/imp/orm.imp.xml\"/>\n" +
  "        <loader fileType=\"orm.md\" mappingName=\"orm.Md_to_OrmModel\" optional=\"true\"\n" +
  "                class=\"io.nop.record_mapping.md.MarkdownDslResourceLoaderFactory\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_40
let regmodel_text_40 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"orm\">\n" +
  "    <loaders>\n" +
  "        <!-- 追加pdm解析器。系统初始化时会将这里的配置与orm.register-model.xml中的配置合并 -->\n" +
  "        <loader fileType=\"pdm\" class=\"io.nop.orm.pdm.PdmModelLoader\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_41
let regmodel_text_41 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"sql-lib\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"sql-lib.xml\" schemaPath=\"/nop/schema/orm/sql-lib.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_42
let regmodel_text_42 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"xpt\" xdefPath=\"/nop/schema/excel/workbook.xdef\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <loader fileType=\"xpt.xml\" class=\"io.nop.report.core.build.XptModelLoader\"/>\n" +
  "        <loader fileType=\"xpt.xlsx\" class=\"io.nop.report.core.build.XptModelLoader\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_43
let regmodel_text_43 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"rule\">\n" +
  "\n" +
  "    <resolve-handler resolveInDir=\"/nop/rule\"/>\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"rule.yaml\" schemaPath=\"/nop/schema/rule.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"rule.xml\" schemaPath=\"/nop/schema/rule.xdef\"/>\n" +
  "\n" +
  "        <xlsx-loader fileType=\"rule.xlsx\"\n" +
  "                     impPath=\"/nop/rule/imp/rule.imp.xml\"/>\n" +
  "\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_44
let regmodel_text_44 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"rule\">\n" +
  "    <resolve-handler defaultLoaderBean=\"nopDaoRuleModelLoader\"/>\n" +
  "</model>"

///|
///文本常量 regmodel_text_45
let regmodel_text_45 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"test\">\n" +
  "    <loaders>\n" +
  "        <xlsx-loader fileType=\"test.xlsx\" impPath=\"/nop/test/imp/test.imp.xml\" />\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_46
let regmodel_text_46 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"gateway\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"gateway.xml\" schemaPath=\"/nop/schema/gateway.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_47
let regmodel_text_47 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"task\">\n" +
  "\n" +
  "    <resolve-handler resolveInDir=\"/nop/task\"/>\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"task-lib.xml\" schemaPath=\"/nop/schema/task/task.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"task.xml\" schemaPath=\"/nop/schema/task/task.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"task-lib.yaml\" schemaPath=\"/nop/schema/task/task.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"task.yaml\" schemaPath=\"/nop/schema/task/task.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"task-lib.json5\" schemaPath=\"/nop/schema/task/task.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"task.json5\" schemaPath=\"/nop/schema/task/task.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_48
let regmodel_text_48 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"lint\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"rule.yml\" schemaPath=\"/nop/lint/schema/lint-rule.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"rule.json\" schemaPath=\"/nop/lint/schema/lint-rule.xdef\"/>\n" +
  "        <xdsl-loader fileType=\"ruleset.yml\" schemaPath=\"/nop/lint/schema/lint-ruleset.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>\n" +
  ""

///|
///文本常量 regmodel_text_49
let regmodel_text_49 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"state-machine\">\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"fsm.xml\" schemaPath=\"/nop/schema/biz/state-machine.xdef\"/>\n" +
  "    </loaders>\n" +
  "</model>"

///|
///文本常量 regmodel_text_50
let regmodel_text_50 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"wf\" >\n" +
  "\n" +
  "    <resolve-handler resolveInDir=\"/nop/wf\"/>\n" +
  "\n" +
  "    <loaders>\n" +
  "\n" +
  "        <xdsl-loader fileType=\"xwf\" schemaPath=\"/nop/schema/wf/wf.xdef\"/>\n" +
  "\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_51
let regmodel_text_51 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"wf\" >\n" +
  "\n" +
  "    <resolve-handler defaultLoaderBean=\"nopDaoWorkflowModelLoader\"/>\n" +
  "\n" +
  "\n" +
  "</model>"

///|
///文本常量 regmodel_text_52
let regmodel_text_52 : String = "<model x:schema=\"/nop/schema/register-model.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "       name=\"graph-designer\">\n" +
  "\n" +
  "    <loaders>\n" +
  "        <xdsl-loader fileType=\"graph-designer.xml\" schemaPath=\"/nop/schema/designer/graph-designer.xdef\"/>\n" +
  "    </loaders>\n" +
  "\n" +
  "</model>"

///|
/// `register-model` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn regmodel_corpus_items() -> Array[RegistryCorpusItem] {
  [
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/core/registry/agent-plan.register-model.xml",
      rel_path: "nop/core/registry/agent-plan.register-model.xml",
      sha256: "761b4a3c6d69a7735ab79093020ed9633e50e3877383a669d2ffe13f7b4e8a47",
      text: regmodel_text_0,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/core/registry/agent.register-model.xml",
      rel_path: "nop/core/registry/agent.register-model.xml",
      sha256: "d50818337f00ba0f03ea9298ee671f1a1e73d861bd892d6e56ec12bfde2fbc93",
      text: regmodel_text_1,
    },
    {
      path: "nop-ai/nop-ai-agent/src/main/resources/_vfs/nop/core/registry/recipe.register-model.xml",
      rel_path: "nop/core/registry/recipe.register-model.xml",
      sha256: "5a9ad1c187b115697131d1afa99a152aee2911f4e402b7f1b76f60a25a2ec686",
      text: regmodel_text_2,
    },
    {
      path: "nop-ai/nop-ai-agent/src/test/resources/_vfs/nop/core/registry/agent-plan-md.register-model.xml",
      rel_path: "nop/core/registry/agent-plan-md.register-model.xml",
      sha256: "9f32c22416318d9a4a8c2f0d9b22336e7c62289317cdd7464d4851ef81421ee0",
      text: regmodel_text_3,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/core/registry/ai-api.register-model.xml",
      rel_path: "nop/core/registry/ai-api.register-model.xml",
      sha256: "9b9bb013646b968ea50a3f2fb946c6f03adf5a0f19359bde522f9ee3c45ca38e",
      text: regmodel_text_4,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/core/registry/ai-auth.register-model.xml",
      rel_path: "nop/core/registry/ai-auth.register-model.xml",
      sha256: "9967eb7e4fa12e158f95b38549b456c23e9a8b854bc0c263c24b6578090ec51d",
      text: regmodel_text_5,
    },
    {
      path: "nop-ai/nop-ai-coder/src/main/resources/_vfs/nop/core/registry/ai-orm.register-model.xml",
      rel_path: "nop/core/registry/ai-orm.register-model.xml",
      sha256: "8ffe33be1623371ec2da1962b97c59df275e9e68bcd467953530885a7ba17037",
      text: regmodel_text_6,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/core/registry/llm.register-model.xml",
      rel_path: "nop/core/registry/llm.register-model.xml",
      sha256: "e5f4a948081178207cc13a263575dd2c47fec69b25fb4763f39215804ad8d181",
      text: regmodel_text_7,
    },
    {
      path: "nop-ai/nop-ai-core/src/main/resources/_vfs/nop/core/registry/prompt.register-model.xml",
      rel_path: "nop/core/registry/prompt.register-model.xml",
      sha256: "e9fc38219d05852cfc793728c62ba044d9401a28fc822b04f23e8faca2562d57",
      text: regmodel_text_8,
    },
    {
      path: "nop-ai/nop-ai-toolkit/src/main/resources/_vfs/nop/core/registry/ai-tool.register-model.xml",
      rel_path: "nop/core/registry/ai-tool.register-model.xml",
      sha256: "2e5571c5a356a6d6981a6dd29edacb043b0d0fe29e8787808add13ffb30eaadf",
      text: regmodel_text_9,
    },
    {
      path: "nop-batch/nop-batch-core/src/main/resources/_vfs/nop/core/registry/batch.register-model.xml",
      rel_path: "nop/core/registry/batch.register-model.xml",
      sha256: "3f11c1c0bf7349278cd85a58a938842f87c08ed33003db6c2f35fd953a5fc5fb",
      text: regmodel_text_10,
    },
    {
      path: "nop-batch/nop-batch-exp/src/main/resources/_vfs/nop/core/registry/export-db.register-model.xml",
      rel_path: "nop/core/registry/export-db.register-model.xml",
      sha256: "b5343bbf7a2f0471b05993dbec2a23713f05deb8d7f5e1a15fc99b06aed4c257",
      text: regmodel_text_11,
    },
    {
      path: "nop-batch/nop-batch-exp/src/main/resources/_vfs/nop/core/registry/import-db.register-model.xml",
      rel_path: "nop/core/registry/import-db.register-model.xml",
      sha256: "97cfbe2d340294146e19d484d0ce3ceb7897d14cb63d44701159915049a9c018",
      text: regmodel_text_12,
    },
    {
      path: "nop-batch/nop-batch-gen/src/main/resources/_vfs/nop/core/registry/batch-gen.register-model.xml",
      rel_path: "nop/core/registry/batch-gen.register-model.xml",
      sha256: "ed7f2dbf284a8e14bb17aeaaa99c38125dadd6115538f504b36223d6d481a575",
      text: regmodel_text_13,
    },
    {
      path: "nop-code/nop-code-core/src/main/resources/_vfs/nop/core/registry/code-semantics.register-model.xml",
      rel_path: "nop/core/registry/code-semantics.register-model.xml",
      sha256: "b50053322e739ebd7caa9d72b2935f1b1c12fe67e7e418546cad7a96e7cd38c1",
      text: regmodel_text_14,
    },
    {
      path: "nop-credential/nop-credential-service/src/main/resources/_vfs/nop/core/registry/credential-type.register-model.xml",
      rel_path: "nop/core/registry/credential-type.register-model.xml",
      sha256: "cf38ca2af082174e9a9ef90e1694e362ee6bad7311f403ee84eabbc43d18eefc",
      text: regmodel_text_15,
    },
    {
      path: "nop-format/nop-excel/src/main/resources/_vfs/nop/core/registry/imp.register-model.xml",
      rel_path: "nop/core/registry/imp.register-model.xml",
      sha256: "ba26182d83a99aed3f1586accd051948c1d3ece2f9a111dfd1dafe7fffb0b9fc",
      text: regmodel_text_16,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/core/registry/packet-codec.register-model.xml",
      rel_path: "nop/core/registry/packet-codec.register-model.xml",
      sha256: "fb8880ee376e521ff98f6a0b4a877ed40a0f6174434f9f85b35ca2d4a574d867",
      text: regmodel_text_17,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/core/registry/record-file.register-model.xml",
      rel_path: "nop/core/registry/record-file.register-model.xml",
      sha256: "3b82f738ed5062ad2a9ea1053e7022b988121ff5523a818052586ff94bec5c91",
      text: regmodel_text_18,
    },
    {
      path: "nop-format/nop-record/src/main/resources/_vfs/nop/core/registry/record.register-model.xml",
      rel_path: "nop/core/registry/record.register-model.xml",
      sha256: "109190f24b00ad3b45d84fcfd90b840d225d143d3e192352dccd97b6d3cab399",
      text: regmodel_text_19,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/core/registry/css.register-model.xml",
      rel_path: "nop/core/registry/css.register-model.xml",
      sha256: "e82cbad6ef9e4adc40aa06c2626701cdd1fd73c5a6dd00376856b7596021cad7",
      text: regmodel_text_20,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/core/registry/js.register-model.xml",
      rel_path: "nop/core/registry/js.register-model.xml",
      sha256: "1ff988277d195a1ce9fdc26719a041040ad545eb4399f836923f70c36e93b085",
      text: regmodel_text_21,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/core/registry/page.register-model.xml",
      rel_path: "nop/core/registry/page.register-model.xml",
      sha256: "0fc611631150cc159a53e7b97926d9516d934f2489c0a289b098872c7aca4603",
      text: regmodel_text_22,
    },
    {
      path: "nop-frontend-support/nop-web/src/main/resources/_vfs/nop/core/registry/view.register-model.xml",
      rel_path: "nop/core/registry/view.register-model.xml",
      sha256: "32c3a48f386525fab9b8de48da71e516fa2241c3f8f67dafe3846b2071e85f48",
      text: regmodel_text_23,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/nop/core/registry/table-validator.register-model.xml",
      rel_path: "nop/core/registry/table-validator.register-model.xml",
      sha256: "e8b1a2cf10aa1a940388d8dfef549416542c3072c062f45490d105557e4880f0",
      text: regmodel_text_24,
    },
    {
      path: "nop-kernel/nop-core/src/main/resources/_vfs/nop/core/registry/validator.register-model.xml",
      rel_path: "nop/core/registry/validator.register-model.xml",
      sha256: "d2bf54623112fe83f223c34ba5a3e80fa85093d4b7b2053dbfe87f2dbf8cf2dc",
      text: regmodel_text_25,
    },
    {
      path: "nop-kernel/nop-kernel-cli/demo/_vfs/_delta/default/nop/core/registry/orm.register-model.xml",
      rel_path: "_delta/default/nop/core/registry/orm.register-model.xml",
      sha256: "ed4fb09c61ed7f62db32a8c6214294210617c6461529f6f04302d7b133a20951",
      text: regmodel_text_26,
    },
    {
      path: "nop-kernel/nop-markdown/src/main/resources/_vfs/nop/core/registry/markdown.register-model.xml",
      rel_path: "nop/core/registry/markdown.register-model.xml",
      sha256: "d1f19e7b3da9378f96b3b648ef6543169d2bea9decf98ca624ba507348c91c60",
      text: regmodel_text_27,
    },
    {
      path: "nop-kernel/nop-record-mapping/src/main/resources/_vfs/nop/core/registry/record-mappings.register-model.xml",
      rel_path: "nop/core/registry/record-mappings.register-model.xml",
      sha256: "15a06bdf99f1859d7d3133a461e87bb63f912be8128feed2ee2fb6f501027015",
      text: regmodel_text_28,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/dict.register-model.xml",
      rel_path: "nop/core/registry/dict.register-model.xml",
      sha256: "10152b49b1d88ae741f8d6efdf8eb8770d9aa2bcd3d163af03a5f6d15ae3c596",
      text: regmodel_text_29,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/xlib.register-model.xml",
      rel_path: "nop/core/registry/xlib.register-model.xml",
      sha256: "ee93a9d483ae83ad6c46980b44bd8aad92040fff4ab4ab9c5057a2f28bab6590",
      text: regmodel_text_30,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/xmeta.register-model.xml",
      rel_path: "nop/core/registry/xmeta.register-model.xml",
      sha256: "6d6bdf5e02bb12f6a4f5c62771885072ea3cf4c2a7ffc46fc23bbe55f93c2ffb",
      text: regmodel_text_31,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/xpl.register-model.xml",
      rel_path: "nop/core/registry/xpl.register-model.xml",
      sha256: "a87c11c3702d41fd692a365e8533d1db663fe30861ee0654174ac1ca5e831d0d",
      text: regmodel_text_32,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/xt.register-model.xml",
      rel_path: "nop/core/registry/xt.register-model.xml",
      sha256: "a44b265ce7bf874e617af51258c3efdd1cdd7ead41051626ac8c3a9bf288ee5c",
      text: regmodel_text_33,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/nop/core/registry/xtask.register-model.xml",
      rel_path: "nop/core/registry/xtask.register-model.xml",
      sha256: "351ac8699479d3693609ae22f2f547a91a4fdb71568b6ba5fc14b706385bae22",
      text: regmodel_text_34,
    },
    {
      path: "nop-kernel/nop-xlang/src/main/resources/_vfs/xdef.register-model.xml",
      rel_path: "xdef.register-model.xml",
      sha256: "ddf266617c9d313c8ccf02da8464d96deb18eddb5c691040b0c50f04aa787777",
      text: regmodel_text_35,
    },
    {
      path: "nop-kernel/nop-xlang/src/test/resources/_vfs/nop/core/registry/simple.register-model.xml",
      rel_path: "nop/core/registry/simple.register-model.xml",
      sha256: "1edb0a29a262edadbb6c8b96c6fd450d5e18c567cf421fb8dcaf9264025caea0",
      text: regmodel_text_36,
    },
    {
      path: "nop-network/nop-rpc/nop-rpc-model/src/main/resources/_vfs/nop/core/registry/api.register-model.xml",
      rel_path: "nop/core/registry/api.register-model.xml",
      sha256: "b3f9d751abfe927ba7548f3f97b9076937b3895147515c358fe64403bf573844",
      text: regmodel_text_37,
    },
    {
      path: "nop-persistence/nop-dao/src/main/resources/_vfs/nop/core/registry/dialect.register-model.xml",
      rel_path: "nop/core/registry/dialect.register-model.xml",
      sha256: "f032a0ed1f040faee99ca53f063897d199b335dd6e240f0441c8bef772ffb6bf",
      text: regmodel_text_38,
    },
    {
      path: "nop-persistence/nop-orm-model/src/main/resources/_vfs/nop/core/registry/orm.register-model.xml",
      rel_path: "nop/core/registry/orm.register-model.xml",
      sha256: "6202eba6e61a400c5283601e50882e0068304f2733b2d094065452271bca1baa",
      text: regmodel_text_39,
    },
    {
      path: "nop-persistence/nop-orm-pdm/src/main/resources/_vfs/nop/core/registry/orm-pdm.register-model.xml",
      rel_path: "nop/core/registry/orm-pdm.register-model.xml",
      sha256: "18728a8a4ab74110fce8989a3026657a3eaf32db9b6f18fedb9178d67147cc26",
      text: regmodel_text_40,
    },
    {
      path: "nop-persistence/nop-orm/src/main/resources/_vfs/nop/core/registry/sql-lib.register-model.xml",
      rel_path: "nop/core/registry/sql-lib.register-model.xml",
      sha256: "5ad9c7c392055ff23d300ad41043cf633ea601b728cb67ba06a484dd0685f0cc",
      text: regmodel_text_41,
    },
    {
      path: "nop-report/nop-report-core/src/main/resources/_vfs/nop/core/registry/xpt.register-model.xml",
      rel_path: "nop/core/registry/xpt.register-model.xml",
      sha256: "3bbade49331f2da704aaaf3deb191721dbccdca4d2ee8513ae8a81ee9e20a554",
      text: regmodel_text_42,
    },
    {
      path: "nop-rule/nop-rule-core/src/main/resources/_vfs/nop/core/registry/rule.register-model.xml",
      rel_path: "nop/core/registry/rule.register-model.xml",
      sha256: "da4d876c00a2733902dfcb797435843f1a35d06dfde847bf93d6b29a9110e5ac",
      text: regmodel_text_43,
    },
    {
      path: "nop-rule/nop-rule-dao/src/main/resources/_vfs/nop/core/registry/dao-rule.register-model.xml",
      rel_path: "nop/core/registry/dao-rule.register-model.xml",
      sha256: "5a27a62a2d43b3aaa520b20f69bc3ad5859d812d57a732ce9d59fdb4679f1860",
      text: regmodel_text_44,
    },
    {
      path: "nop-service-framework/nop-biz/src/test/resources/_vfs/nop/core/registry/test.register-model.xml",
      rel_path: "nop/core/registry/test.register-model.xml",
      sha256: "00981a664e870736d8ab9019f1f9e8d82f0a07bb3e651955a2106dd125070568",
      text: regmodel_text_45,
    },
    {
      path: "nop-service-framework/nop-gateway/src/main/resources/_vfs/nop/core/registry/gateway.register-model.xml",
      rel_path: "nop/core/registry/gateway.register-model.xml",
      sha256: "0376c0dd556cb706a76f843b596f8c79e9559c65e4ad1ade57aeaf40624423e4",
      text: regmodel_text_46,
    },
    {
      path: "nop-task/nop-task-core/src/main/resources/_vfs/nop/core/registry/task.register-model.xml",
      rel_path: "nop/core/registry/task.register-model.xml",
      sha256: "f81f718c318ab20210f91e26035514ca4e3020851711d356af81615a78006901",
      text: regmodel_text_47,
    },
    {
      path: "nop-tools/nop-lint/nop-lint-core/src/main/resources/_vfs/nop/core/registry/lint.register-model.xml",
      rel_path: "nop/core/registry/lint.register-model.xml",
      sha256: "602fc6eb18c2caa2d470b13c2eb3e60e24681b2e3552aa21783c32e51c0561c1",
      text: regmodel_text_48,
    },
    {
      path: "nop-utils/nop-fsm/src/main/resources/_vfs/nop/core/registry/fsm.register-model.xml",
      rel_path: "nop/core/registry/fsm.register-model.xml",
      sha256: "4e4acdc36b480c504accebec699e47aae5f1f2aa2992f996cceb30fde03d7402",
      text: regmodel_text_49,
    },
    {
      path: "nop-wf/nop-wf-core/src/main/resources/_vfs/nop/core/registry/wf.register-model.xml",
      rel_path: "nop/core/registry/wf.register-model.xml",
      sha256: "e2317ff232a89e3ab70ce4a0cbefd4a678178da5e02f16ea677aca14a16d6349",
      text: regmodel_text_50,
    },
    {
      path: "nop-wf/nop-wf-dao/src/main/resources/_vfs/nop/core/registry/dao-wf.register-model.xml",
      rel_path: "nop/core/registry/dao-wf.register-model.xml",
      sha256: "0d4ff3f8a9dfa8637b4e46b6d8db2b3afd3c9eba60b99b7994f7c4b1e34b68f6",
      text: regmodel_text_51,
    },
    {
      path: "nop-wf/nop-wf-web/src/main/resources/_vfs/nop/core/registry/graph-designer.register-model.xml",
      rel_path: "nop/core/registry/graph-designer.register-model.xml",
      sha256: "420069e037307782e7a79471e9f69f93ea36fc89ab29dbe3fc867e06c5c677b4",
      text: regmodel_text_52,
    },
  ]
}

///|
/// inventory `register-model` family 全量 item 数（total = src + build）。
pub const EXPECTED_REGMODEL_COUNT : Int32 = 105

///|
/// src 侧 item 数（逐文件语料断言面）。
pub const EXPECTED_REGMODEL_SRC_COUNT : Int32 = 53

///|
/// 构建副本数（registered carrier parity-wi4；生成器逐 path 在盘同 sha 配对背书）。
pub const EXPECTED_REGMODEL_BUILD_COUNT : Int32 = 52

///|
///文本常量 xdoc_text_0
let xdoc_text_0 : String = "<example xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         xmlns:c=\"c\" xmlns:xui=\"xui\" xmlns:xx=\"xx\"\n" +
  "         x:schema=\"example.xdef\"\n" +
  ">\n" +
  "\n" +
  "    <x:gen-extends>\n" +
  "        <view-gen:DefaultViewGenExtends xpl:lib=\"/nop/web/xlib/view-gen.xlib\"/>\n" +
  "    </x:gen-extends>\n" +
  "    <x:post-extends>\n" +
  "        <a:DoFindByMdxQuery xpl:lib=\"/test/reference/a.xlib\"/>\n" +
  "    </x:post-extends>\n" +
  "\n" +
  "    <refs><![CDATA[\n" +
  "         /test/reference/test-filter.xdef,\n" +
  "           /nop/schema/xdsl.xdef\n" +
  "    ]]></refs>\n" +
  "\n" +
  "    <xui:invalid/>\n" +
  "    <tag-no-child>\n" +
  "        <x:gen-extends>\n" +
  "            <c:script />\n" +
  "        </x:gen-extends>\n" +
  "\n" +
  "        <def/>\n" +
  "        <unknown value=\"abc\">\n" +
  "        </unknown>\n" +
  "        <xx:valid value=\"ddd\"/>\n" +
  "        <xui:invalid/>\n" +
  "        <xui:def value=\"def\"/>\n" +
  "    </tag-no-child>\n" +
  "\n" +
  "    <tag-allow-child>\n" +
  "        <abc/>\n" +
  "        <xx:def value=\"def\"/>\n" +
  "        <xui:abc/>\n" +
  "    </tag-allow-child>\n" +
  "</example>\n" +
  ""

///|
///文本常量 xdoc_text_1
let xdoc_text_1 : String = "<example xmlns:x=\"/nop/schema/xdsl.xdef\"\n" +
  "         x:schema=\"example.xdef\"\n" +
  ">\n" +
  "    <child name=\"Child\" type=\"leaf\" abc=\"abc\"/>\n" +
  "\n" +
  "    <refs>/test/reference/test-filter.xdef,\n" +
  "        /nop/schema/xdsl.xdef\n" +
  "    </refs>\n" +
  "\n" +
  "    <var com=\"abc\" value=\"abc\" type=\"\" name=\"#@adf\"/>\n" +
  "    <xjson>\n" +
  "        <name>Tom</name>\n" +
  "        <age>23</age>\n" +
  "    </xjson>\n" +
  "\n" +
  "    <unknown name=\"abc\"/>\n" +
  "</example>\n" +
  ""

///|
/// `xdoc` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xdoc_corpus_items() -> Array[RegistryCorpusItem] {
  [
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/doc/example-1.xdoc",
      rel_path: "test/doc/example-1.xdoc",
      sha256: "04ad0a434cfd23d20522520b6d73eee10447470d672138143a09d22b7503c76b",
      text: xdoc_text_0,
    },
    {
      path: "nop-dev-tools/nop-idea-plugin/src/test/resources/_vfs/test/doc/example.xdoc",
      rel_path: "test/doc/example.xdoc",
      sha256: "b7ac5997a707dd7e887bf80e8d7360ac566881489d999ec25672ceae1edb7bf4",
      text: xdoc_text_1,
    },
  ]
}

///|
/// inventory `xdoc` family 全量 item 数（total = src + build）。
pub const EXPECTED_XDOC_COUNT : Int32 = 2

///|
/// src 侧 item 数（逐文件语料断言面）。
pub const EXPECTED_XDOC_SRC_COUNT : Int32 = 2

///|
/// 构建副本数（registered carrier parity-wi4；生成器逐 path 在盘同 sha 配对背书）。
pub const EXPECTED_XDOC_BUILD_COUNT : Int32 = 0

///|
///文本常量 xpt_text_0
let xpt_text_0 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A2\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model expandType=\"r\" field=\"amount\">\n" +
  "                                    <expandExpr>list</expandExpr>\n" +
  "                                    <condStyles>\n" +
  "                                        <condStyle styleId=\"s\">\n" +
  "                                            <expr>int(&quot;abc&quot;) &gt; 1</expr>\n" +
  "                                        </condStyle>\n" +
  "                                    </condStyles>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_1
let xpt_text_1 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A2\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model expandType=\"r\" field=\"amount\">\n" +
  "                                    <expandExpr>list</expandExpr>\n" +
  "                                    <styleIdExpr>'base-style'</styleIdExpr>\n" +
  "                                    <condStyles>\n" +
  "                                        <condStyle styleId=\"high-style\">\n" +
  "                                            <expr>cellValue &gt; 1000</expr>\n" +
  "                                        </condStyle>\n" +
  "                                    </condStyles>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_2
let xpt_text_2 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A2\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model expandType=\"r\" field=\"amount\">\n" +
  "                                    <expandExpr>list</expandExpr>\n" +
  "                                    <styleIdExpr>'base-style'</styleIdExpr>\n" +
  "                                    <condStyles>\n" +
  "                                        <condStyle styleId=\"high-style\">\n" +
  "                                            <expr>cellValue &gt;= 90</expr>\n" +
  "                                        </condStyle>\n" +
  "                                        <condStyle styleId=\"mid-style\">\n" +
  "                                            <min>50</min>\n" +
  "                                            <max>90</max>\n" +
  "                                        </condStyle>\n" +
  "                                        <condStyle styleId=\"low-style\">\n" +
  "                                            <max>50</max>\n" +
  "                                        </condStyle>\n" +
  "                                    </condStyles>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_3
let xpt_text_3 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>@i18n:test.report.title|默认标题</value>\n" +
  "                            </cell>\n" +
  "                            <cell name=\"B1\" type=\"string\">\n" +
  "                                <value>静态文本</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_4
let xpt_text_4 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>明细</value>\n" +
  "                                <model editorId=\"edName\" viewerId=\"vwName\">\n" +
  "                                    <linkExpr>'/detail?id=1'</linkExpr>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                            <cell name=\"B1\" type=\"string\">\n" +
  "                                <value>100</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_5
let xpt_text_5 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>表头</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A2\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model expandType=\"r\" field=\"name\" expandMaxCount=\"2\">\n" +
  "                                    <expandExpr>list</expandExpr>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_6
let xpt_text_6 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>表头</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A2\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model expandType=\"r\" field=\"name\">\n" +
  "                                    <expandExpr>list</expandExpr>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_7
let xpt_text_7 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>\u{24}{param.pname}</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A2\" type=\"string\">\n" +
  "                                <value>\u{24}{param.count * 2}</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "    <model>\n" +
  "        <params>\n" +
  "            <param name=\"pname\" type=\"string\" required=\"true\" label=\"名称\"/>\n" +
  "            <param name=\"count\" type=\"int\" required=\"false\" defaultValue=\"3\" label=\"数量\"/>\n" +
  "        </params>\n" +
  "    </model>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_8
let xpt_text_8 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>子报表:\u{24}{param.city}</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_9
let xpt_text_9 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model>\n" +
  "                                    <subreportPath>/nop/report/test/subreport-cycle.xpt.xml</subreportPath>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_10
let xpt_text_10 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>x</value>\n" +
  "                                <model>\n" +
  "                                    <subreportPath>/nop/report/test/subreport-child.xpt.xml</subreportPath>\n" +
  "                                    <subreportParams>{city: '上海'}</subreportParams>\n" +
  "                                </model>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "</workbook>\n" +
  ""

///|
///文本常量 xpt_text_11
let xpt_text_11 : String = "<?xml version=\"1.0\" encoding=\"UTF-8\" ?>\n" +
  "<workbook x:schema=\"/nop/schema/excel/workbook.xdef\" xmlns:x=\"/nop/schema/xdsl.xdef\">\n" +
  "    <sheets>\n" +
  "        <sheet name=\"s1\">\n" +
  "            <table>\n" +
  "                <rows>\n" +
  "                    <row>\n" +
  "                        <cells>\n" +
  "                            <cell name=\"A1\" type=\"string\">\n" +
  "                                <value>\u{24}{param.pname}</value>\n" +
  "                            </cell>\n" +
  "                        </cells>\n" +
  "                    </row>\n" +
  "                </rows>\n" +
  "            </table>\n" +
  "        </sheet>\n" +
  "    </sheets>\n" +
  "    <model>\n" +
  "        <params>\n" +
  "            <param name=\"pname\" type=\"string\" required=\"true\" label=\"名称\"/>\n" +
  "            <param name=\"dept\" type=\"string\" label=\"静态部门\">\n" +
  "                <options>\n" +
  "                    <option label=\"研发\" value=\"rd\"/>\n" +
  "                    <option label=\"财务\" value=\"fin\"/>\n" +
  "                </options>\n" +
  "            </param>\n" +
  "            <param name=\"status\" type=\"string\" label=\"字典状态\" dictName=\"core/active-status\"/>\n" +
  "            <param name=\"city\" type=\"string\" label=\"SQL城市\" optionsSql=\"select name as label, code as option_value from param_city\" querySpace=\"securedDs\"/>\n" +
  "            <param name=\"cityDefault\" type=\"string\" label=\"默认数据源城市\" optionsSql=\"select name as label, code as option_value from param_city\"/>\n" +
  "        </params>\n" +
  "    </model>\n" +
  "</workbook>\n" +
  ""

///|
/// `xpt` family 全量 src item 表（pin 顺序 = inventory 顺序）。
pub fn xpt_corpus_items() -> Array[RegistryCorpusItem] {
  [
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/cond-styles-error.xpt.xml",
      rel_path: "nop/report/test/cond-styles-error.xpt.xml",
      sha256: "c8be7981f3a43d19b3737e05e2266876d1627df1e9f282a3f3fb4e8482b3b3e4",
      text: xpt_text_0,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/cond-styles-none.xpt.xml",
      rel_path: "nop/report/test/cond-styles-none.xpt.xml",
      sha256: "d22e0c2ec38fa2b5194412f40b5d0ff85acef31f6135733cd6a73f4acc74e70f",
      text: xpt_text_1,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/cond-styles.xpt.xml",
      rel_path: "nop/report/test/cond-styles.xpt.xml",
      sha256: "b459fdf9317c5bd9aff716c4d8c8b8d8274a8011ed8951d372b3a2f9b80b2997",
      text: xpt_text_2,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/i18n.xpt.xml",
      rel_path: "nop/report/test/i18n.xpt.xml",
      sha256: "683c9d694b5424e049f7dbe32b4c067ec10115794b56de008432f3587de65017",
      text: xpt_text_3,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/interact.xpt.xml",
      rel_path: "nop/report/test/interact.xpt.xml",
      sha256: "f567987ae92b3a4c7fea16d9493945610640a0bdc294ffda855353a311802032",
      text: xpt_text_4,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/max-rows-template-limit.xpt.xml",
      rel_path: "nop/report/test/max-rows-template-limit.xpt.xml",
      sha256: "6cfced3eff6a11a61e8fc04ee236a1d86f3c89336fe3e829062a1f29e63ceedc",
      text: xpt_text_5,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/max-rows.xpt.xml",
      rel_path: "nop/report/test/max-rows.xpt.xml",
      sha256: "93761faf99fb84da23663c1d2cadfbb8349e449eabf33d5af0ba51987aeeea68",
      text: xpt_text_6,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/param-model.xpt.xml",
      rel_path: "nop/report/test/param-model.xpt.xml",
      sha256: "8229b7d99a1bbc0dc8e8d99f5e1032d6104d97c0c1ce360539a4a2b9d72de7d1",
      text: xpt_text_7,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/subreport-child.xpt.xml",
      rel_path: "nop/report/test/subreport-child.xpt.xml",
      sha256: "cdca9e784b44a3cbcf094cf98a87d8a2754ffdd2039eb4dd2dbc515267dbcd56",
      text: xpt_text_8,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/subreport-cycle.xpt.xml",
      rel_path: "nop/report/test/subreport-cycle.xpt.xml",
      sha256: "491310283cc72b09e93aa16e4f4aa1281e0f03ae966f194057f1a7ca464a619d",
      text: xpt_text_9,
    },
    {
      path: "nop-report/nop-report-core/src/test/resources/_vfs/nop/report/test/subreport-main.xpt.xml",
      rel_path: "nop/report/test/subreport-main.xpt.xml",
      sha256: "dbd1a9f403ac645490fffdae7f30337c3f01a885d762d8f43ca1f52776e6d837",
      text: xpt_text_10,
    },
    {
      path: "nop-report/nop-report-service/src/test/resources/_vfs/report/auth/param-form.xpt.xml",
      rel_path: "report/auth/param-form.xpt.xml",
      sha256: "093c45df73cdc7bda574fe07e35c18c2039d4014543eb998724045e582a130d0",
      text: xpt_text_11,
    },
  ]
}

///|
/// inventory `xpt` family 全量 item 数（total = src + build）。
pub const EXPECTED_XPT_COUNT : Int32 = 24

///|
/// src 侧 item 数（逐文件语料断言面）。
pub const EXPECTED_XPT_SRC_COUNT : Int32 = 12

///|
/// 构建副本数（registered carrier parity-wi4；生成器逐 path 在盘同 sha 配对背书）。
pub const EXPECTED_XPT_BUILD_COUNT : Int32 = 12

///|
/// 四族 src 构建副本逐 path 在盘同 sha 配对背书总数（生成器实测冻结锚：
/// mapper 3/3 + register-model 52/52 + xpt 12/12 + xdoc 0/0 = 67/67）。
pub const EXPECTED_REGISTRY_BUILD_PAIRED : Int32 = 67

///|
/// 四族 src 语料总数（137 = 6 + 105 + 2 + 24，WI16 裁定聚合）。
pub const EXPECTED_REGISTRY_SRC_TOTAL : Int32 = 70

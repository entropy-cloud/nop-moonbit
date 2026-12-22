# Roles And Permissions

## Purpose

Record the current supported role model for the application.

## Baseline

- Roles: 没有产品用户角色。工作角色是：人类操作者（human operator）、AI root agent/coordinator（`lead`）、AI subagent（reviewer / auditor / executor）。
- Permissions:
  - 人类操作者：设定目标与范围、批准受保护区变更、决定是否发布/提交、验收最终结果。
  - AI coordinator：可在 `implement` 范围执行；可写 roadmap/plan/log；不自行放宽 autonomy 或受保护区；roadmap 勾选只在闭包审计接受后。
  - AI subagent：只做被派发的审查/审计/执行任务；不能自审自批。
- Visibility rules: 文档与验证证据对所有角色可见；`.env`、`_tmp/` 不入库。
- Action restrictions: 受保护区（`docs/context/ai-autonomy-policy.md` 的表）需要 owner doc + 对应证据；对外发布需要人工明确同意。
- Approval or audit requirements: 非平凡计划需要独立 draft review 与独立 closure audit；审计者不能是执行者。

## Rule

If role-based behavior affects implementation, keep this document aligned with live behavior.

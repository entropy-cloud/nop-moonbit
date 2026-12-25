# Roadmaps

## Purpose

A roadmap is a milestone index and a work-item status surface — the planning layer between owner docs and plans. Format and rules: `docs/age-guides/roadmap-authoring.md`.

- a work item is done iff its checkbox is `[x]` (closure audit passed)
- current work-in-progress is read from active plans under `docs/plans/<roadmap-slug>/`, never from a field here
- candidate work that is not yet roadmap-worthy lives as an unchecked work item or a discussion note — this directory is not a parking lot

## Current Roadmaps

| Roadmap | Scope |
| --- | --- |
| `moonbit-foundation-roadmap.md` | MoonBit 工具链/骨架、开发知识库与 AI 开发指南、模板基线适配、首次绿色基线 |
| `porting-difficulties-roadmap.md` | 四个源项目（nop 平台 / nop-chaos-flux / ERP / IoT）的移植技术难点文档与原型验证 |
| `moonbit-guide-roadmap.md` | 解析器生态与 XLang 移植调研、分门别类的 MoonBit 惯用法文档（`docs/moonbit-guide/`）与深度审计 |

When adding a roadmap, create `docs/plans/<slug>/` in the same change and add the row here.

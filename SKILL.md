---
name: wubc-monthly-work-plan
description: 填写月度重点工作到飞书多维表格。当用户提出写N月重点工作、规划N月工作计划时触发。自动读取参考、定位文档、查询执行人并批量写入。
---

# 月度重点工作录入 Skill

## 前置条件

- 所有 `lark-cli` 命令必须在 `require_escalated` 沙箱模式下运行（需网络）
- 默认使用 `--as user` 身份

## 工作流

### Step 1：读取参考

1. 读取 [`references/reference_fields.json`](references/reference_fields.json) 获取字段映射和空间信息
2. 读取6月Base的字段结构确认格式一致

### Step 2：定位目标文档

运行脚本定位或创建月份Base：

```bash
bash scripts/find_month_base.sh <月份数字>
```

脚本会：
1. 在"2026年工作计划"空间下查找 `${N}月工作计划`，不存在则创建
2. 在该节点下查找 `${N}月重点工作（会员营销部）` bitable，不存在则复制6月Base并清空记录
3. 输出 base_token 和 table_id

### Step 3：逐条录入

用户逐条提供事项信息，格式为：
```
事项名称。责任人：姓名。执行要点：xxx、xxx
```
 
 录入时，"执行目标、要点"字段需按以下结构化格式强化（参照6月成功案例）：
 ```
 执行目标:完成XXX，达到XXX指标。
 (1)要点一:具体行动描述，包含可衡量的结果；
 (2)要点二:具体行动描述；
 (3)要点三:具体行动描述；
 ……
 ```
 要点应拆解为 3–7 条可跟进、可量化的具体行动，涵盖方向对齐、方案产出、落地执行、跟踪机制等全链路。

对每条事项：

```bash
# 1. 查询执行人 open_id
lark-cli contact +search-user --query "姓名" --as user

# 2. 批量写入（建议攒几条后一次性 batch create）
lark-cli base +record-batch-create --base-token "<base_token>" --table-id "<table_id>" \
  --json '{"fields":["本月重点工作","执行目标、要点","执行人"],"rows":[
    ["事项名称","执行要点",[{"id":"<open_id>"}]]
  ]}' \
  --as user
```

### 字段映射

| 字段名 | 字段ID | 类型 | 必填 |
|--------|--------|------|------|
| 本月重点工作 | `fldtpN57RU` | text | ✅ |
| 执行目标、要点 | `fldCPALu8A` | text | |
| 执行人 | `fldoQ4wc5Y` | user[] | ✅ |
| 第一周进度 | `fldXS4sdhX` | text | |
| 第二周进度 | `fld6Y9t9tH` | text | |
| 第三周进度 | `fldAH832dk` | text | |
| 完成情况 | `fldB04q0jP` | text | |
| 完结状态 | `fldwXIvWiC` | select | |
| 父记录 | `fldrXZTta9` | link | |

### 交互方式

- 用户提供一条写一条，实时反馈
- 每条写入后显示记录ID和内容摘要
- 全部完成后汇总表格展示
- 如果用户信息不全（如缺少执行人open_id），用名称直接写入，后续人工补录
- 若用户提供的执行要点较概括，主动按结构化格式强化后再写入，并展示强化前后的对比

### 注意事项

- 写完记得更新本地 output 目录的对应文档
- 如果用户提供的月份对应的Base已存在且有旧数据，先确认是否需要清空
- 执行人字段支持多人，用 `[{"id":"ou_xxx"},{"id":"ou_yyy"}]` 格式

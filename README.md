# wubc-monthly-work-plan

填写月度重点工作到飞书多维表格（Base）。自动定位目标 Base、查询执行人 OpenID、按结构化格式批量写入，支持月份 Base 的自动查找与创建。

## 快速安装

```bash
# 通过 skill-installer 安装
scripts/install-skill-from-github.py --repo wubincai/wubc-monthly-work-plan --path wubc-monthly-work-plan

# 重启 Codex 后使用 $wubc-monthly-work-plan 触发
```

## 使用方法

在 Codex 中发起，例如：

> `$wubc-monthly-work-plan` 帮我更新7月重点工作：XX 项目推进。责任人：张三。执行要点：完成方案评审、启动试点

技能会自动完成：

1. 查找或创建对应月份的计划 Base
2. 搜索执行人的飞书 OpenID
3. 将执行要点强化为结构化格式（含量化目标和可跟进行动项）后写入

## 前置依赖

- lark-cli 已安装并认证（飞书账号）
- 需要在沙箱外执行（`require_escalated`）

## 许可证

Apache 2.0

---

> 详细使用说明见 [SKILL.md](SKILL.md)

# Project Ruby Environment Plan

设计依据：PRD 全部章节（改动小，PRD 即设计，TRD 按规则豁免——纯配置改动）。

## Step 1: 本机接线（不入库）

- 任务目标：安装 mise 与 Ruby 3.4.12/4.0.9、Bundler 4.0.23；写全局配置；`10-path.zsh` 插入 shims 条目
- 验证标准：PRD 5.1（判别目录用例）、5.4（zsh 三项检查）；`check-toolchain` 经 shims 通过
- 状态：完成（实测过程见执行报告）

## Step 2: 仓库隔离（worktree）

- 任务目标：Makefile install 目标隔离 + README + 测试；PRD/plan/执行报告入库
- 验证标准：PRD 5.5（TDD 红灯 → 298 绿）
- 状态：完成

## Step 3: 迁移与合入

- 任务目标：主仓库 `make install` 装进 vendor/bundle，serve/test/lint 验证；ff-only 合入 master 并推送；清理 worktree
- 验证标准：PRD 5.2、5.3；CI 在合入提交上成功
- 状态：完成（2026-12-07 合入 8884fdbc）

## Step 4: 一键初始化（bootstrap）

- 任务目标：`make bootstrap`（检测 Homebrew、装 mise、写三项设置、按 pin 装 Ruby 并设全局默认）+ `RUBY`/`BUNDLE` 默认值 shims 优先 + README 新机器两步
- 设计依据：PRD 2（新机器初始化、工具发现、attestation）、PRD 5.6/5.7
- 验证标准：PRD 5.6、5.7；桩测试三场景 + 本机幂等实测
- 状态：完成

## 执行方式说明

三个 step 均为本机环境操作与小于 200 行的仓库 diff，由主会话直接执行；派发实施类 subagent 不适用于机器级操作（子 agent 无法访问本会话的 shell 环境）。不采用默认的 subagent-driven-development，偏离理由在此记录。

# Project Ruby Environment 执行报告

## 1. 执行元数据

| 项 | 值 |
|----|-----|
| 日期 | 2026-12-07 |
| 集成分支 | master |
| Worktree | .agents/worktrees/project-ruby-env |
| 分支 | blog/project-ruby-env |
| 执行方式 | 主会话直接实施（机器级环境操作 + 小于 200 行仓库 diff，不派实施 subagent，理由见 plan） |
| 设计依据 | docs/features/project-ruby-env/project-ruby-env-prd.md（对话内经交互确认） |

## 2. Step 实施结果

| Step | 范围 | 结果 | 关键实测事实 |
|------|------|------|--------------|
| 1 本机接线 | mise、Ruby、zsh | 完成 | mise 2026.11.7；预编译 Ruby（未编译源码）；attestation 校验失败两次后按官方开关关闭；idiomatic 版本文件默认关闭，显式开启后判别用例全绿 |
| 2 仓库隔离 | Makefile、README、测试、文档 | 完成 | TDD 红灯先行；`make test` 298 通过；记录桩修正为完整参数 |
| 3 迁移与合入 | 主仓库迁移、合入、推送 | 完成 | worktree 与主仓库各验一轮，见 4 |

### 过程中发现并修正的问题

| 问题 | 根因 | 处置 |
|------|------|------|
| mise install ruby@3.4.12 失败 | sigstore TUF 信任根加载失败（重试两次、CDN 连通性 200，非瞬时故障） | 按官方开关 `ruby.github_attestations = false` 关闭（PRD 2 安全取舍） |
| 项目内 shim 解析到 Ruby 4.0.9 | mise 默认不读 `.ruby-version`；无配置时静默回落 PATH | 开启 `idiomatic_version_file_enable_tools`；关闭 `not_found_system_fallback`；装 4.0.9 做判别验证 |
| 新测试断言失败（尾随空格） | 记录桩只记录 `$1 $2`，`bundle install` 的 `$2` 为空 | 桩改为记录完整参数 `"$*"`，断言随之精确化（探针问题，非实现问题） |

## 3. Step 4 补录：一键初始化（bootstrap）

用户确认设计后实施。改动：Makefile 新增 `bootstrap` 目标（无 check-toolchain 前置，纯 shell，brew/mise 桩化为 `BREW`/`MISE` 变量）；`RUBY`/`BUNDLE` 默认值改为 shims 优先（`$(wildcard)` + `$(or)`）；README 改为「新机器两步」；PRD/plan 补决策与 step。

验证（PRD 5.6/5.7）：

- TDD：6 个新测试（shim 优先 3 + bootstrap 3），红灯先行；`make test` 304 通过
- RUBY/BUNDLE 展开：默认 `make -n install` 展开 shim 绝对路径；`MISE_SHIMS` 指向空目录回落裸命令
- 本机幂等实测：`make bootstrap` rc=0，已装组件自动跳过，末尾 PATH 提示与完成信息正确
- 未验证边界（如实记录）：真·全新机器路径不可得，bootstrap 的首次安装分支只经桩测试覆盖

过程修正：Edit 误吞 `recording_bundler` 函数头导致既有测试连带红（18 失败），读文件确认后还原，红灯恢复为恰好 4 个新测试；fresh 场景 brew 桩漏日志语句，补齐后全绿。

## 4. 验证

### 4.1 本机（判别用例，PRD 5.1 / 5.4；Step 4 补充见第 3 节）

| 场景 | 期望 | 实测 |
|------|------|------|
| 临时目录 `.ruby-version=4.0.9` | 4.0.9 | 4.0.9 |
| worktree `.ruby-version=3.4.12` | 3.4.12 | 3.4.12 |
| 主仓库 `.ruby-version=3.4.12` | 3.4.12 | 3.4.12 |
| /tmp（无文件） | 全局 3.4.12 | 3.4.12 |

- `10-path.zsh`：PATH 快照唯一变化为新增 shims 行；stderr 空；`ruby`/`bundle` 解析到 shims；audit 条目 22→23；启动耗时 0.30s/0.31s（基线 0.285/0.310，无回归）。shellcheck 未安装，lint 跳过（机器事实）。

### 4.2 worktree（PRD 5.2 / 5.5）

- `make check-toolchain` rc=0；`make install` rc=0，bundler 输出 `Bundled gems are installed into ./vendor/bundle`（84M）；`.bundle/config` 写入 `BUNDLE_PATH: vendor/bundle`；lockfile `BUNDLED WITH 4.0.23`
- `make build` rc=0（23 个 HTML）；`make test` 298 通过
- 共享 gem home（/opt/homebrew/lib/ruby/gems/3.4.0）在迁移期间无新写入

### 4.3 主仓库（合入后）

见下方补录。

## 5. 未修复观察项

| 观察项 | 原因 | 后续处理时机 |
|--------|------|--------------|
| 共享 gem home 里旧的 61 个 gem 仍在 | 外科式改动，不删既有安装 | 需要空间时手动 `gem uninstall` 或重装 Homebrew ruby@3.4 |
| attestation 校验关闭 | 本机网络/客户端问题未深究 | mise 升级后可尝试恢复默认 |
| zsh 配置技能载荷未含 mise | 载荷属另一仓库 | 回流 zsh-config 技能时 |
| `docs/` 随站点公开部署 | 既有行为，上一 feature 已记录 | 由仓库所有者决定是否 exclude |

## 6. 无法决策项

无。

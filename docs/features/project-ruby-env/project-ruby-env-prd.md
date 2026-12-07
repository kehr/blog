# Project Ruby Environment PRD

## 1. 背景与目标

Python 的 venv 把「包隔离」和「解释器版本选择」合成一个命令；Ruby 生态把这两层拆给 Bundler 与版本管理器分别承担。本需求为博客项目补齐这两层：

1. gem 安装进项目目录（`vendor/bundle`），不写入共享的 Homebrew gem 目录；
2. cd 进项目自动使用 `.ruby-version`（3.4.12）指定的 Ruby，目录外用机器默认版本。

用户已确认方案：mise + Bundler 本地路径。gem 源（rubygems.org）与 Ruby 版本（3.4）的既有结论不变。

## 2. 决策记录

| 决策 | 结论 | 理由 |
|------|------|------|
| 版本管理器 | mise（2026.11.7，brew 安装） | 2026 年社区共识首选；预编译 Ruby 默认免编译；比 rbenv 快 |
| 接线方式 | shims 目录静态加入 PATH，不用 `mise activate` | 与本机 zsh 配置的静态接线哲学一致，无 shell hook；shim 每次执行按 cwd 解析，天然实现目录切换 |
| `.ruby-version` 读取 | 全局配置 `idiomatic_version_file_enable_tools = ["ruby"]` | mise 默认不读惯用版本文件（2026.11 实测与官方文档一致），必须显式开启 |
| 静默回退 | `not_found_system_fallback = false` | 实测发现无配置时 shim 会静默回落到 PATH 上的 Ruby 4.0.9（错误大版本）；关闭后解析失败大声报错 |
| 目录外默认 | `mise use -g ruby@3.4.12` | 无配置目录的 shim 默认报错；全局默认保证非项目目录行为与迁移前一致 |
| gem 隔离落点 | Makefile 的 `install` 目标内 `bundle config set --local path vendor/bundle` | `.bundle/config` 被 gitignore，新克隆拿不到；写进 Makefile 让隔离成为仓库自带行为，CI 不经过 make install 不受影响 |
| 新机器初始化 | `make bootstrap`：检测 Homebrew → 装 mise → 写 mise 设置 → 按 `.ruby-version` 装 Ruby 并设全局默认 | 用户确认的一键初始化；不挂 check-toolchain 前置（新机器没有 Ruby 3.1）；不自动改用户 shell rc，只在 shims 不在 PATH 时打印提示 |
| 工具发现 | `RUBY`/`BUNDLE` 默认值 shims 优先（`$(wildcard)` 存在即用绝对路径），`MISE_SHIMS`/`BREW`/`MISE` 可覆盖 | bootstrap 之后不依赖任何 shell PATH 配置；没有 mise 的机器回落 PATH 命令（原行为） |
| attestation | bootstrap 默认关闭 `ruby.github_attestations` | 本机 sigstore TUF 信任根加载持续失败，国内网络大概率相同；sha256 与 TLS 仍在（用户确认的取舍） |
| 预检下限 | 维持 `make check-toolchain`（Ruby 3.1+/Bundler 2+） | mise Ruby 3.4.12 + Bundler 4.0.23 通过；上限仍交给 Bundler 解析 |

### GitHub Pages 兼容性

已逐点核对 CI 工作流（`pages-deploy.yml`）：CI 用 `ruby/setup-ruby@v1`（`bundler-cache: true`）自行执行 `bundle install`，从不调用 `make`；`vendor/bundle` 与 `.bundle/config` 被 gitignore，不进仓库；Jekyll 4.4.1 的 `DEFAULT_EXCLUDES`（`configuration.rb:255`）明确排除 `vendor/bundle/`；`ruby-version: 3.4` 显式指定，不读 `.ruby-version`。部署链路零接触。

### 安全取舍

mise 预编译包的 GitHub artifact attestation 校验在本机持续失败（sigstore TUF 信任根加载失败，二次重试与 CDN 连通性验证均排除瞬时故障），按官方开关关闭（`ruby.github_attestations = false`，全局配置，机器本地）。代价是跳过 sigstore 签名校验；sha256（来自 mise-versions 注册表）与 TLS 传输仍生效。个人开发机可接受，写入机器事实备查。

## 3. 机器接线（不入库）

| 项 | 内容 |
|----|------|
| 安装 | brew mise 2026.11.7；mise ruby 3.4.12 与 4.0.9（预编译）、bundler 4.0.23 |
| 全局配置 | `~/.config/mise/config.toml`：idiomatic 启用 ruby、`not_found_system_fallback = false`、`ruby.github_attestations = false`、`ruby = "3.4.12"` |
| zsh | `10-path.zsh` 在 `$RUBY_BIN` 之前插入 `~/.local/share/mise/shims`（带存在性剪枝）；原 `RUBY_FORMULA` pin 保留为无 mise 时的兜底 |

## 4. 仓库改动

| 文件 | 改动 |
|------|------|
| Makefile | `install` 目标先 `bundle config set --local path vendor/bundle` 再 `bundle install` |
| README.md | Local Development 补 gem 隔离说明与 mise 用法 |
| scripts/test_check_toolchain.py | 新增 install 隔离行为测试；记录桩改为记录完整参数 |

## 5. 验收标准

1. 三个判别目录用例：带 `.ruby-version=4.0.9` 的临时目录解析到 4.0.9；两个仓库目录（3.4.12）解析到 3.4.12；无配置目录走全局 3.4.12（证明项目级切换真实生效而非被全局掩盖）
2. `make install` 后 `bundle info jekyll` 的路径在 `vendor/bundle` 下；共享 gem 目录不再有新写入
3. `make serve` 首页 200；`make test` 全绿；`make lint` 通过
4. zsh 三项检查：PATH 快照仅新增 shims 一行、stderr 为空、audit 条目数 +1 且启动耗时无回归
5. `make test` 298 通过（含新增的 install 隔离测试，TDD 红灯先行）
6. `make bootstrap`：桩测试覆盖全新安装（brew 装 mise → 三项设置 → 按 pin 装 Ruby → 全局默认）、已装幂等（跳过 brew install）、无 Homebrew 报错；本机幂等实测通过
7. RUBY/BUNDLE 默认值：shims 存在时展开为 shim 绝对路径，`MISE_SHIMS` 指向空目录时回落 PATH 命令；命令行覆盖仍然优先

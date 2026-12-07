# make serve 工具链修复执行报告

## 1. 执行元数据

| 项 | 值 |
|----|-----|
| 日期 | 2026-12-07 |
| 集成分支 | master |
| Worktree | .agents/worktrees/serve-toolchain-fix |
| 分支 | blog/serve-toolchain-fix |
| 执行方式 | 主会话直接实施，未拆 plan（改动限于配置与构建脚本）；两个只读验收子 agent 并发 |
| 设计依据 | 对话内经交互确认的决策，见 3.1；按规则跳过 PRD 与 TRD |
| 报告位置 | 本仓库既有文档按类型分目录，本报告按现行规范放在 docs/features/ 下 |

## 2. 问题与根因

症状：新机器上 `make serve` 立即失败，`make` 退出码 2，报 `windows is not a valid platform`。

根因是三层相互独立的环境问题，修完一层才暴露下一层：

| 层 | 现象 | 根因 | 证据 |
|----|------|------|------|
| Ruby 工具链 | Bundler 无法解析 Gemfile | 机器上没有 Homebrew Ruby，`ruby` 与 `bundle` 回落到 macOS 自带的 2.6.10 与 Bundler 1.17.2，后者不认识 `platforms :windows` | `whence -a ruby` 只有 /usr/bin/ruby；复现时 `make` 退出码 2 |
| Ruby 主版本 | `version solving has failed` | Homebrew 无版本号 `ruby` 已是 4.0.9，jekyll-theme-chirpy 7.x 声明 `ruby:~> 3.1` | `bundle lock` 退出码 6；上游主干 gemspec 同为 `~> 3.1` |
| gem 源 | 证书主机名不匹配 | Gemfile 的源 `gems.ruby-china.com` 解析到的 CDN 节点返回不属于该域名的证书，HTTP 回 418 | `openssl s_client` 与 `curl` 实测 |

## 3. 实施结果

### 3.1 已确认的决策

| 事项 | 结论 | 备选 |
|------|------|------|
| 本机 Ruby 接线 | 两个 Ruby 都保留，改 `10-path.zsh` 让 ruby@3.4 优先 | `brew link ruby@3.4` |
| 项目 Ruby 版本 | 主题允许的最新版 3.4 | 最新 Ruby 4.0.9：主题 gem 声明 `ruby:~> 3.1`，无法安装 |
| Gemfile 源 | 官方 `https://rubygems.org` | 国内镜像 `mirrors.aliyun.com`：compact index 端点返回 404，是否可用未实测 |
| Makefile 预检 | 加 Ruby 与 Bundler 版本预检，只设下限 | 不加 |

### 3.2 步骤

| 步骤 | 范围 | 提交 | 关键决策与偏差 |
|------|------|------|---------------|
| 1 本机 Ruby | Homebrew ruby@3.4；10-path.zsh | 不入库（机器本地） | `RUBY_BIN` 改用 `_prefer_pinned`；`RUBY_LIB` 由同一公式名推导，原来的「取最新 gem 目录」会被没有 bin 的 4.0.0 目录挡空 |
| 2 本机 gem 配置 | .bundle/config | 不入库（已被忽略） | 旧源镜像到 rubygems.org；步骤 3 合入后不再生效 |
| 3 gem 源 | Gemfile | 见 3.3 | 恢复为提交 44c0c5c 之前的值 |
| 4 工具链预检 | Makefile、scripts/check-toolchain.rb、scripts/test_check_toolchain.py、README.md | 见 3.3 | 新增 `make test` 按目录发现测试，否则新测试文件不在任何默认入口里 |
| 5 Ruby 版本声明 | .ruby-version | 见 3.3 | 3.3.5 改为 3.4.12 |
| 6 gitignore | .gitignore | 见 3.3 | `agent-worktree create` 的要求 |

### 3.3 提交

| 提交 | 内容 |
|------|------|
| cd81010 | restore rubygems.org as the gem source |
| ab8eca4 | align the ruby version pin with the theme's supported range |
| 8bc5265 | check ruby and bundler before the jekyll targets |
| 962d14e | ignore agent worktrees |
| 本报告所在提交 | add execution report for the serve toolchain fix |

提交作者沿用仓库历史身份。合入方式经用户确认：推送功能分支后 ff-only 合入 master，再清理 worktree 与功能分支。

## 4. 验证

### 4.1 本机（不入库部分）

- `10-path.zsh`：4 个场景（两个 Ruby 并存、最新 gem 目录带 bin、只有无版本号 Ruby、未装 Ruby），改前 7 项检查失败，改后 0 项。真实 HOME 上 PATH 快照只有 Ruby 相关三处变化，stderr 为空；非登录交互 shell 的 `whence -w` 无 `function` 或空结果；`audit.sh` 的 `RUBY_LIB` 由 unset 变为 3.4.0 的 bin 目录，被剪掉的条目数不变；`verify.sh` 改前改后是同样的 6 项既有失败。shellcheck 未安装，lint 步骤未执行。
- 新终端（`zsh -lic`，不加 PATH 前缀）：`make serve` 首页 HTTP 200，LiveReload 已注入，`/archives/` 与主题 CSS 返回 200。

### 4.2 worktree

- `make test`：297 通过，其中新增 14，0 跳过；实现前的红灯阶段 13 项失败。
- 预检真实输出（`RUBY=/usr/bin/ruby BUNDLE=/usr/bin/bundle`）：

```text
Ruby 3.1+ with Bundler 2+ is required to build this site; see "Local Development" in README.md.
Found Ruby 2.6.10 at /System/Library/Frameworks/Ruby.framework/Versions/2.6/usr/bin/ruby
Found Bundler 1.17.2 at /usr/bin/bundle
```

- 对照探针：在临时副本里去掉前置依赖后，`make build` 在检查命令失败时仍执行（退出码 0）；保留前置依赖时被拦截（退出码 2）。
- 全新环境：把 HEAD 导出到临时目录并换入改过源的 Gemfile，gem 装到站点目录之外的全新路径。安装 61 个 gem，退出码 0；lockfile 的 remote 为 rubygems.org；`jekyll build` 退出码 0，生成 23 个 HTML；nokogiri 与 sass-embedded 的原生扩展可加载。探针的第一版把 gem 目录放在站点源目录内部，Jekyll 把 gem 自带的模板文章当成站点内容并报 Invalid date，属探针布局问题，与仓库无关。
- 运行时验收（登录交互 shell，不加 PATH 前缀）：`make check-toolchain` 退出码 0 且无输出；`make test` 297 通过；`make lint` 通过；`make install` 从 rubygems.org 取到元数据；`make serve` 约 3 秒后首页 HTTP 200，`/archives/`、`/about/`、主题 CSS 与两个 favicon 均为 200，首页标题 Kyle Wang，LiveReload 已注入，停服后 4000 端口释放；`make check` 的生产构建加 htmlproofer 通过（23 个文件）。

## 5. 未修复观察项

| 观察项 | 原因 | 后续处理时机 |
|--------|------|--------------|
| `.ruby-version` 与 CI 不联动，CI 显式写 `ruby-version: 3.4` | 未要求改动 CI | 需要单一来源时让 setup-ruby 读取 .ruby-version |
| 主题在 Ruby 4 上的兼容性未验证 | 4.0.9 实验中放宽 gemspec 声明的步骤未生效，解析仍被拦 | 主题发布支持 Ruby 4 的版本后升级 |
| 预检只设下限，Ruby 4.x 能通过预检，随后由 Bundler 报解析失败 | 上限会与主题的声明重复，主题放开后变成误拦 | 同上 |
| Windows 下预检可能报 `no usable Bundler` | Makefile 流程本身不支持 Windows | 出现 Windows 开发需求时 |
| zsh 配置的 `_latest_dir` 先排序再检查子目录 | 不在本次范围；Ruby 条目已绕开它 | 修改 zsh 配置技能的载荷时一并处理 |
| zsh 配置技能载荷仍假定无版本号 ruby 可用，新机器部署会得到 Ruby 4.x | 载荷不在本仓库 | 回流到该技能时 |
| zsh 配置的 audit 与 verify 脚本依赖 BSD `stat`，在 GNU stat 下误报 | 不在本次范围 | 修改该技能时 |
| `/usr/local/bin/jekyll` 与系统 Ruby 下的旧 gem 是迁移残留 | 不属于本仓库；现已被遮蔽 | 需要时手动清理 |
| 导出目录里 `posts-lastmod` 插件每个帖子打印一行 git 报错 | `git archive` 导出的目录没有 .git；真实 checkout 与 CI 不受影响 | 无需处理 |
| `docs/` 没有被 Jekyll 排除，会随站点部署，线上可用原始 Markdown 地址访问，本报告也在其中 | 既有行为，不在本次范围 | 由仓库所有者决定是否把 `docs` 加入 `_config.yml` 的 `exclude` |

## 6. 无法决策项

无。合入方式与提交作者均已由用户确认。

## 7. 子 agent 派发记录

- 全新环境验证新 gem 源：`Model tier: haiku | role=scan | S/C/R/Q/V=0/0/1/0/0`。按任务书执行完毕：安装 61 个 gem，退出码 0；`jekyll build` 退出码 1，报 Invalid date。失败源于任务书自身的布局，gem 目录被放在站点源目录内部。主会话当时没有看到它的产物和报告，自行重跑后得到同样的报错，定位到布局问题，把 gem 目录移到站点之外后构建成功，见 4.2。
- worktree 运行时验收：`Model tier: sonnet | role=scan | S/C/R/Q/V=0/0/2/0/0`。步骤 0 到 7 全部符合预期，各步退出码与主会话重取的第一手退出码、原始日志一致。
- 两个子 agent 在派发后几分钟内完成并写出报告，报告延迟约一小时才送达主会话，那时分支已经合入。送达延迟的原因未查。主会话在报告送达前依据一份被截断的目录列表判定其中一个没有执行，这个判断是错的，本节已按送达的报告更正。
- 评审：diff 小于 200 行（不含测试与文档），按降本纪律未单独派发，由主会话用测试、真实命令与对照探针自检。

## 8. 复盘与沉淀

- 可迁移规则：环境接线类改动的验收要在与用户真实终端同类的 shell 里执行。工具进程的子 shell 继承会话启动时的环境，手工加 PATH 前缀得到的通过只证明方案可行。已加入跨项目的验证证据规则并推送（提交 c196346）。
- 机器事实：本机 Ruby 接线、可达的 gem 源、缺失的 shellcheck 与 GNU stat 误报，已写入本机机器事实文件（不入库）。
- 协作偏好：并发派发子 agent 加速、工具接线走 zsh 配置而非 `brew link --force`，已写入项目记忆。
- 机械拦截：`make check-toolchain` 及其测试，见 3.3。

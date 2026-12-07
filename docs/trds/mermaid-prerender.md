# Mermaid 预渲染管线

日期：2026-12-07

## 背景与目标

博客文章中的 mermaid 图原先依赖 Chirpy 主题的运行时方案：front matter `mermaid: true` 时从 CDN 加载 mermaid@11，在读者浏览器里实时渲染。痛点：CDN JS 约 1MB 且阻塞、图表首次显示有闪现、默认渲染风格与站点气质不符。

选用 [beautiful-mermaid](https://github.com/lukilabs/beautiful-mermaid)（v1.1.3，MIT）在构建期把 ```mermaid 代码块预渲染为内联 SVG。它零 DOM 依赖、同步渲染、SVG 颜色以 CSS 变量透传（主题切换即时生效），比官方 mermaid.js 的产物更贴合本站「黑白灰线稿」的排版风格。

## 双引擎降级设计

beautiful-mermaid 是 mermaid 语法的子集实现（6 类图），因此渲染采用双引擎降级：

* 构建期判定：图类型在白名单（flowchart / state / sequence / class / er / xychart）且渲染成功 → 替换为内联 SVG
* 类型不在白名单（pie / gantt / mindmap 等）或渲染抛错 → 保留原始代码块，走 Chirpy 现有 CDN 运行时管线
* 同一篇文章混合两种图时互不干扰：预渲染 SVG 是静态 DOM，运行时 mermaid.js 只处理残留的原始代码块
* 全部图预渲染成功时，插件把 `page.mermaid` 置 false，剥离 CDN JS；有降级残留时保持加载

## 实现结构

* `scripts/mermaid-prerender.mjs`：Node 渲染器。类型白名单 + try/catch 双保险；stdin/stdout JSON 协议；内置 SVG 后处理（剥离失效的 Google Fonts @import、修正双向箭头起点方向、箭头尖端锚点、带箭头连线端点收缩 2px）
* `_plugins/mermaid_prerender.rb`：两阶段 Jekyll hook。`pre_render`（layout 套用前，唯一能改 `page.mermaid` 的时机）实测渲染并缓存结果；`post_render`（layout 之后，只能改 output 字符串）按序替换 HTML 中的 mermaid 代码块
* `assets/css/jekyll-theme-chirpy.scss` 的 `.mermaid-diagram` 块：样式定制层
* `package.json`：唯一依赖 beautiful-mermaid（devDependencies）

## 样式定制体系

目标风格为单色线稿（参考 OpenAI 图表语言）：等宽字体、统一炭色描边、节点无填充、圆角、无胶囊边标签、箭头与边框同色。

关键机制是**变量注入优先于元素覆盖**：渲染器暴露 `--border` / `--surface` 等 enrichment 变量入口，在 CSS 里桥接到 Chirpy 主题变量即可完成统一描边与去填充，深浅主题自动跟随；只有渲染器未暴露的（标题条、边标签胶囊）才退回属性选择器覆盖（`rect[fill="var(--_group-hdr)"]` 等）。SVG 颜色引用 `var(--mermaid-*)`，由页面 CSS 注入 `--main-bg` / `--text-color`，主题切换时实时响应。

细节结论：

* 双向箭头起点方向：渲染器的 `arrowhead-start` marker 存在双重反转 bug（polygon 指向左 + `orient="auto-start-reverse"` 再反转 180°），后处理改回 `orient="auto"`
* 箭头贴边：marker 锚点后移会在箭头前露线，正确做法是把带箭头的连线端点整体收缩 2px（箭头随线走）
* 六边形是 polygon 不是 rect，线宽规则需单独覆盖

## 已知限制

* beautiful-mermaid 对部分坏语法宽容解析（不报错、按字面渲染），语法对错靠作者本地预览把关，构建期不做语义校验
* 上游两个渲染缺陷（双向箭头方向、箭头穿透边框）通过渲染脚本后处理规避，后续上游修复后可移除
* jekyll serve 的 watcher 不监听 `scripts/*.mjs` 变化，改渲染脚本后需手动重建

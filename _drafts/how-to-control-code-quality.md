> 随着AI Agent、Coding Agent的普及，现在越来越多程序员写代码时不再看代码逻辑。久而久之，很多人也不再了解自己交付的代码逻辑，只认为这是AI写的，跟自己无关；但自己又要对这个事情负责，又讲不清楚。这个时候，一旦代码发生线上问题，承担责任的将是这个人个体本身。
>
> 我们现在面临的挑战是：AI是一场生产力革命，我们必须加入到这场生产力革命的浪潮中，积极拥抱和使用它，但又需要管控使用这套生产力带来的一些负面影响。那么，在软件工程领域，如何管控你所交付的代码质量？在AI时代下，这将成为一个深刻的新命题。
>
> 我对这个事情的思考是：如果你想提升使用AI交付的代码质量，可以做如下几个点：
>
> 1. 你可以不了解代码细节，但必须了解代码的业务逻辑和技术架构。
>
> 1. 你必须对业务逻辑里的关键风险点和技术架构里的关键风险点，有深刻且清晰的认知。

# AI 时代，如何管控你交付的代码质量

## 一个正在扩散的责任真空

随着 AI Agent、Coding Agent 的普及，越来越多程序员写代码时不再看代码逻辑。久而久之，很多人也不再了解自己交付的代码逻辑——只认为"这是 AI 写的，跟自己无关"。但责任并不会因此转移：代码一旦上线，承担责任的仍然是交付这段代码的那个人。于是就出现了一种尴尬的错位：人在承担责任，却讲不清楚自己交付的东西到底是什么、为什么是对的。

这不是危言耸听，而是正在发生的结构性变化。过去，"写代码"和"懂代码"天然绑定在一起——你逐行敲出来的东西，你自然知道它做了什么。AI 把这两者拆开了：代码可以被生成，但理解不会自动随之产生。如果没有人主动去补这一环，责任和认知之间就会出现一个越来越大的空洞。

## 我们必须直面的张力

AI 是一场生产力革命，我们必须加入这场浪潮，积极拥抱和使用它——这一点没有任何退路可言，犹豫和抵制只会被淘汰。但同时，我们必须管控这套生产力带来的负面影响。这两件事不是对立的选择题，而是同一件事的两面：用得越多，管得就要越严。

于是，一个新的命题摆在软件工程面前：**当代码不再是你亲手写的，你该如何管控你所交付的代码质量？**这个问题在过去不存在，因为写和懂是一体的；在 AI 时代，它成了一个必须被重新定义、重新建立标准的命题。

## 核心论点：不要求懂细节，但必须懂逻辑和架构

对这个问题，我的判断是两条相互支撑的标准：

**第一，你可以不了解代码细节，但必须了解代码的业务逻辑和技术架构。**

"细节"是实现层面的东西——变量怎么命名、循环怎么写、某个库函数怎么调用。这些细节 AI 可以处理得很好，人不必逐行校验，这正是生产力提升的来源。但"业务逻辑"回答的是"这段代码在解决什么问题、输入输出之间的因果关系是什么、边界条件下该如何表现"；"技术架构"回答的是"这段代码处在系统的什么位置、依赖什么、被什么依赖、出错会影响到哪里"。这两者是不能外包给 AI 的认知——因为只有人能够对"做什么、为什么这样做"负责，AI 只能对"怎么实现"负责。

**第二，你必须对业务逻辑里的关键风险点和技术架构里的关键风险点，有深刻且清晰的认知。**

"了解逻辑和架构"是一个较为宽泛的要求，真正决定代码质量和责任边界的，是对**关键风险点**的认知深度。不是每一处逻辑和架构细节都同等重要——真正会导致线上事故、资金损失、数据泄露、系统雪崩的，往往集中在少数几个关键点上。管控代码质量的实际抓手，就是识别这些关键点，并对它们保持清晰、可追问、可解释的认知。

业务逻辑里的关键风险点通常包括：

- 资金、计费、权限等涉及"错一次就是事故"的核心链路
- 边界条件和异常路径（空值、并发、重试、超时、幂等性）
- 与外部系统交互时的契约假设（第三方接口的行为是否真的如文档所说）
- 数据一致性相关的操作（写入顺序、事务边界、补偿逻辑）

技术架构里的关键风险点通常包括：

- 单点故障和强依赖关系（这段代码挂了，还有谁会跟着挂）
- 性能和容量假设（这段代码在当前流量下没问题，但扩大十倍呢）
- 安全边界（鉴权、输入校验、敏感数据流向）
- 可观测性缺口（出问题之后，有没有办法快速定位，还是只能靠猜）

## 这两条标准意味着什么

把这两条论点放在一起看，它们实际上重新定义了 AI 时代"负责任地交付代码"的最低标准：**你不需要能重新写出这段代码，但你需要能在被问到"这里为什么这样处理""如果输入变成这样会怎样""这个依赖挂了会发生什么"时，给出清晰的回答。**

这也给了"如何验收 AI 生成的代码"一个可操作的方向：验收的重点不应该是逐行通读代码本身，而应该是主动地向关键风险点发起校验——用边界条件去测试业务逻辑是否真的如预期，用故障场景去推演技术架构是否真的如设计。细节可以交给 AI 和测试去覆盖，但"关键风险点想清楚了没有"这件事，只能由人来完成，也只有人能够为它负责。

这同时也是对"拥抱 AI"和"管控质量"这对张力的回答：生产力的提升发生在细节层面——这正是可以放手交给 AI 的部分；而责任的锚点收缩到风险点层面——这正是人必须守住、不能外包的部分。两者并不冲突，反而互为前提：正是因为人把认知精力从铺满全部细节收缩到聚焦关键风险，才有空间真正拥抱 AI 带来的效率提升，而不是在"全懂"和"全不懂"之间被迫二选一。

## TLA+

TLA+ is a **formal specification language** created by computer scientist Leslie Lamport for describing and reasoning about systems above the implementation level, particularly concurrent and distributed systems. Rather than writing executable application code, engineers build precise mathematical models and check whether their designs satisfy properties such as safety and progress. [Leslie Lamport](https://lamport.azurewebsites.net/tla/high-level-view.html?utm_source=chatgpt.com)

### How it works

A TLA+ specification can be understood as a mathematically defined **state machine**: an initial-state predicate describes where the system may start, while actions describe the possible transitions between states. Temporal logic then expresses properties across entire sequences of states—for example, that something bad *never* happens or that something desirable *eventually* happens. [Lamport](https://lamport.org/pubs/spec-and-verifying.pdf?utm_source=chatgpt.com)

### The toolchain

The most important companion is **TLC**, an explicit-state model checker that explores reachable states of a finite model and searches for violations of specified properties. **TLAPS** provides theorem proving for deductive reasoning, while **PlusCal** offers a more algorithm-like notation that translates into TLA+ and can be an easier entry point for engineers accustomed to programming languages. [Lamport](https://lamport.org/pubs/toolbox.pdf?utm_source=chatgpt.com)

### Why it is useful

TLA+ deliberately operates **above the code level**: implementation details that do not affect the problem can be abstracted away, making subtle design errors easier to expose before implementation. This is especially valuable for distributed protocols, concurrency, fault handling, and other designs where testing individual executions can miss unusual combinations of events. [Leslie Lamport](https://lamport.azurewebsites.net/tla/high-level-view.html?utm_source=chatgpt.com)

### Related concepts



![image](how-to-control-code-quality.assets/2eac0a404462c29b.png)

多人协同场景下



在 AI 时代，软件工程的瓶颈从“写代码的速度”转移到了**“验证正确性、代码审查（Review）和反馈循环的速度”**





```excalidraw
{
  "type": "excalidraw",
  "version": 2,
  "source": "null",
  "elements": [
    {
      "id": "x6w3SJXf2d8ZonsrnxezY",
      "type": "rectangle",
      "x": 828.390625,
      "y": 265.96484375,
      "width": 146.32421875,
      "height": 56.1640625,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a0",
      "roundness": {
        "type": 3
      },
      "seed": 1356049431,
      "version": 44,
      "versionNonce": 498155479,
      "isDeleted": false,
      "boundElements": [
        {
          "type": "text",
          "id": "d_ESxRYlLmuAGEJpWWlTl"
        },
        {
          "id": "xiaTOYrCt-ki7eSvxdwhE",
          "type": "arrow"
        },
        {
          "id": "XoaK95wxz3h8B_2HCToPn",
          "type": "arrow"
        }
      ],
      "updated": 1795064089635,
      "link": null,
      "locked": false
    },
    {
      "id": "d_ESxRYlLmuAGEJpWWlTl",
      "type": "text",
      "x": 881.552734375,
      "y": 281.546875,
      "width": 40,
      "height": 25,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a1",
      "roundness": null,
      "seed": 459897847,
      "version": 42,
      "versionNonce": 1391596025,
      "isDeleted": false,
      "boundElements": [],
      "updated": 1795064034247,
      "link": null,
      "locked": false,
      "text": "代码",
      "fontSize": 20,
      "fontFamily": 5,
      "textAlign": "center",
      "verticalAlign": "middle",
      "containerId": "x6w3SJXf2d8ZonsrnxezY",
      "originalText": "代码",
      "autoResize": true,
      "lineHeight": 1.25
    },
    {
      "id": "byQmUKN-ZA6k6BwukPF71",
      "type": "rectangle",
      "x": 1074.71484375,
      "y": 265.96484375,
      "width": 146.32421875,
      "height": 56.1640625,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a2",
      "roundness": {
        "type": 3
      },
      "seed": 1708182905,
      "version": 9,
      "versionNonce": 1101843575,
      "isDeleted": false,
      "boundElements": [
        {
          "id": "xiaTOYrCt-ki7eSvxdwhE",
          "type": "arrow"
        },
        {
          "id": "rDYndenSN55cLKtwvJzqE",
          "type": "arrow"
        },
        {
          "type": "text",
          "id": "3A_gOOGdES5JeBGH2uIl8"
        },
        {
          "id": "myOsATlniRGZRaIB1ESzv",
          "type": "arrow"
        },
        {
          "id": "gQJoTbRov8njaFO0BF2Mn",
          "type": "arrow"
        }
      ],
      "updated": 1795064137055,
      "link": null,
      "locked": false
    },
    {
      "id": "3A_gOOGdES5JeBGH2uIl8",
      "type": "text",
      "x": 1123.6069526672363,
      "y": 281.546875,
      "width": 48.540000915527344,
      "height": 25,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a2V",
      "roundness": null,
      "seed": 244109977,
      "version": 9,
      "versionNonce": 483086873,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064097789,
      "link": null,
      "locked": false,
      "text": "服务1",
      "fontSize": 20,
      "fontFamily": 5,
      "textAlign": "center",
      "verticalAlign": "middle",
      "containerId": "byQmUKN-ZA6k6BwukPF71",
      "originalText": "服务1",
      "autoResize": true,
      "lineHeight": 1.25
    },
    {
      "id": "xiaTOYrCt-ki7eSvxdwhE",
      "type": "arrow",
      "x": 980.71484375,
      "y": 294.046875,
      "width": 88,
      "height": 0,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a3",
      "roundness": null,
      "seed": 914858647,
      "version": 4,
      "versionNonce": 1538640121,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064044478,
      "link": null,
      "locked": false,
      "points": [
        [
          0,
          0
        ],
        [
          88,
          0
        ]
      ],
      "lastCommittedPoint": null,
      "startBinding": {
        "elementId": "x6w3SJXf2d8ZonsrnxezY",
        "fixedPoint": [
          1.0410048319495981,
          0.5001
        ],
        "focus": 0,
        "gap": 0
      },
      "endBinding": {
        "elementId": "byQmUKN-ZA6k6BwukPF71",
        "fixedPoint": [
          -0.041004831949598225,
          0.5001
        ],
        "focus": 0,
        "gap": 0
      },
      "startArrowhead": null,
      "endArrowhead": "arrow",
      "elbowed": true,
      "fixedSegments": null,
      "startIsSpecial": null,
      "endIsSpecial": null
    },
    {
      "id": "Qy6KSPxKaRWHorU3mzGsA",
      "type": "rectangle",
      "x": 1069.0625,
      "y": 131.40234375,
      "width": 146.32421875,
      "height": 56.1640625,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a6",
      "roundness": {
        "type": 3
      },
      "seed": 1296298937,
      "version": 16,
      "versionNonce": 782444727,
      "isDeleted": false,
      "boundElements": [
        {
          "id": "_6YAl-SJAwXKKy0Cmm6cT",
          "type": "text"
        },
        {
          "id": "myOsATlniRGZRaIB1ESzv",
          "type": "arrow"
        }
      ],
      "updated": 1795064121961,
      "link": null,
      "locked": false
    },
    {
      "id": "_6YAl-SJAwXKKy0Cmm6cT",
      "type": "text",
      "x": 1117.9546089172363,
      "y": 146.984375,
      "width": 48.540000915527344,
      "height": 25,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a6V",
      "roundness": null,
      "seed": 1675564185,
      "version": 25,
      "versionNonce": 559866967,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064114208,
      "link": null,
      "locked": false,
      "text": "数据1",
      "fontSize": 20,
      "fontFamily": 5,
      "textAlign": "center",
      "verticalAlign": "middle",
      "containerId": "Qy6KSPxKaRWHorU3mzGsA",
      "originalText": "数据1",
      "autoResize": true,
      "lineHeight": 1.25
    },
    {
      "id": "CoIGWzM5FuCtRBOlPXpQm",
      "type": "rectangle",
      "x": 1074.71484375,
      "y": 377.97265625,
      "width": 146.32421875,
      "height": 56.1640625,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a8",
      "roundness": {
        "type": 3
      },
      "seed": 1428263895,
      "version": 11,
      "versionNonce": 1350020663,
      "isDeleted": false,
      "boundElements": [
        {
          "type": "text",
          "id": "Sy7dmDGoBhw5NuF-_r2lT"
        },
        {
          "id": "gQJoTbRov8njaFO0BF2Mn",
          "type": "arrow"
        }
      ],
      "updated": 1795064137055,
      "link": null,
      "locked": false
    },
    {
      "id": "Sy7dmDGoBhw5NuF-_r2lT",
      "type": "text",
      "x": 1120.876953125,
      "y": 393.5546875,
      "width": 54,
      "height": 25,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "a8V",
      "roundness": null,
      "seed": 1088821177,
      "version": 14,
      "versionNonce": 1952437847,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064124326,
      "link": null,
      "locked": false,
      "text": "服务2",
      "fontSize": 20,
      "fontFamily": 5,
      "textAlign": "center",
      "verticalAlign": "middle",
      "containerId": "CoIGWzM5FuCtRBOlPXpQm",
      "originalText": "服务2",
      "autoResize": true,
      "lineHeight": 1.25
    },
    {
      "id": "7uqgWMjqwWswUxQa46eDM",
      "type": "rectangle",
      "x": 1285.32421875,
      "y": 126.60546875,
      "width": 146.32421875,
      "height": 56.1640625,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "aB",
      "roundness": {
        "type": 3
      },
      "seed": 459247001,
      "version": 28,
      "versionNonce": 1393377113,
      "isDeleted": false,
      "boundElements": [
        {
          "type": "text",
          "id": "ZnYPN9N68o0oFC_Q31Gqw"
        }
      ],
      "updated": 1795064146737,
      "link": null,
      "locked": false
    },
    {
      "id": "ZnYPN9N68o0oFC_Q31Gqw",
      "type": "text",
      "x": 1331.486328125,
      "y": 142.1875,
      "width": 54,
      "height": 25,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "aC",
      "roundness": null,
      "seed": 1466013817,
      "version": 41,
      "versionNonce": 1706945593,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064146737,
      "link": null,
      "locked": false,
      "text": "数据2",
      "fontSize": 20,
      "fontFamily": 5,
      "textAlign": "center",
      "verticalAlign": "middle",
      "containerId": "7uqgWMjqwWswUxQa46eDM",
      "originalText": "数据2",
      "autoResize": true,
      "lineHeight": 1.25
    },
    {
      "id": "myOsATlniRGZRaIB1ESzv",
      "type": "arrow",
      "x": 1135.37109375,
      "y": 187.2109375,
      "width": 8.3203125,
      "height": 71.5234375,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "aD",
      "roundness": {
        "type": 2
      },
      "seed": 1028257145,
      "version": 18,
      "versionNonce": 130742743,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064121961,
      "link": null,
      "locked": false,
      "points": [
        [
          0,
          0
        ],
        [
          8.3203125,
          71.5234375
        ]
      ],
      "lastCommittedPoint": null,
      "startBinding": {
        "elementId": "Qy6KSPxKaRWHorU3mzGsA",
        "focus": 0.13187347546110195,
        "gap": 1
      },
      "endBinding": {
        "elementId": "byQmUKN-ZA6k6BwukPF71",
        "focus": -0.0010159533553284494,
        "gap": 7.23046875
      },
      "startArrowhead": null,
      "endArrowhead": "arrow",
      "elbowed": false
    },
    {
      "id": "gQJoTbRov8njaFO0BF2Mn",
      "type": "arrow",
      "x": 1143.5,
      "y": 384.5,
      "width": 2.4453125,
      "height": 58.828125,
      "angle": 0,
      "strokeColor": "#1e1e1e",
      "backgroundColor": "transparent",
      "fillStyle": "solid",
      "strokeWidth": 2,
      "strokeStyle": "solid",
      "roughness": 1,
      "opacity": 100,
      "groupIds": [],
      "frameId": null,
      "index": "aE",
      "roundness": {
        "type": 2
      },
      "seed": 947086201,
      "version": 10,
      "versionNonce": 1475530583,
      "isDeleted": false,
      "boundElements": null,
      "updated": 1795064137055,
      "link": null,
      "locked": false,
      "points": [
        [
          0,
          0
        ],
        [
          2.4453125,
          -58.828125
        ]
      ],
      "lastCommittedPoint": null,
      "startBinding": {
        "elementId": "CoIGWzM5FuCtRBOlPXpQm",
        "focus": -0.07093987622785473,
        "gap": 6.52734375
      },
      "endBinding": {
        "elementId": "byQmUKN-ZA6k6BwukPF71",
        "focus": 0.008301993787246135,
        "gap": 3.54296875
      },
      "startArrowhead": null,
      "endArrowhead": "arrow",
      "elbowed": false
    }
  ],
  "appState": {
    "gridSize": 20,
    "gridStep": 5,
    "gridModeEnabled": false,
    "viewBackgroundColor": "#ffffff"
  },
  "files": {}
}
```

```drawio
<mxfile host="127.0.0.1">
  <diagram id="space" name="Page-1">
    <mxGraphModel dx="977" dy="620" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="850" pageHeight="1100" math="0" shadow="0">
      <root>
        <mxCell id="0" />
        <mxCell id="1" parent="0" />
        <mxCell id="EOUq8zyvooZddMKO1XT9-29" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-4" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;" target="EOUq8zyvooZddMKO1XT9-7">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-4" parent="1" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;" value="服务" vertex="1">
          <mxGeometry height="210" width="140" x="300" y="350" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-1" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="代码" vertex="1">
          <mxGeometry height="40" width="120" x="310" y="390" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-2" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="数据" vertex="1">
          <mxGeometry height="40" width="120" x="310" y="450" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-3" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="环境" vertex="1">
          <mxGeometry height="40" width="120" x="310" y="510" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-6" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-5" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0.5;entryY=0;entryDx=0;entryDy=0;" target="EOUq8zyvooZddMKO1XT9-4">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-5" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="流量" vertex="1">
          <mxGeometry height="40" width="140" x="300" y="250" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-7" parent="1" style="rounded=0;whiteSpace=wrap;html=1;verticalAlign=top;" value="迭代" vertex="1">
          <mxGeometry height="310" width="370" x="550" y="250" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-18" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-9" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0.5;entryY=0;entryDx=0;entryDy=0;" target="EOUq8zyvooZddMKO1XT9-12">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-9" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="需求-BRD" vertex="1">
          <mxGeometry height="40" width="120" x="640" y="300" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-15" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-12" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0;entryY=0.5;entryDx=0;entryDy=0;" target="EOUq8zyvooZddMKO1XT9-13">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-20" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-12" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;" target="EOUq8zyvooZddMKO1XT9-19">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-22" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-12" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0.5;entryY=0;entryDx=0;entryDy=0;" target="EOUq8zyvooZddMKO1XT9-14">
          <mxGeometry relative="1" as="geometry">
            <Array as="points">
              <mxPoint x="600" y="380" />
            </Array>
          </mxGeometry>
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-12" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="产品设计 - PRD" vertex="1">
          <mxGeometry height="40" width="120" x="640" y="360" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-26" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-13" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0.5;entryY=0;entryDx=0;entryDy=0;exitX=0.5;exitY=1;exitDx=0;exitDy=0;" target="EOUq8zyvooZddMKO1XT9-25">
          <mxGeometry relative="1" as="geometry">
            <Array as="points">
              <mxPoint x="850" y="480" />
              <mxPoint x="850" y="480" />
            </Array>
          </mxGeometry>
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-13" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="技术设计 - BRD" vertex="1">
          <mxGeometry height="40" width="120" x="790" y="360" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-14" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="功能测试" vertex="1">
          <mxGeometry height="40" width="80" x="560" y="510" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-21" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-19" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0.232;entryY=1.035;entryDx=0;entryDy=0;entryPerimeter=0;" target="EOUq8zyvooZddMKO1XT9-13">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-24" edge="1" parent="1" source="EOUq8zyvooZddMKO1XT9-19" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;entryX=0.5;entryY=0;entryDx=0;entryDy=0;" target="EOUq8zyvooZddMKO1XT9-23">
          <mxGeometry relative="1" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-19" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="UI 设计 - 设计稿" vertex="1">
          <mxGeometry height="40" width="120" x="640" y="430" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-23" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="UI测试" vertex="1">
          <mxGeometry height="40" width="80" x="660" y="510" as="geometry" />
        </mxCell>
        <mxCell id="EOUq8zyvooZddMKO1XT9-25" parent="1" style="rounded=0;whiteSpace=wrap;html=1;" value="性能测试" vertex="1">
          <mxGeometry height="40" width="80" x="810" y="510" as="geometry" />
        </mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>

```

# AG-UI：Agent 与用户界面的交互协议

AG-UI（Agent-User Interaction Protocol）是一套面向 AI Agent 与用户界面的开放交互协议，由 CopilotKit 团队发起，旨在标准化 Agent Runtime 与前端应用之间的双向通信。

它的核心不是定义 UI 应该如何设计，也不是提供一个 Agent 开发框架，而是解决一个基础性的架构问题：

**如何让不同技术框架、不同运行环境下的 AI Agent，以统一的方式与用户界面进行实时、双向、有状态的交互。**

如果将 AI Agent 的技术生态进行分层，MCP 解决 Agent 与工具及外部资源的连接问题，A2A 解决 Agent 与 Agent 的协作问题，而 AG-UI 则主要解决 Agent 与用户应用之间的交互问题。

截至 2026 年 11 月 24 日，AG-UI 官方仓库已经发布 **AG-UI 1.0**，具备稳定的协议规范、JSON Schema，以及 TypeScript、Python、.NET SDK，并声明与此前的 0.x 版本双向兼容。协议采用 MIT 开源许可证。

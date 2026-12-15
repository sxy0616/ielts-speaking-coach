# 雅思口语 AI 陪练 App — 规格说明（Spec）

- 选题方向：教育方向
- 平台：iOS（Xcode + SwiftUI + SwiftData）
- 运行环境约束：**仅模拟器**（无真机）
- 外部依赖：允许调用云端大模型 API
- 交付形态：单人独立完成的课程期末项目，需可演示闭环

---

## 1. 项目概述

一款面向雅思备考者的**口语自练 + 即时反馈**应用。用户对着手机回答雅思口语题，App 完成录音、转写、多维度评估，并给出**可执行的逐句改写建议**；重录同一道题后可对比两次表现。

核心不是"打分"，而是**把没有反馈的自我练习，变成每次都有明确改进项的练习**。

---

## 2. 用户与场景定位

### 2.1 目标用户

备考雅思的成人学习者（目标分 6.0–7.5），自学为主，口语是四科中最弱的一科。

### 2.2 核心痛点（1–2 个，只聚焦这两个）

| 痛点 | 具体表现 |
|---|---|
| **P1 — 没有反馈** | 一个人练口语，说完不知道自己说得对不对。找陪练贵、约外教周期长，AI 通用聊天工具又不会按雅思标准评价。 |
| **P2 — 不会改** | 即使知道自己"不够流利""词汇太简单"，也不知道下一句话具体该怎么换。缺少"你刚才这句可以说成 X"级别的指导。 |

> 明确不做第三个痛点。不要在 MVP 里塞"背单词""听力练习""AI 外教实时对话"。

### 2.3 核心价值主张

> 每次开口练习，都能拿到「三个维度的分数 + 三句可以直接背走的改写 + 一条下一题的追问」。

### 2.4 与同类产品的差异

- 不做题库刷题工具（痛点不在题量）
- 不做实时语音对话（模拟器环境、模型延迟、范围过大）
- 做**"练习 → 反馈 → 重录 → 进步"的短周期闭环**，强调可对比性

---

## 3. MVP 范围

### 3.1 包含（三个核心功能模块，不再增加）

| 模块 | 内容 |
|---|---|
| **M1 题库与计时练习** | Part 1/2/3 题卡，Part 2 提供 30 秒准备倒计时与 2 分钟答题计时 |
| **M2 录音 → 转写 → 三维评估** | 实时波形、语音转写、流利度/词汇/语法三维评分 + 逐句改写建议 + 示范答案朗读 |
| **M3 重录对比与进步沉淀** | 同一题多次作答的波形叠合对比、分数变化、高频错误标签汇总 |

### 3.2 明确不包含（Out of Scope）

- AR / ARKit（模拟器不支持）
- 摄像头 / 陀螺仪 / 加速度计等传感器采集（模拟器不支持）
- 实时语音对话（边说边回应）
- 音素级发音评测（需要专业音频模型，且无法在模拟器上可靠演示；不要对外宣称有）
- 账号体系、云端同步、社交排行、付费、多语言界面
- 教师端 / 班级管理

---

## 4. 功能规格

### M1 题库与计时练习

- 题库以本地 JSON 内置，不少于 30 道，按 Part 1/2/3 分组，每道题带 `topic`、`text`、`sampleAnswer`。
- 首页展示"今日建议练习"（按 Part 轮换）与题库入口。
- Part 2 进入练习后：30 秒准备倒计时 → 自动或手动开始录音 → 2 分钟计时，超时提醒但允许继续。

**验收标准**
- 选题后能进入练习页，倒计时与计时准确，返回上一页会正确停止录音并释放音频会话。

### M2 录音 → 转写 → 三维评估

流程：
1. 点击录音，**实时波形**随时间横向推进（约 60–120 个柱）。
2. 停止录音后进入评估态，展示步骤提示：转写中 → 评估中。
3. 转写完成，展示可折叠的转写全文。
4. 三维评分卡片：`流利度与连贯性`、`词汇资源`、`语法多样性与准确性`，各 0–9 分（0.5 档）+ 一句理由。
5. 逐句改写建议列表：每条含 `原句 / 改写 / 为什么更好`，最多 3 条。
6. "听示范答案"按钮，用 TTS 朗读该题的 `sampleAnswer`。
7. AI 追问一句，点击可直接进入对话题继续作答。

**客观指标（本地计算，不依赖模型）**
- 语速（词/分钟）
- 填充词计数（um / uh / er / you know / like）
- 长停顿次数（> 1.5 秒）
- 平均停顿时长

**验收标准**
- 一段 40 秒英文回答能生成上述全部结果；断网时能走降级路径（见 §8）。
- 同一段录音重复评估结果不应出现"维度缺失"或解析失败。

### M3 重录对比与进步沉淀

- 结果页提供"再练一次"，重录后展示：两次波形上下叠合、三维分数变化（含箭头与差值）。
- 报告页：累计练习次数、连续练习天数、三维分数趋势折线、高频错误标签（如"时态错误 ×7""连接词重复 ×5"）。

**验收标准**
- 同一题的第 2 次作答能正确关联到第 1 次并计算差值；趋势图至少能展示 5 条记录。

---

## 5. 页面与信息架构

```
TabView
├── 练习（Practice）
│   ├── 首页：今日建议 + 题库分组 + 最近记录
│   └── 练习详情（题目 → 准备倒计时 → 录音 → 评估中）
│       └── 评估结果（分数 / 改写建议 / 示范朗读 / 再练一次）
│           └── 对比视图（两次波形 + 分数差值）
├── 报告（Report）
│   ├── 趋势折线
│   ├── 高频错误标签
│   └── 历史记录列表 → 可进入单次结果
└── 设置（Settings）
    ├── 后端切换：云端 / 本地预置（演示降级用）
    ├── 语速与音色选择
    └── 清空数据
```

状态机（练习页）：

```
idle → preparing(30s) → recording → processing(transcribing → evaluating) → result
                    ↑                                                  │
                    └──────────────── 再练一次 ←──────────────────────┘
任何状态 → failed(reason) → 重试 / 走降级
```

---

## 6. 数据模型（SwiftData）

```swift
@Model final class PracticeSession {
    var id: UUID
    var questionID: String
    var part: Int              // 1 / 2 / 3
    var createdAt: Date
    var audioFileName: String  // 存 Documents 目录
    var durationSeconds: Double
    var transcript: String
    var attemptIndex: Int      // 同题第几次
    var source: String         // "cloud" / "mock"
}

@Model final class ScoreRecord {
    var sessionID: UUID
    var fluency: Double
    var lexical: Double
    var grammar: Double
    var fluencyReason: String
    var lexicalReason: String
    var grammarReason: String
}

@Model final class SuggestionItem {
    var sessionID: UUID
    var original: String
    var improved: String
    var reason: String
    var order: Int
}

@Model final class ErrorTag {
    var sessionID: UUID
    var name: String           // "时态错误" / "连接词重复"
}
```

- 音频文件不入库，只存文件名，文件放 `Documents/Recordings/`。
- 删除 Session 时级联删除关联记录并删除音频文件。

---

## 7. 架构与技术实现

### 7.1 分层

```
App
├── Presentation   SwiftUI 视图 + @Observable ViewModel（@MainActor）
├── Domain         用例：StartSession / FinishRecording / Evaluate / CompareAttempts
├── Service        协议层（全部可替换）
│   ├── AudioCapturing       录制 + 实时电平
│   ├── AudioPlaying         播放 / 叠合对比
│   ├── SpeechTranscribing   语音转写（含时间戳）
│   ├── LLMClient            结构化评估（流式 / 一次性）
│   └── SpeechSynthesizing   示范答案朗读
└── Data           SwiftData（ModelActor 后台写入）+ 题库 JSON + 本地文件
```

**所有 Service 都是 protocol**，实现有两个：真实实现与 `Mock*` 实现。这是演示可靠性的前提，不是可选优化。

### 7.2 关键实现要点

**录音（AudioCapturing）**
- `AVAudioSession` 配置 `.playAndRecord` + `.defaultToSpeaker`，录制前激活、结束后 `setActive(false)`。
- `AVAudioEngine` 的 `inputNode` 上 `installTap(bufferSize: 1024)`；在回调里同时做两件事：写入 `AVAudioFile`，计算 RMS 推给波形。
- 音频回调在实时线程，**不要在该线程碰 UI 或 SwiftData**：用 `AsyncStream<Float>` 把 RMS 桥接出去，在 `@MainActor` 侧消费。

**波形（e）**
- 将 RMS 序列降采样到约 120 个点后，用 SwiftUI `Canvas` 绘制（穿透到 Core Graphics）。不要每帧重排视图。
- 对比视图里两条波形共用同一时间轴（归一化到各自时长），静态绘制，不做动画。

**转写（SpeechTranscribing）**
- 首选 Apple `SFSpeechRecognizer`（`en-US`，`requiresOnDeviceRecognition = false`），并从 `SFTranscriptionSegment` 拿到区间做停顿分析。
- 备选实现走云端 STT，返回词级时间戳。
- 若拿不到时间戳：仅计算语速，停相关指标显示为 `—`，不要伪造。

**评估（LLMClient，b + d）**
- `URLSession.bytes(for:)` 读取流式响应，`AsyncThrowingStream<String, Error>` 向上暴露增量文本，UI 逐字展示"正在分析"的过程。
- 要求模型返回**严格 JSON**（`response_format: json_object` 类约束），`Decodable` 解析 + 一次重试 + 最终失败转 `Mock*`。
- `temperature` 取 0.2–0.3，系统提示中固定评分口径与分数档位，避免同一段音频分数漂移。
- 网络层与 ViewModel 之间用 `actor` 做请求去重与结果缓存（同 session 不重复计费）。

**并发（d）落点**
- 音频实时回调 → `AsyncStream` → `@MainActor` UI
- 网络流式读取 → `Task` + `AsyncThrowingStream`
- 持久化 → `@ModelActor` 后台写入，主线程只读
- 超时与取消 → `Task.checkCancellation()`，页面退出必须取消进行中的请求

**朗读（e）**
- `AVSpeechSynthesizer` + `en-GB` 音色朗读 `sampleAnswer`；播放时不打断录音状态机会话。

**SwiftData**
- 主线程 `ModelContext` 只做读取；写入统一走 `@ModelActor`。

### 7.3 Info.plist

- `NSMicrophoneUsageDescription`
- `NSSpeechRecognitionUsageDescription`

---

## 8. 课程技术要求达成映射

| 要求 | 是否采用 | 具体落点 |
|---|---|---|
| a ARKit | ✗ | 模拟器不支持，主动放弃 |
| **b AI 功能** | ✓ | 云端 LLM 结构化评估 + Apple Speech 转写 + 本地 `NLLanguageRecognizer`/启发式文本分析 |
| c 2 种以上传感器 | ✗ | 摄像头/陀螺仪在模拟器无数据，主动放弃（麦克风不作为"传感器项"申报，避免争议） |
| **d 网络 + 多线程** | ✓ | `URLSession.bytes` 流式请求、`async/await`、`AsyncThrowingStream`、`actor` 去重缓存、`@ModelActor` 后台持久化、实时音频线程桥接 |
| **e 图像/视频/音频** | ✓ | `AVAudioEngine` 采集、`AVAudioFile` 写盘、`AVAudioPlayer` 播放、`AVSpeechSynthesizer` 合成、`Canvas`/Core Graphics 波形绘制 |
| f 3+ WWDC 新特性 | 备选 | 不承诺。方向确定后自行在 developer.apple.com 核实当年新 API，只挑有 sample code 且能在模拟器跑的，作为第 4 项加分 |
| g visionOS | ✗ | 不采用 |

**结论：稳定达成 b、d、e 三项，满足"至少 3 项"。**

> 答辩时必须主动说明 a/c 的放弃原因（模拟器限制），把它讲成"基于运行环境的工程取舍"，不要让评委以为是不知情漏做。

---

## 9. AI 评估设计

### 9.1 评估口径（重要：不要越界宣称）

- 三维分数**不是雅思官方评分**，是用于**自我纵向对比**的参考值。UI 上必须有一行说明。
- 不评估发音，不给出"发音 6.0"这类结论。
- 分数使用 0.5 档位（`5.0 / 5.5 / 6.0 ...`），与雅思量表形式一致，但明确标注"参考分"。

### 9.2 输出契约

```json
{
  "dimensions": [
    { "key": "fluency", "band": 6.0, "reason": "句间停顿较长，连接词使用单一。" },
    { "key": "lexical", "band": 6.5, "reason": "能使用主题词，但缺少同义替换。" },
    { "key": "grammar", "band": 5.5, "reason": "过去时与现在完成时混用。" }
  ],
  "suggestions": [
    {
      "original": "I very like this place because it is beautiful.",
      "improved": "I'm really into this place — the scenery is stunning.",
      "reason": "very 不能直接修饰动词；把 beautiful 换成更具体的 stunning 提升词汇分。"
    }
  ],
  "errorTags": ["时态错误", "副词位置错误"],
  "followUpQuestion": "What changes would you like to see in that place?"
}
```

约束：
- `dimensions` 必须恰好 3 项且 `key` 固定
- `suggestions` 1–3 条，`original` 必须来自转写文本（防止模型编造用户没说过的话）
- 解析后校验：`original` 不是转写子串则丢弃该条
- 校验失败 → 重试 1 次 → 仍失败 → 降级

### 9.3 提示词要点

- 角色：雅思口语考官视角，但只做学习反馈
- 输入：题目 + 转写文本 + 客观指标（语速/填充词/停顿）
- 明确要求：理由引用用户原句片段；改写保持用户原意、不加新信息；语言用中文说明、英文改写
- 禁止：编造用户未说过的内容、给出"官方分数"表述

---

## 10. 降级与异常策略

| 场景 | 处理 |
|---|---|
| 无网络 / API 失败 | 提示一次，提供"使用示例结果"按钮，切 `Mock*` 后端，`source = "mock"` 并在结果页角标标注 |
| 转写失败 | 保留录音，允许"仅回放"，不出分数 |
| 模型 JSON 解析失败 | 自动重试 1 次；仍失败走 mock |
| 麦克风权限拒绝 | 引导去设置，禁用录音按钮 |
| 录音中途来电/切后台 | 停止录音，保存已录部分 |
| 演示现场断网 | 设置页开关直接切 mock，全链路仍可跑 |

**Mock 后端要求**：预置 3 组完整的「音频 + 转写 + 评估结果」，切换后与真实链路走完全相同的 UI 流程。这是必须实现的模块，不是临时补丁。

---

## 11. 演示脚本（约 3 分钟）

| 时间 | 内容 | 证明什么 |
|---|---|---|
| 0:00–0:25 | 首页，一屏说清用户与痛点：练了很多次但不知道有没有进步 | 场景定位（对应任务 1） |
| 0:25–1:20 | 选 Part 2 题卡 → 30 秒准备 → 录音，波形实时跳动 | 音频采集（e） |
| 1:20–2:00 | 转写全文 → 三维分数 → 逐句改写 → 听示范答案 | AI 评估（b）、流式响应（d） |
| 2:00–2:40 | 再练一次 → 波形叠合 + 分数差值 | 进步闭环，差异化所在 |
| 2:40–3:00 | 报告页：趋势折线 + 高频错误标签 | 长期价值 |

**备用路径**：若现场网络异常，开场前就在设置页切到 mock 后端，全流程不中断；讲解时说"这是为演示准备的离线模式，真实链路架构一致"。

---

## 12. 风险与对策

| 风险 | 影响 | 对策 |
|---|---|---|
| 转写依赖网络，现场不稳定 | 演示中断 | mock 后端 + 预置音频，全链路可离线跑 |
| 评分波动大，被质疑"不准" | 说服力下降 | 固定 temperature 与评分口径；UI 声明"参考分仅用于纵向对比"；演示重点放在**改写建议**而非分数 |
| 模拟器麦克风权限/音频会话异常 | 录不到音 | 首次运行即验证；`AVAudioSession` 配置写入单点封装；准备预置音频兜底 |
| 波形绘制导致卡顿 | 演示掉帧 | RMS 降采样到 120 点 + `Canvas` 静态绘制 |
| 范围膨胀 | 做不完 | 严格按 §3.2 的 Out of Scope 执行，任何新增功能记入"后续"而非本期 |
| 模型产出编造用户没说过的话 | 答辩被质疑 | 解析期校验 `original` 必须在转写文本中 |

---

## 13. 实施阶段（不含时间估算）

**阶段 1：骨架与音频通路**
- Xcode 工程、SwiftUI 导航结构、SwiftData 模型
- `AVAudioSession` + `AVAudioEngine` 录制到文件 + 实时 RMS 波形
- 验收：模拟器上录一段 30 秒音频，波形正确、文件可回放

**阶段 2：转写与客观指标**
- `SpeechTranscribing` 协议 + Apple Speech 实现 + 时间戳解析
- 语速 / 填充词 / 停顿统计
- 验收：能输出转写全文与四项客观指标

**阶段 3：评估链路**
- `LLMClient` 流式请求、JSON 契约、校验、重试
- 结果页完整 UI（分数、改写、朗读）
- 验收：真实请求跑通，且断网可自动降级

**阶段 4：对比与报告**
- 重录关联、波形叠合、分数差值
- 报告页趋势与错误标签
- 验收：同题两次作答能正确对比

**阶段 5：稳定性与演示打磨**
- mock 后端完整化、权限与中断处理、取消与内存
- 演示脚本彩排两遍（含断网路径）
- 验收：连续两次完整演示流程无阻断

---

## 14. 交付物清单（对应课程任务）

1. **用户与场景定位**：§2（细分人群 + P1/P2 两个痛点）
2. **MVP 设计**：§3（核心价值 + 三个功能模块）+ §7（技术实现思路）
3. **关键功能演示**：§11 演示脚本 + 可运行的模拟器工程
4. **技术要求说明**：§8 达成映射表（含 a/c/g 的放弃理由）

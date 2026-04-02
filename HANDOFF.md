# 项目交接文档

> 生成时间：2026-04-01 23:45
> 项目：SUchannel（SketchUp 渲染通道插件）

## 项目概述

SketchUp Ruby 插件，用于创建和导出渲染通道（ColorLine / Color by Layer / Line / Normal / Zdepth），含语义图层标准系统，服务于建筑可视化后期合成。近期新增了 AI Studio 模块（`rnd_ai_studio.html`），通过 Gemini API 实现参考图风格分析和图片生成。

## 当前进度总结

- 插件核心功能（三步流程 UI：生成标签 → 生成通道 → 导出通道）已完成
- AI Studio 模块已实现：参考图识别（分析材质/色彩/光照）+ 图片生成
- 模型选择已优化，识别和生图分离使用不同模型
- 最新 `.rbz` 安装包已打包

## 本轮工作内容

### 1. AI Studio 模型分离（`rnd_ai_studio.html`）

**问题**：原代码中参考图识别和图片生成共用同一个 `settings.model`，且使用的模型 ID 不合理（`gemini-3-pro-image-preview` 是图片生成模型，用于纯图片理解是浪费）。

**修改**：
- **参考图识别**（`generateTagPrompts()` 函数，约第506行）：改为固定使用 `gemini-3-flash-preview`，不跟随 `settings.model`。新增局部变量 `analyzeModel`（约第553行）
- **图片生成**（`doGenerate()` 函数，约第675行）：继续使用 `settings.model`，下拉选项改为：
  - 默认：`gemini-3.1-flash-image-preview`（Gemini 3.1 Flash）
  - 备选：`gemini-3-pro-image-preview`（Gemini 3 Pro）
- JS 默认值 `settings.model` 改为 `'gemini-3.1-flash-image-preview'`（约第237行）

### 2. 视觉标签字数限制解除（`rnd_ai_studio.html`）

**问题**：视觉标签（光照/氛围/质感描述）被限制在30字以内，包括提示词限制、JS substring 截断、HTML input maxlength 三重限制。

**修改**：
- 提示词（约第548行）：`视觉prompt不超过30字` → `视觉prompt不限字数`
- JS 赋值（约第574行）：`r.prompt.substring(0, 30)` → `r.prompt`
- HTML 输入框（约第460行）：去掉 `maxlength="30"` 属性

### 3. 重新打包

每次修改后都重新打包为 `RND_Suchannels_v2.0.0.rbz`（64 KB）。

## 未完成 / 待处理

- [ ] 验证 `gemini-3-flash-preview` 模型 ID 是否在 Gemini API 中实际可用（建议调用 `models.list` 端点确认）
- [ ] 验证 `gemini-3.1-flash-image-preview` 模型 ID 是否可用
- [ ] Git 提交本轮所有变更（当前均为未暂存状态）
- [ ] `rnd_ai_studio.html` 和 `rnd_ai_studio.css` 为新增文件，尚未加入 git 跟踪

## 已知问题

- Gemini 模型存在严重的自我认知幻觉：用 `gemini-3.1-pro-preview` 询问模型列表时，它声称自己是 `gemini-1.5-pro`，并否认 Gemini 3.x 的存在。因此不能依赖 LLM 回答来判断模型 ID 是否有效，必须通过 API 端点实际验证。

## 下一步建议

1. 用 API Key 调用 `https://generativelanguage.googleapis.com/v1beta/models?key=YOUR_KEY` 确认三个模型 ID 是否都存在且可用
2. 在 SketchUp 中实际测试参考图识别功能（使用 `gemini-3-flash-preview`）和图片生成功能（使用 `gemini-3.1-flash-image-preview`）
3. 确认功能正常后提交 git

## 关键文件索引

| 文件 | 职责 |
|------|------|
| `store_icons_v1.0.2/RND_Suchannels/rnd_ai_studio.html` | AI Studio 模块 UI + 逻辑（参考图识别 + 图片生成） |
| `store_icons_v1.0.2/RND_Suchannels/css/rnd_ai_studio.css` | AI Studio 样式 |
| `store_icons_v1.0.2/RND_Suchannels/RND_Suchannels_loader.rb` | 通道创建 + 导出核心逻辑 |
| `store_icons_v1.0.2/RND_Suchannels/rnd_suchannels.html` | 主 UI（标签/通道/导出三步流程） |
| `RND_Suchannels_v2.0.0.rbz` | 最新插件安装包 |
| `CLAUDE.md` | 项目说明和架构约定 |

## 注意事项

- Gemini API 的 `-image-preview` 后缀模型用于图片生成，普通多模态模型即可做图片理解，不要混用
- 打包命令见 `.claude/skills/pack` 技能，或直接在 `store_icons_v1.0.2/` 下压缩 `RND_Suchannels.rb` + `RND_Suchannels/` 目录
- Python 命令需加 `PYTHONIOENCODING=utf-8` 前缀避免中文乱码

# PROJECT.md - RND Suchannels 完整架构文档

## 项目概述

**RND Suchannels** 是一个 SketchUp 插件，用于在 SketchUp 中创建和导出多种渲染通道（Render Channels），服务于建筑可视化和后期合成工作流。

- **类型**：SketchUp Ruby 插件（.rbz）
- **版本**：v2.0.0
- **开发者**：Renderiza Studio
- **起始年份**：2013

---

## 目录结构

```
d:/201rending/suchannel/
├── RND_Suchannels_v2.0.0.rbz          # 插件安装包（ZIP 格式）
├── layer-system/                        # 语义图层标准系统
│   ├── create_tags.rb                   # SketchUp Ruby 控制台脚本
│   └── layer_config.json                # 语义标签配置
├── store_icons_v1.0.2/                  # 源码目录
│   ├── RND_Suchannels.rb               # 插件入口
│   └── RND_Suchannels/
│       ├── RND_Suchannels_menus.rb     # 菜单和工具栏
│       ├── RND_Suchannels_loader.rb    # 核心逻辑（通道创建 + 导出）
│       ├── RND_Suchannels_exporter.rb  # 旧版独立导出器（已合并入 loader）
│       ├── rnd_suchannels.html         # 统一 UI（三步流程）
│       ├── rnd_export.html             # 旧版导出 UI（已弃用）
│       ├── css/rnd_suchannels.css      # 样式表
│       ├── img/                         # 工具栏图标（16px/24px）
│       ├── Images/menu.png             # 菜单背景
│       └── SuchannelsFiles/            # 渲染风格文件
│           ├── Color by Layer Style.style   # 图层着色（无边线）
│           ├── ColorLine Style.style        # 图层着色 + 边线
│           ├── Line Style.style             # 纯线稿
│           └── Zdepth Style.style           # 深度图
├── _extracted/                          # rbz 提取的旧版副本（含全部 9 个 .style）
└── 源文件（未修改版）.zip               # 原始备份
```

---

## 技术栈

| 技术 | 用途 | 说明 |
|-----|------|------|
| Ruby | 插件逻辑 | SketchUp 内置 Ruby 解释器 |
| SketchUp API | 3D 模型操作 | UI::HtmlDialog（SketchUp 2017+） |
| HTML/CSS/JS | UI 界面 | 嵌入式对话框 |
| JSON | 数据通信 | UI → Ruby 回调参数 |
| ZIP (.rbz) | 插件打包 | SketchUp 标准插件格式 |
| .style (ZIP) | 渲染预设 | 内含 document.xml 定义渲染参数 |

---

## 核心模块

### 1. 插件入口 - `RND_Suchannels.rb`（51 行）

注册 SketchUp 扩展，定义插件元信息，通过 `Sketchup.register_extension` 注册自动加载。

### 2. 菜单管理 - `RND_Suchannels_menus.rb`（~90 行）

- 在 `Plugins > Renderiza Tools` 下注册菜单项
- 创建工具栏按钮（[SU]Ch 和 [SU]Exporter）
- 绑定命令到 `Suchannels` 和 `Suexporter` 类

### 3. 核心引擎 - `RND_Suchannels_loader.rb`（~645 行）

核心类 `Suchannels`，整合通道创建、语义标签、图像导出三大功能。

#### 渲染通道

| 通道 | 功能 | 实现方式 |
|-----|------|---------|
| **ColorLine** | 图层着色 + 边线（默认通道） | 加载 ColorLine Style.style |
| Color by Layer | 按图层着色，无边线 | 加载 Color by Layer Style.style |
| Line | 纯线稿 | 加载 Line Style.style |
| Normal | 法线贴图 | 计算面的世界坐标法向量，编码为 RGB |
| Zdepth | 深度图 | 利用雾化效果，自动计算距离范围 |

#### 关键方法

- `initialize()` — 创建 HtmlDialog，注册 3 个回调（do_create / create_tags / do_export），每次打开重建 dialog 避免残留
- `do_create(json_str)` — 解析 UI 参数，按选择创建渲染通道场景页
- `create_semantic_tags(json_str)` — 按 A/B/C 分类创建语义标签
- `do_export(json_str)` — 切换到 ColorLine 场景，延迟 1 秒后导出 PNG + ai_prompt.txt
- `apply_normal_color_to_faces(model)` — 世界坐标法向量 → 相机空间 → RGB 编码
- `collect_faces_with_transform(entities, transform)` — 递归遍历面，维护变换矩阵
- `export_prompt_map(model)` — 生成 ai_prompt.txt（标签颜色映射）

#### Dialog 生命周期

- 每次打开先关闭旧 dialog 再重建（避免插件重装后回调失效）
- 用 `suchannels_ref = self` 显式绑定回调实例
- `set_on_closed` 将 `@@suchannels_dlg` 置 nil

#### Normal 预览定时器

- 插件加载时启动 0.5s 轮询定时器
- 检测当前场景页是否为 "Normal"
- 自动切换法线着色预览，离开时恢复原材质

### 4. 旧版导出器 - `RND_Suchannels_exporter.rb`（175 行）

类 `Suexporter`，功能已合并入 loader.rb 的 `do_export`。保留文件供菜单中 [SU]Exporter 入口使用，支持多格式、多场景导出。

### 5. 语义图层系统 - `layer-system/`

| 分类 | 代号 | 标签示例 |
|-----|------|---------|
| A 建筑结构 | base | A墙面、A地面、A顶面、A门窗 |
| B 室内设计 | interior | B楼梯、B家具、B橱柜、B窗帘 |
| C 景观设计 | landscape | C铺装硬景、C水体、C地形、C园路、C构筑物、C乔木、C花卉 |

每个标签定义了名称和 RGB 颜色值，用于 Color by Layer / ColorLine 通道的标准化着色。

---

## UI 设计

### 统一对话框 - `rnd_suchannels.html`

三步操作流程，集成在一个 180×340 的 HtmlDialog 中：

```
┌─────────────────┐
│ ☑ A 建筑        │
│ ☐ B 室内        │
│ ☐ C 景观        │
│ [STEP1 生成标签] │
│─────────────────│
│ ☑ ColorLine     │
│ ▶ 更多通道      │  ← 折叠区（Color by Layer / Line / Normal / Zdepth）
│ [STEP2 生成通道] │
│─────────────────│
│ [STEP3 导出通道] │
└─────────────────┘
```

- ColorLine 默认勾选，其余通道折叠隐藏且默认不勾选
- STEP3 默认只导出 ColorLine 场景的 PNG

### HTML ↔ Ruby 回调

| 回调名称 | 触发 | 处理 |
|---------|------|------|
| `do_create` | STEP2 按钮 | 解析 JSON，创建选中的通道场景页 |
| `create_tags` | STEP1 按钮 | 按选择的分类创建语义标签 |
| `do_export` | STEP3 按钮 | 切到 ColorLine 场景，延迟导出 PNG |

---

## Style 文件格式

`.style` 文件本质是 ZIP 压缩包，内含：

```
├── doc_thumbnail.png       # 缩略图
├── document.xml            # 渲染参数定义
├── documentProperties.xml  # 文档属性
└── references.xml          # 引用
```

`document.xml` 中的关键 ID：

| ID | 含义 | 示例值 |
|----|------|--------|
| 1000 | DrawEdges | 0=关, 1=开 |
| 1001 | DrawBackEdges | 0=关 |
| 1014 | EdgeColor | -16777216 (黑色) |
| 1015 | EdgeColorMode | 0=全部相同 |

ColorLine Style 是从 Color by Layer Style 复制而来，仅将 id=1000（DrawEdges）从 0 改为 1。

---

## 导出流程

1. 查找 "ColorLine" 场景页
2. `pages.selected_page = target` 切换场景
3. `UI.start_timer(1.0, false)` 延迟 1 秒等待渲染完成
4. `view.invalidate` 强制刷新视口
5. `view.write_image` 导出 PNG（视口尺寸、抗锯齿、无透明）
6. `export_prompt_map` 生成 ai_prompt.txt（"ColorLine说明" + 颜色映射）
7. 弹窗提示完成，打开导出目录

---

## 版本历史

| 版本 | 日期 | 主要变更 |
|-----|------|---------|
| v1.0.0 | 2013-06-23 | 初始发布 |
| v1.0.1 | 2013-06-29 | 支持全部场景导出 |
| v1.0.2 | 2013-07-05 | 支持单个场景导出、默认场景 |
| v2.0.0 | 2026-03-19 | 升级 HtmlDialog、移除轮询、纯黑白 Zdepth、新增语义标签系统 |
| v2.0.0+ | 2026-03-29 | 新增 ColorLine 通道、导出合并入主界面、三步流程 UI、ColorLine Style.style |

---

## 开发注意事项

1. **SketchUp 版本兼容**：v2.0.0 使用 `UI::HtmlDialog`（需 SketchUp 2017+）
2. **Style 文件修改**：不能通过 `styles.update_selected_style` 可靠修改已加载的 style，需直接编辑 .style ZIP 中的 document.xml
3. **Dialog 生命周期**：每次打开必须重建 dialog，否则插件重装后回调会失效
4. **导出时序**：场景切换后必须延迟（`UI.start_timer`）等待渲染完成，否则导出白图
5. **Normal Map 精度**：使用 `collect_faces_with_transform` 维护完整变换矩阵，嵌套组件法线才准确
6. **打包命令**：`/打包` 将 store_icons_v1.0.2/ 压缩为 RND_Suchannels_v2.0.0.rbz

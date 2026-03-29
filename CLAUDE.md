# SUchannel

SketchUp Ruby 插件，创建和导出渲染通道（ColorLine / Color by Layer / Line / Normal / Zdepth），含语义图层标准系统，服务于建筑可视化后期合成。

## 文件结构

- `RND_Suchannels_v2.0.0.rbz` - 最新插件安装包
- `store_icons_v1.0.2/RND_Suchannels.rb` - 插件入口，注册扩展
- `store_icons_v1.0.2/RND_Suchannels/RND_Suchannels_menus.rb` - 菜单和工具栏注册
- `store_icons_v1.0.2/RND_Suchannels/RND_Suchannels_loader.rb` - 通道创建 + 导出核心逻辑（~645 行）
- `store_icons_v1.0.2/RND_Suchannels/RND_Suchannels_exporter.rb` - 旧版独立导出器（已合并入 loader）
- `store_icons_v1.0.2/RND_Suchannels/rnd_suchannels.html` - 统一 UI（标签/通道/导出三步流程）
- `store_icons_v1.0.2/RND_Suchannels/rnd_export.html` - 旧版导出 UI（已弃用）
- `store_icons_v1.0.2/RND_Suchannels/SuchannelsFiles/` - 4 个 .style 渲染风格文件
- `layer-system/layer_config.json` - 语义标签配置（A 建筑/B 室内/C 景观）
- `layer-system/create_tags.rb` - 在 SketchUp 中创建语义标签的脚本

## 架构

用户通过 HtmlDialog 三步操作：STEP1 生成标签 → STEP2 生成通道 → STEP3 导出通道。JS 回调传 JSON 到 Ruby → 操作 SketchUp 模型（Pages/Styles/RenderingOptions）→ 导出 PNG + ai_prompt.txt。

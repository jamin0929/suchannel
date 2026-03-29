# ============================================================
#  SUchannel 语义图层标准 v1.0
#  用法：SketchUp → 窗口 → Ruby控制台 → 粘贴全部代码 → 回车
# ============================================================

module SUchannel_LayerSystem

  def self.create_tag(model, name, r, g, b)
    manager = model.layers  # 兼容旧版，新版也可用 model.tags
    tag = manager.add(name)
    tag.color = Sketchup::Color.new(r, g, b)
    tag
  end

  def self.run(scope = :all)
    model = Sketchup.active_model
    model.start_operation("创建语义图层", true)

    # ── A 建筑结构层 ──
    base = [
      ["A墙面",   168, 168, 168],
      ["A地面",   128, 128, 128],
      ["A顶面",   200, 200, 200],
      ["A门窗",   100, 149, 237],
    ]

    # ── B 室内设计层 ──
    interior = [
      ["B楼梯",   144, 144, 144],
      ["B家具",   160,  82,  45],
      ["B橱柜",   139,  90,  43],
      ["B窗帘",   186,  85, 211],
    ]

    # ── C 景观设计层 ──
    landscape = [
      ["C铺装硬景", 188, 143, 143],
      ["C水体",       0, 191, 255],
      ["C地形",     154, 205,  50],
      ["C园路",     210, 180, 140],
      ["C构筑物",   112, 128, 144],
      ["C乔木",      34, 139,  34],
      ["C花卉",     255, 105, 180],
    ]

    # 根据 scope 决定加载哪些
    tags_to_create = base.dup
    case scope
    when :all
      tags_to_create += interior + landscape
    when :interior
      tags_to_create += interior
    when :landscape
      tags_to_create += landscape
    when :base
      # 只加载基础层
    end

    count = 0
    tags_to_create.each do |name, r, g, b|
      # 跳过已存在的同名标签
      existing = model.layers[name]
      if existing
        existing.color = Sketchup::Color.new(r, g, b)  # 更新颜色
      else
        create_tag(model, name, r, g, b)
      end
      count += 1
    end

    model.commit_operation
    puts "✅ 完成！共创建/更新 #{count} 个语义标签（scope: #{scope}）"
  end

end

# ============================================================
#  直接运行 — 默认加载全部图层
#  如只需要部分，改为：
#    SUchannel_LayerSystem.run(:base)       # 仅基础
#    SUchannel_LayerSystem.run(:interior)   # 基础 + 室内
#    SUchannel_LayerSystem.run(:landscape)  # 基础 + 景观
# ============================================================
SUchannel_LayerSystem.run(:all)

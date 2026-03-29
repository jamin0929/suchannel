=begin

(c) RENDERIZA 2013

THIS SOFTWARE IS PROVIDED "AS IS" AND WITHOUT ANY EXPRESS OR IMPLIED WARRANTIES,
INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
FOR A PARTICULAR PURPOSE.

== Information
Author:: Renderiza
Name:: [SU]Ch
Version:: 2.0.0
SU Version:: 2017+
Date:: 2026/3/19
Description:: Create Rendering Channels for compositing.
History::
1.0.0:: 6/23/2013
	* Original release.
1.0.1:: 6/29/2013
	* Exporter for all scenes
1.0.2:: 7/5/2013
	* Export single scene
	* Default scene
2.0.0:: 2026/3/19
	* Upgrade WebDialog to HtmlDialog
	* Remove polling, use event-driven callbacks
	* Force pure black/white for Zdepth
	* Disable edges for Color by Layer
=end

require 'json'

module RND_Extensions

	module RND_Suchannels

		class Suchannels

			@@path = File.dirname(__FILE__)
			@@rnd_suchannels = "rnd_suchannels.html"
			@@suchannels_files = File.join(@@path, '/SuchannelsFiles/')
			@@suchannels_dlg = nil
			@@normal_preview_active = false
			@@saved_face_materials = nil
			@@normal_timer_id = nil

			def initialize()

				@such_1_file = File.join(@@path, @@rnd_suchannels)

				if (!@such_1_file) then
					UI.messagebox("Cannot find file '#{@@rnd_suchannels}' in folder '#{@@path}'")
					return
				end

				if @@suchannels_dlg
					@@suchannels_dlg.close rescue nil
					@@suchannels_dlg = nil
				end

				@@suchannels_dlg = UI::HtmlDialog.new(
					{
						:dialog_title => "[SU]Ch",
						:preferences_key => "RND_Suchannels",
						:width => 180,
						:height => 340,
						:style => UI::HtmlDialog::STYLE_DIALOG
					}
				)

				suchannels_ref = self

				@@suchannels_dlg.add_action_callback("do_create") do |action_context, json_str|
					suchannels_ref.do_create(json_str)
				end

				@@suchannels_dlg.add_action_callback("create_tags") do |action_context, json_str|
					suchannels_ref.create_semantic_tags(json_str)
				end

				@@suchannels_dlg.add_action_callback("do_export") do |action_context, json_str|
					suchannels_ref.do_export(json_str)
				end

				@@suchannels_dlg.set_on_closed do
					@@suchannels_dlg = nil
				end

				@@suchannels_dlg.set_file(@such_1_file)
				@@suchannels_dlg.show

			end #def



			def create_semantic_tags(json_str)
				params = JSON.parse(json_str)
				model = Sketchup.active_model
				model.start_operation("创建语义标签", true)

				# A 建筑结构层
				tag_a = [
					["A墙面",   168, 168, 168],
					["A地面",   128, 128, 128],
					["A顶面",   200, 200, 200],
					["A门窗",   100, 149, 237],
				]

				# B 室内设计层
				tag_b = [
					["B楼梯",   144, 144, 144],
					["B家具",   160,  82,  45],
					["B橱柜",   139,  90,  43],
					["B窗帘",   186,  85, 211],
				]

				# C 景观设计层
				tag_c = [
					["C铺装硬景", 188, 143, 143],
					["C水体",       0, 191, 255],
					["C地形",     154, 205,  50],
					["C园路",     210, 180, 140],
					["C构筑物",   112, 128, 144],
					["C乔木",      34, 139,  34],
					["C花卉",     255, 105, 180],
				]

				tags_to_create = []
				tags_to_create += tag_a if params['tag_a']
				tags_to_create += tag_b if params['tag_b']
				tags_to_create += tag_c if params['tag_c']

				count = 0
				tags_to_create.each do |name, r, g, b|
					existing = model.layers[name]
					if existing
						existing.color = Sketchup::Color.new(r, g, b)
					else
						tag = model.layers.add(name)
						tag.color = Sketchup::Color.new(r, g, b)
					end
					count += 1
				end

				model.commit_operation
				UI.messagebox("完成！共创建/更新 #{count} 个语义标签")
			end


			def do_create(json_str)

				params = JSON.parse(json_str)
				model = Sketchup.active_model
				pages = model.pages

				########################################
				###Default##############################
				########################################
				if pages.count == 0
					pages.add("Default")
					selpage = pages.selected_page
					selpage.update
				end

				########################################
				###Color by Layer#######################
				########################################
				if params['colorbylayer'] == true
					###Shadow Settings###
					model.shadow_info['DisplayShadows'] = false
					model.shadow_info['UseSunForAllShading'] = true
					model.shadow_info['Light'] = 0
					model.shadow_info['Dark'] = 100

					###Rendering Settings###
					model.rendering_options['DisplayFog'] = false
					model.rendering_options['DrawEdges'] = false
					model.rendering_options['DrawProfileEdges'] = false

					###Add Page###
					pages.add("Color by Layer")
					styles = model.styles
					colorbylayer_style = File.join(@@suchannels_files, 'Color by Layer Style.style')
					styles.add_style colorbylayer_style, true

					###Update###
					selpage = pages.selected_page
					selpage.update
				end

				########################################
				###ColorLine############################
				########################################
				if params['colorline'] == true
					###Shadow Settings###
					model.shadow_info['DisplayShadows'] = false
					model.shadow_info['UseSunForAllShading'] = true
					model.shadow_info['Light'] = 0
					model.shadow_info['Dark'] = 100

					###Rendering Settings###
					model.rendering_options['DisplayFog'] = false

					###Add Page & Load ColorLine Style###
					pages.add("ColorLine")
					styles = model.styles
					colorline_style = File.join(@@suchannels_files, 'ColorLine Style.style')
					styles.add_style colorline_style, true

					###Update###
					selpage = pages.selected_page
					selpage.update
				end

				########################################
				###Line#################################
				########################################
				if params['line'] == true
					###Shadow Settings###
					model.shadow_info['DisplayShadows'] = false
					model.shadow_info['UseSunForAllShading'] = true
					model.shadow_info['Light'] = 0
					model.shadow_info['Dark'] = 100

					###Rendering Settings###
					model.rendering_options['DisplayFog'] = false

					###Add Page###
					pages.add("Line")
					styles = model.styles
					line_style = File.join(@@suchannels_files, 'Line Style.style')
					styles.add_style line_style, true

					###Update###
					selpage = pages.selected_page
					selpage.update
				end

				########################################
				###Normal###############################
				########################################
				if params['normal'] == true

					###Create Scene Page###
					model.shadow_info['DisplayShadows'] = false
					model.shadow_info['UseSunForAllShading'] = true
					model.shadow_info['Light'] = 0
					model.shadow_info['Dark'] = 100

					model.rendering_options['DisplayFog'] = false
					model.rendering_options['DrawEdges'] = false
					model.rendering_options['DrawProfileEdges'] = false
					model.rendering_options['RenderMode'] = 2
					model.rendering_options['DisplayColorByLayer'] = false

					pages.add("Normal")
					selpage = pages.selected_page
					selpage.update

					###Initial export (with make_unique for accuracy)###
					model.start_operation("Normal Map Export", true)

					make_all_unique(model.entities)
					apply_normal_color_to_faces(model)

					view = model.active_view
					if model.path != ""
						folder = File.dirname(model.path)
						file = model.title + "_Normal.png"
						path = File.join(folder, file).tr("\\", "/")
					else
						path = UI.savepanel("Save Normal Map", "", "Normal.png")
					end

					if path
						keys = {
							:filename => path,
							:width => view.vpwidth,
							:height => view.vpheight,
							:antialias => true,
							:compression => 0.9,
							:transparent => false
						}
						view.write_image(keys)
						UI.messagebox("Normal map exported to:\n#{path}")
					end

					model.abort_operation
				end

				########################################
				###Zdepth###############################
				########################################
				if params['zdepth'] == true
					###Shadow Settings###
					model.shadow_info['DisplayShadows'] = false
					model.shadow_info['UseSunForAllShading'] = true
					model.shadow_info['Light'] = 0
					model.shadow_info['Dark'] = 100

					###Force pure black/white depth map###
					model.rendering_options['BackgroundColor'] = Sketchup::Color.new(0, 0, 0)
					model.rendering_options['DrawEdges'] = false
					model.rendering_options['DrawProfileEdges'] = false
					model.rendering_options['FaceFrontColor'] = Sketchup::Color.new(255, 255, 255)
					model.rendering_options['FaceBackColor'] = Sketchup::Color.new(255, 255, 255)

					###Fog Settings###
					model.rendering_options['DisplayFog'] = true
					model.rendering_options['FogColor'] = Sketchup::Color.new(0, 0, 0)
					model.rendering_options['FogUseBkColor'] = false

					###Fog Distance Calculation###
					eye = model.active_view.camera.eye
					cam_dir = model.active_view.camera.direction
					view = model.active_view
					vw = view.vpwidth
					vh = view.vpheight

					projected = []
					model.active_entities.each do |ent|
						next unless ent.visible?
						next unless ent.respond_to?(:bounds)
						next unless ent.layer.visible?
						ebb = ent.bounds
						(0..7).each do |i|
							pt = ebb.corner(i)
							sp = view.screen_coords(pt)
							next if sp.x < 0 || sp.x > vw || sp.y < 0 || sp.y > vh
							vec = pt - eye
							dot = vec.x * cam_dir.x + vec.y * cam_dir.y + vec.z * cam_dir.z
							projected << dot if dot > 0
						end
					end

					if projected.empty?
						bb = model.bounds
						corners = (0..7).map { |i| bb.corner(i) }
						projected = corners.map { |c|
							vec = c - eye
							vec.x * cam_dir.x + vec.y * cam_dir.y + vec.z * cam_dir.z
						}.select { |d| d > 0 }
					end

					auto_end = projected.empty? ? model.active_view.camera.eye.distance(model.bounds.center) : projected.max

					if params['zdepth_start'].to_s != "auto" && params['zdepth_start'].to_s != ""
						fog_start = params['zdepth_start'].to_f.m
					else
						fog_start = 0
					end

					if params['zdepth_end'].to_s != "auto" && params['zdepth_end'].to_s != ""
						fog_end = params['zdepth_end'].to_f.m
					else
						fog_end = auto_end * 1.05
					end

					model.rendering_options['FogStartDist'] = fog_start
					model.rendering_options['FogEndDist'] = fog_end

					###Add Page & Load Style###
					pages.add("Zdepth")
					styles = model.styles
					zdepth_style = File.join(@@suchannels_files, 'Zdepth Style.style')
					styles.add_style zdepth_style, true

					###Re-apply critical settings after style load###
					model.rendering_options['BackgroundColor'] = Sketchup::Color.new(0, 0, 0)
					model.rendering_options['FogColor'] = Sketchup::Color.new(0, 0, 0)
					model.rendering_options['DrawEdges'] = false
					model.rendering_options['DrawProfileEdges'] = false

					###Update###
					selpage = pages.selected_page
					selpage.update
				end

				Sketchup.send_action('selectSelectionTool:')

			end #def



			########################################
			###Export###############################
			########################################

			def do_export(json_str)
				model = Sketchup.active_model

				if model.path == ""
					UI.messagebox("Save 'SKP' model before exporting.")
					return
				end

				pages = model.pages

				# Find ColorLine scene
				target = nil
				pages.each { |p| target = p if p.name == "ColorLine" }

				if target.nil?
					UI.messagebox("ColorLine scene not found. Please Create first.")
					return
				end

				# Switch to ColorLine scene
				pages.selected_page = target

				# Delay export to let scene render completely
				UI.start_timer(1.0, false) do
					view = model.active_view
					view.invalidate

					folder = File.dirname(model.path)
					file = model.title + "_ColorLine.png"
					path = File.join(folder, file).tr("\\", "/")

					keys = {
						:filename => path,
						:width => view.vpwidth,
						:height => view.vpheight,
						:antialias => true,
						:compression => 0.9,
						:transparent => false
					}

					view.write_image(keys)

					export_prompt_map(model)

					UI.messagebox("Exported to:\n#{path}")
					UI.openURL(folder)
				end
			end #def

			def export_prompt_map(model)
				folder = File.dirname(model.path)
				path = File.join(folder, "ai_prompt.txt")

				tags = model.layers.select { |l| l.name != "Layer0" && l.name != "Untagged" }
				tags.sort_by! { |l| l.name }

				color_lines = tags.map do |l|
					c = l.color
					"#{'#%02X%02X%02X' % [c.red, c.green, c.blue]} = #{l.name}"
				end

				content = "ColorLine说明\n"
				content += color_lines.join("\n") + "\n"

				File.write(path, content)
			end #def



			########################################
			###Normal Preview Timer#################
			########################################

			def start_normal_timer
				return if @@normal_timer_id
				suchannels_ref = self
				@@normal_timer_id = UI.start_timer(0.5, true) do
					begin
						model = Sketchup.active_model
						next unless model
						page = model.pages.selected_page
						on_normal = page && page.name == "Normal"

						if on_normal && !@@normal_preview_active
							suchannels_ref.show_normal_preview(model)
						elsif !on_normal && @@normal_preview_active
							suchannels_ref.hide_normal_preview(model)
						end
					rescue => e
						puts "[SU]Ch Normal timer error: #{e.message}"
						puts e.backtrace.first(3).join("\n")
					end
				end
			end #def



			def show_normal_preview(model)
				@@normal_preview_active = true

				# Save original materials
				@@saved_face_materials = {}
				collect_faces_with_transform(model.entities).each do |entry|
					face = entry[:face]
					unless @@saved_face_materials.key?(face)
						@@saved_face_materials[face] = {
							:front => face.material,
							:back  => face.back_material
						}
					end
				end

				# Apply normal colors inside an operation
				model.start_operation("Normal Preview", true)
				apply_normal_color_to_faces(model)
				model.commit_operation

				model.active_view.invalidate
				puts "[SU]Ch Normal preview ON (#{@@saved_face_materials.size} faces)"
			end #def



			def hide_normal_preview(model)
				@@normal_preview_active = false

				if @@saved_face_materials
					model.start_operation("Restore Materials", true)
					@@saved_face_materials.each do |face, mats|
						next unless face.valid?
						face.material = mats[:front]
						face.back_material = mats[:back]
					end
					model.commit_operation
					@@saved_face_materials = nil
				end

				model.active_view.invalidate
				puts "[SU]Ch Normal preview OFF"
			end #def



			def apply_normal_color_to_faces(model)
				camera = model.active_view.camera
				cam_dir = camera.direction
				cam_up  = camera.up
				cam_right = cam_up.cross(cam_dir)

				collect_faces_with_transform(model.entities).each do |entry|
					face = entry[:face]
					tr   = entry[:transform]

					world_normal = tr * face.normal

					len = Math.sqrt(world_normal.x**2 + world_normal.y**2 + world_normal.z**2)
					if len > 1e-10
						wnx = world_normal.x / len
						wny = world_normal.y / len
						wnz = world_normal.z / len
					else
						wnx = 0.0; wny = 0.0; wnz = 1.0
					end

					nx_cam = wnx * cam_right.x + wny * cam_right.y + wnz * cam_right.z
					ny_cam = wnx * cam_up.x    + wny * cam_up.y    + wnz * cam_up.z
					nz_cam = -(wnx * cam_dir.x + wny * cam_dir.y   + wnz * cam_dir.z)

					r = [[((nx_cam + 1.0) * 0.5 * 255).to_i, 0].max, 255].min
					g = [[((ny_cam + 1.0) * 0.5 * 255).to_i, 0].max, 255].min
					b = [[((-nz_cam + 1.0) * 0.5 * 255).to_i, 0].max, 255].min

					normal_color = Sketchup::Color.new(r, g, b)
					face.material = normal_color
					face.back_material = normal_color
				end
			end #def



			def collect_faces(entities)
				faces = []
				entities.each do |e|
					if e.is_a?(Sketchup::Face)
						faces << e
					elsif e.is_a?(Sketchup::Group)
						faces.concat(collect_faces(e.entities))
					elsif e.is_a?(Sketchup::ComponentInstance)
						faces.concat(collect_faces(e.definition.entities))
					end
				end
				return faces
			end #def



			def collect_faces_with_transform(entities, transform = Geom::Transformation.new)
				result = []
				entities.each do |e|
					if e.is_a?(Sketchup::Face)
						result << { :face => e, :transform => transform }
					elsif e.is_a?(Sketchup::Group)
						result.concat(collect_faces_with_transform(e.entities, transform * e.transformation))
					elsif e.is_a?(Sketchup::ComponentInstance)
						result.concat(collect_faces_with_transform(e.definition.entities, transform * e.transformation))
					end
				end
				return result
			end #def



			def make_all_unique(entities)
				entities.each do |e|
					if e.is_a?(Sketchup::ComponentInstance)
						e.make_unique
						make_all_unique(e.definition.entities)
					elsif e.is_a?(Sketchup::Group)
						make_all_unique(e.entities)
					end
				end
			end #def

		end #class

		# Auto-start Normal preview timer on load
		UI.stop_timer(Suchannels.class_variable_get(:@@normal_timer_id)) if Suchannels.class_variable_get(:@@normal_timer_id) rescue nil
		Suchannels.class_variable_set(:@@normal_timer_id, nil)
		Suchannels.class_variable_set(:@@normal_preview_active, false)

		_such_instance = Suchannels.allocate
		_timer_id = UI.start_timer(0.5, true) do
			begin
				model = Sketchup.active_model
				next unless model
				page = model.pages.selected_page
				on_normal = page && page.name == "Normal"

				if on_normal && !Suchannels.class_variable_get(:@@normal_preview_active)
					_such_instance.show_normal_preview(model)
				elsif !on_normal && Suchannels.class_variable_get(:@@normal_preview_active)
					_such_instance.hide_normal_preview(model)
				end
			rescue => e
				puts "[SU]Ch Normal timer error: #{e.message}"
				puts e.backtrace.first(3).join("\n")
			end
		end
		Suchannels.class_variable_set(:@@normal_timer_id, _timer_id)
		puts "[SU]Ch Normal preview timer started"

	end #module

end #module

file_loaded( __FILE__ )

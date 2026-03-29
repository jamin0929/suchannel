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
Date:: 2026/3/22
Description:: Export Rendering Channels for compositing.
History::
1.0.0:: 6/23/2013
	* Original release.
1.0.1:: 6/29/2013
	* Exporter for all scenes
1.0.2:: 7/5/2013
	* Export single scene
	* Default scene
2.0.0:: 2026/3/22
	* Upgrade WebDialog to HtmlDialog
	* Remove polling, use event-driven callbacks
	* Use viewport size instead of manual width/height
=end

require 'json'

module RND_Extensions

	module RND_Suchannels

		class Suexporter

			@@path = File.dirname(__FILE__)
			@@rnd_export = "rnd_export.html"
			@@export_dlg = nil

			def initialize()

				@suexport_file = File.join(@@path, @@rnd_export)

				if (!@suexport_file) then
					UI.messagebox("Cannot find file '#{@@rnd_export}' in folder '#{@@path}'")
					return
				end

				if @@export_dlg == nil
					@@export_dlg = UI::HtmlDialog.new(
						{
							:dialog_title => "[SU]Exporter",
							:preferences_key => "RND_Suexporter",
							:width => 225,
							:height => 400,
							:style => UI::HtmlDialog::STYLE_DIALOG
						}
					)

					@@export_dlg.add_action_callback("do_export") do |action_context, json_str|
						do_export(json_str)
					end

					@@export_dlg.add_action_callback("close_dialog") do |action_context|
						Sketchup.send_action('selectSelectionTool:')
						@@export_dlg.close
					end
				end

				@@export_dlg.set_file(@suexport_file)
				@@export_dlg.show

			end #def

			def do_export(json_str)
				params = JSON.parse(json_str)

				model = Sketchup.active_model

				if model.path == ""
					UI.messagebox("Save 'SKP' model before exporting.")
					return
				end

				view = model.active_view
				pages = model.pages

				anti = params['antialias'] == true
				trans = params['transparent'] == true

				if params['all_single'] == "all"
					pages.each do |page|
						pages.selected_page = page
						UI.messagebox("Press 'OK' after #{page.name} is done loading.")

						folder = File.dirname(model.path)
						scene = page.name.gsub(/[^A-Za-z0-9_-]/, "_")
						file = model.title + "_" + scene + ".#{params['sel_type']}"
						path = File.join(folder, file).tr("\\", "/")

						keys = {
							:filename => path,
							:width => view.vpwidth,
							:height => view.vpheight,
							:antialias => anti,
							:compression => 0.9,
							:transparent => trans
						}

						view.write_image(keys)
					end
				else
					page = pages.selected_page
					UI.messagebox("Press 'OK' after #{page.name} is done loading.")

					folder = File.dirname(model.path)
					scene = page.name.gsub(/[^A-Za-z0-9_-]/, "_")
					file = model.title + "_" + scene + ".#{params['sel_type']}"
					path = File.join(folder, file).tr("\\", "/")

					keys = {
						:filename => path,
						:width => view.vpwidth,
						:height => view.vpheight,
						:antialias => anti,
						:compression => 0.9,
						:transparent => trans
					}

					view.write_image(keys)
				end

				# 导出 ai_prompt.txt
				export_prompt_map(model)

				UI.messagebox("All scenes have been successfully exported!")
				folder = File.dirname(model.path)
				UI.openURL(folder)

				Sketchup.send_action('selectSelectionTool:')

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

				content = "Color by Layer 语义分区图说明\n"
				content += "每种颜色对应一个语义通道：\n"
				content += color_lines.join("\n") + "\n"
				content += "\n"
				content += "Zdepth 深度图说明\n"
				content += "白色 = 近处，黑色 = 远处，灰度过渡表达场景进深关系。\n"

				File.write(path, content)
			end

		end #class

	end #module

end #module

file_loaded( __FILE__ )

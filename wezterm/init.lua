local module = {}
local wezterm = require("wezterm")
local layout = require("layout")
local scrollback = require("scrollback")
local font = require("font")

module.apply_to_config = function(config, super)
	config.harfbuzz_features = {
		"calt=1",
		"clig=1",
		"liga=1",
	}
	config.use_fancy_tab_bar = false
	config.enable_tab_bar = true
	config.tab_max_width = 100

	config.inactive_pane_hsb = {
		saturation = 0.8,
		brightness = 0.5,
	}

	config.font = font.load_font()
	config.window_padding = { left = 8, right = 8, top = 4, bottom = 4 }
	config.window_background_gradient = {
		colors = { "#000000", "#1A1A1A" },
		noise = 128,
		orientation = { Linear = { angle = -45.0 } },
	}
	config.keys = {
		layout.bind_vim_aware(super, "k", layout.focus_pane),
		layout.bind_vim_aware(super, "j", layout.next_pane),
		{
			key = "r",
			mods = super,
			action = layout.rename_tab,
		},
		{
			key = "s",
			mods = super,
			action = layout.split_pane,
		},
		{
			key = "e",
			mods = super,
			action = scrollback.clear_scrollback,
		},
		{
			key = "o",
			mods = super,
			action = scrollback.edit_command,
		},
		{
			key = "m",
			mods = super,
			action = font.change_font,
		},
	}
	for i = 1, 9 do
		table.insert(config.keys, {
			key = tostring(i),
			mods = super,
			action = layout.activate_tab(i - 1),
		})
	end
end

return module

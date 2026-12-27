local wezterm = require("wezterm")
local state_path = wezterm.config_dir .. "/my_font.txt"
local M = {}

local fonts = {
	"DepartureMono Nerd Font",
	"JetbrainsMono NFM",
}

local function load_state()
	local file = io.open(state_path, "r")
	if not file then
		return 1
	end
	local content = file:read("*a")
	file:close()
	return math.tointeger(content) or 1
end

wezterm.GLOBAL.selected_font = wezterm.GLOBAL.selected_font or load_state()
local _baked_fonts = {}

local function save_state()
	local file = io.open(state_path, "w")
	if file and wezterm.GLOBAL.selected_font then
		file:write(tostring(wezterm.GLOBAL.selected_font))
		file:close()
	end
end

local function update_font_list()
	save_state()
	local new_baked_fonts = {}
	for i, font in ipairs(fonts) do
		local label
		wezterm.log_info("Wezterm is " .. tostring(wezterm.GLOBAL.selected_font))
		if i == wezterm.GLOBAL.selected_font then
			label = wezterm.format({
				{ Attribute = { Italic = true } },
				-- { Background = { Color = "blue" } },
				{ Text = "(active) " .. font },
			})
		else
			label = font
		end
		table.insert(new_baked_fonts, { label = label, id = tostring(i) })
	end
	_baked_fonts = new_baked_fonts
end
update_font_list()

function M.load_font()
	return wezterm.font(fonts[wezterm.GLOBAL.selected_font])
end

M.change_font = wezterm.action.InputSelector({
	title = "Choose a Font",
	choices = _baked_fonts,
	action = wezterm.action_callback(function(window, pane, id, label)
		local converted_id = math.tointeger(id)
		local overrides = window:get_config_overrides() or {}
		overrides.font = wezterm.font(fonts[converted_id])
		wezterm.GLOBAL.selected_font = converted_id
		update_font_list()
		window:set_config_overrides(overrides)
	end),
})
return M

-- https://www.reddit.com/r/neovim/comments/1djjc6q/statuscolumn_a_beginers_guide/
-- https://github.com/akinsho/dotfiles/blob/main/.config/nvim/plugin/statuscolumn.lua#L56-L72
--

local toggles = require("jlambeth.toggles")
local left_window = nil

vim.api.nvim_create_autocmd("WinEnter", {
	callback = function()
		vim.schedule(function()
			if left_window and vim.api.nvim_win_is_valid(left_window) then
				vim.api.nvim__redraw({
					win = left_window,
					statuscolumn = true,
				})
			end
		end)
	end,
})

vim.api.nvim_create_autocmd("WinLeave", {
	callback = function()
		left_window = vim.api.nvim_get_current_win()
	end,
})

_G.MY_STATUS = function()
	local buffer_height = math.max(3, #tostring(vim.api.nvim_buf_line_count(0)))
	local folded = vim.fn.foldclosed(vim.v.lnum) ~= -1
	local has_max_fold = false

	for i = 10 ^ (buffer_height - 1), vim.fn.line("$") do
		if vim.fn.foldclosed(i) > 0 then
			has_max_fold = true
			break
		end
	end

	local screen_height = math.max(2, #tostring(vim.api.nvim_win_get_height(0)))
	buffer_height = buffer_height + (has_max_fold and 1 or 0)
	local current_win_bufnr = vim.api.nvim_get_current_buf()

	if vim.api.nvim_get_option_value("buftype", {}) == "nofile" then
		return ""
	end

	local signs = vim.api.nvim_buf_get_extmarks(
		current_win_bufnr,
		-1,
		{ vim.v.lnum - 1, 0 },
		{ vim.v.lnum - 1, -1 },
		{ details = true, type = "sign" }
	)

	local git_border = nil
	local winner, priority = nil, 99999
	for _, v in pairs(signs) do
		local item = v[4]

		if item.sign_hl_group:match("^Git") then
			git_border = "%#" .. item.sign_hl_group .. "#" .. item.sign_text
		elseif priority >= item.priority then
			winner = "%#" .. item.sign_hl_group .. "#" .. vim.fn.strcharpart(item.sign_text, 0, 1) .. "%#Normal#"
			priority = item.priority
		end
	end

	local drawn_win = vim.api.nvim_get_current_win()
	local focused = tonumber(vim.g.actual_curwin) == tonumber(drawn_win)
	local fold_format = function(format_name)
		if folded then
			return "%#" .. format_name .. "Fold" .. "#"
		else
			return "%#" .. format_name .. "#"
		end
	end

	local border = function()
		return git_border or "%#Normal#│"
	end

	local show_wrap = function(var, repl)
		if vim.v.virtnum >= 1 then
			return repl
		else
			return tostring(var)
		end
	end

	local rnu = function()
		if vim.v.relnum == 0 then
			return string.rep("-", screen_height)
		end

		return string.format("%" .. screen_height .. "s", show_wrap(vim.v.relnum, " "))
	end

	local lnum = function()
		return string.format("%" .. buffer_height .. "s", show_wrap(vim.v.lnum .. (folded and "+" or ""), ".."))
	end

	local text
	if focused then
		text = string.format(
			"%s %s %s %s",
			winner or " ",
			fold_format("ScRnum") .. rnu() .. "%#Normal#",
			fold_format("ScLnum") .. lnum() .. "%#Normal#",
			border()
		)
	else
		text = string.format("%s %s", lnum(), border())
	end
	return text
end

function _G.STATUS_LINE()
	local drawn_win = vim.api.nvim_get_current_win()
	local focused = tonumber(vim.g.actual_curwin) == tonumber(drawn_win)

	local autoformat_on = toggles.auto_format and "" or "󰜺"
	local autoformat_highlight = toggles.auto_format and "%#StAFYes#" or "%#StAFNo#"

	local autofold_on = toggles.auto_fold and "" or "󰜺"
	local autofold_highlight = toggles.auto_fold and "%#StAFYes#" or "%#StAFNo#"

	if vim.bo.readonly then
		autoformat_on = "Read Only"
		autoformat_highlight = "%#StAFNo#"
	end

	local data = {
		"  %{get(b:, 'gitsigns_head', '')} ",
		"  %f ",
		"%m",
		" %y ",
		"%=",
		" Autofold: " .. autofold_on .. "  ",
		" Autoformat: " .. autoformat_on .. "  ",
		-- " %l,%c",
	}

	local highlights = {
		"%#StGit#",
		"%#StFile#",
		"%#StFlags#",
		"%#StType#",
		"%#StMid#",
		autofold_highlight,
		autoformat_highlight,
		-- "%#StPos# %l,%c",
	}
	if focused then
		for i, s in ipairs(data) do
			data[i] = highlights[i] .. data[i]
		end
		return table.concat(data) .. "%#StatusLine#"
	else
		return table.concat(data)
	end
end

vim.o.statuscolumn = "%{%v:lua.MY_STATUS()%}"
vim.o.statusline = "%{%v:lua.STATUS_LINE()%}"

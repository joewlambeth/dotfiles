local M = {}

-- local/share state done on load, saved on exit
-- persist toggles based on filetypes
-- implement toggle fold
--

M.auto_format = true
M.auto_fold = true

local function load_toggles()
	local file = io.open(vim.fn.stdpath("state") .. "/jlambeth_toggles.json", "r")
	if file ~= nil then
		local content = file:read("*a")
		file:close()
		local ok, toggles = pcall(vim.json.decode, content)
		if not ok then
			return
		end

		M.auto_format = (toggles.auto_format == nil) and true or toggles.auto_format
		M.auto_fold = (toggles.auto_fold == nil) and true or toggles.auto_fold
	end
end

load_toggles()
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		local file = io.open(vim.fn.stdpath("state") .. "/jlambeth_toggles.json", "w")
		if file == nil then
			return
		end
		local content = vim.json.encode({
			auto_fold = M.auto_fold,
			auto_format = M.auto_format,
		})
		file:write(content)
		file:close()
	end,
})

vim.keymap.set("n", "<leader>tc", function()
	M.auto_format = not M.auto_format
	vim.cmd("redrawstatus")
	vim.notify("Automatic formatting turned " .. (M.auto_format and "ON" or "OFF"))
end, { desc = "[T]oggle Auto [C]onform" })

vim.keymap.set("n", "<leader>tf", function()
	M.auto_fold = not M.auto_fold

	vim.cmd("redrawstatus")
	vim.notify("Automatic folding turned " .. (M.auto_fold and "ON" or "OFF"))
end, { desc = "[T]oggle Auto [F]old" })

return M

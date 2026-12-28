vim.pack.add({
	"https://github.com/stevearc/conform.nvim",
})

local conform = require("conform")
conform.setup({
	notify_on_error = true,
	formatters_by_ft = {
		lua = { "stylua" },
		markdown = { "prettier", "injected" },
		javascript = { "prettier" },
		javascriptreact = { "prettier" },
		json = { "jq" },
		python = { "autopep8", "black" },
		go = { "gofmt" },
	},
	formatters = {
		jq = {
			append_args = { "--indent", "2" },
		},
	},
})

vim.keymap.set("n", "<leader>cc", conform.format, { desc = "[C]onform [C]ode" })

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = "*",
	callback = function(args)
		if require('jlambeth.toggles').auto_format then
			require("conform").format({ bufnr = args.buf })
		end
	end,
})

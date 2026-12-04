return {
	"stevearc/conform.nvim",
	cmd = "ConformInfo",
	keys = {
		{
			"<leader>lf",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			desc = "Format buffer",
		},
	},
	opts = {
		formatters_by_ft = {
			lua = { "stylua" },
			-- goimports already does everything gofmt does
			go = { "goimports", "golines" },
		},
		-- format_on_save = {
		--     lsp_format = "fallback",
		--     timeout_ms = 500,
		-- },
	},
}

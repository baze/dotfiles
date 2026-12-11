return {
	{
		-- marksman crashes on large workspaces (artempyanykh/marksman#408)
		"neovim/nvim-lspconfig",
		opts = {
			servers = {
				marksman = { enabled = false },
			},
		},
	},
	{
		"mfussenegger/nvim-lint",
		optional = true,
		opts = {
			linters_by_ft = {
				markdown = false,
			},
		},
	},
}

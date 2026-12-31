local in_rex = vim.env.REX_SESSION ~= nil

return {
	{
		dir = vim.fn.stdpath("config") .. "/local-plugins/rex-navigator.nvim",
		name = "rex-navigator.nvim",
		main = "rex-navigator",
		cond = in_rex,
		lazy = false,
		opts = {},
	},
	{ "christoomey/vim-tmux-navigator", enabled = not in_rex },
}

local M = {}

---@class RexDirection
---@field key string
---@field wincmd string
---@field command string

---@type table<string, RexDirection>
local DIRECTIONS = {
	left = { key = "<C-h>", wincmd = "h", command = "RexNavigateLeft" },
	down = { key = "<C-j>", wincmd = "j", command = "RexNavigateDown" },
	up = { key = "<C-k>", wincmd = "k", command = "RexNavigateUp" },
	right = { key = "<C-l>", wincmd = "l", command = "RexNavigateRight" },
}

local function rex_executable()
	local bin_dir = vim.env.REX_BIN_DIR
	return bin_dir and (bin_dir .. "/rex") or "rex"
end

local function focus_rex_pane(direction)
	vim.system({
		rex_executable(),
		"do",
		"-s",
		vim.env.REX_SESSION,
		"navigate",
		"direction=" .. direction,
		"block=" .. (vim.env.REX_BLOCK or ""),
	})
end

---@param direction "left"|"down"|"up"|"right"
function M.navigate(direction)
	local window = vim.api.nvim_get_current_win()
	vim.cmd.wincmd(DIRECTIONS[direction].wincmd)

	if vim.api.nvim_get_current_win() == window then
		focus_rex_pane(direction)
	end
end

local function in_floating_window()
	return vim.api.nvim_win_get_config(0).relative ~= ""
end

local function set_keymaps(buffer)
	for direction, spec in pairs(DIRECTIONS) do
		local opts = { buffer = buffer, desc = "Navigate " .. direction }

		vim.keymap.set("n", spec.key, function()
			M.navigate(direction)
		end, opts)

		vim.keymap.set("t", spec.key, function()
			if in_floating_window() then
				return spec.key
			end
			vim.schedule(function()
				M.navigate(direction)
			end)
			return ""
		end, vim.tbl_extend("force", opts, { expr = true }))
	end
end

local function create_commands()
	for direction, spec in pairs(DIRECTIONS) do
		vim.api.nvim_create_user_command(spec.command, function()
			M.navigate(direction)
		end, { desc = "Navigate " .. direction })
	end
end

local function create_autocmds()
	local group = vim.api.nvim_create_augroup("rex-navigator", { clear = true })

	vim.api.nvim_create_autocmd("User", {
		group = group,
		pattern = "VeryLazy",
		callback = function()
			set_keymaps(nil)
		end,
	})

	vim.api.nvim_create_autocmd({ "BufEnter", "TermOpen", "TermEnter" }, {
		group = group,
		callback = function(event)
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(event.buf) then
					set_keymaps(event.buf)
				end
			end)
		end,
	})
end

function M.setup()
	if not vim.env.REX_SESSION then
		return
	end

	create_commands()
	set_keymaps(nil)
	create_autocmds()
end

return M

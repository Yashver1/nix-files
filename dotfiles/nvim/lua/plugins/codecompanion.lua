return {
	"olimorris/codecompanion.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
	},
	cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
	keys = {
		{ "<leader>aa", ":CodeCompanion<cr>", mode = { "n", "x" }, silent = true, desc = "AI Edit Inline" },
		{ "<leader>ac", "<cmd>CodeCompanionChat Toggle<cr>", desc = "AI Chat" },
	},
	opts = {
		adapters = {
			--see each agent's advertised acp protocols for changes
			acp = {
				claude_code = "claude_code",
				codex = function()
					return require("codecompanion.adapters").extend("codex", {})
				end,
				gemini_cli = function()
					return require("codecompanion.adapters").extend("gemini_cli", {
						commands = { default = { "agy", "acp" } },
					})
				end,
				opts = { show_presets = false },
			},
			http = { opts = { show_presets = false } },
		},
		interactions = {
			inline = { adapter = "claude_code" },
			chat = { adapter = "claude_code" },
		},
		display = {
			chat = {
				window = { layout = "vertical", position = "right" },
			},
		},
		opts = { log_level = "DEBUG" },
	},

	init = function()
		local ns = vim.api.nvim_create_namespace("codecompanion_loading")
		local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
		local timers = {}

		local function stop(buf)
			local timer = timers[buf]
			if timer then
				timers[buf] = nil
				timer:stop()
				timer:close()
			end
			if vim.api.nvim_buf_is_valid(buf) then
				vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
			end
		end

		local function pulse(frame)
			local grey = math.floor(115 + 55 * math.cos(frame * 2 * math.pi / 15))
			vim.api.nvim_set_hl(0, "CodeCompanionLoading", { fg = string.format("#%02x%02x%02x", grey, grey, grey) })
		end

		vim.api.nvim_create_autocmd("User", {
			pattern = { "CodeCompanionInlineStarted", "CodeCompanionInlineFinished" },
			callback = function(ev)
				local buf = ev.data.bufnr
				stop(buf)
				if ev.match == "CodeCompanionInlineStarted" then
					vim.cmd.stopinsert() -- otherwise `ga` and `gr` get typed into the file
					local range = ev.data.range.editable
					local label = " " .. ev.data.adapter.formatted_name .. " is working…"
					local frame = 0

					local function virt_text()
						return {
							{ "  " .. spinner[frame % #spinner + 1], "DiagnosticInfo" },
							{ label, "CodeCompanionLoading" },
						}
					end

					pulse(frame)
					vim.api.nvim_buf_set_extmark(buf, ns, range.first - 1, 0, {
						end_row = range.last,
						hl_group = "CodeCompanionLoading",
						hl_eol = true,
						priority = 200,
					})
					local status = vim.api.nvim_buf_set_extmark(buf, ns, vim.fn.line(".") - 1, 0, {
						virt_text = virt_text(),
					})

					local timer = assert(vim.uv.new_timer())
					timers[buf] = timer
					timer:start(
						80,
						80,
						vim.schedule_wrap(function()
							if timers[buf] ~= timer then
								return
							end
							if not vim.api.nvim_buf_is_valid(buf) then
								return stop(buf)
							end
							frame = frame + 1
							pulse(frame)
							local pos = vim.api.nvim_buf_get_extmark_by_id(buf, ns, status, {})
							if pos[1] then
								vim.api.nvim_buf_set_extmark(buf, ns, pos[1], pos[2], {
									id = status,
									virt_text = virt_text(),
								})
							end
						end)
					)
				end
			end,
		})
	end,
}

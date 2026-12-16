-- -- Workaround for https://github.com/NeogitOrg/neogit/issues/1696
-- vim.api.nvim_create_autocmd("User", {
-- 	pattern = "NeogitCommitComplete",
-- 	callback = function()
-- 		vim.schedule(vim.cmd.tabprevious)
-- 	end,
-- })
--
-- local action = function(x)
-- 	return function()
-- 		require("diffview.actions")[x]()
-- 	end
-- end

-- A new tab with `q` to close is nicest in most cases
-- vim.keymap.set("n", "<leader>lg", "<cmd>Git<cr><c-w>T<cr>", { desc = "Fugitive open" })
vim.keymap.set("n", "<leader>lg", "<cmd>vert Git<cr>", { desc = "Fugitive open" })

-- Git diff against HEAD with Snacks/CodeDiff
vim.keymap.set("n", "<leader>fd", function()
	Snacks.picker.git_branches({
		all = false,
		title = "Diff Against Branch",
		layout = { hidden = { "preview" } },
		actions = {
			---@type snacks.picker.Action.spec
			diff = function(_, item) vim.cmd.CodeDiff(item.branch) end,
			toggle_filter = function(picker)
				---@diagnostic disable-next-line: inject-field
				picker.opts.all = not picker.opts.all
				picker:refresh()
			end,
		},
		win = {
			input = {
				keys = {
					["<CR>"] = { "diff", mode = { "i", "n" } },
					["<C-a>"] = { "toggle_filter", mode = { "i", "n" } },
				},
			},
		},
	})
end)

vim.api.nvim_create_autocmd("User", {
	pattern = "FugitiveCommit",
	command = "tabclose",
})

vim.api.nvim_create_autocmd("User", {
	pattern = "FugitiveChanged",
	group = vim.api.nvim_create_augroup("custom-fugitive", { clear = true }),
	callback = function() vim.schedule(require("gitsigns").refresh) end,
})

return {
	{
		"tpope/vim-fugitive",
		cond = not vim.g.vscode,
		command = "Git",
	},
	{
		"nicolasgb/jj.nvim",
		version = "*", -- Use latest stable release
		-- Or from the main branch (uncomment the branch line and comment the version line)
		-- branch = "main",
		opts = {
			-- Setup snacks as a picker
			picker = {
				-- Here you can pass the options as you would for snacks.
				-- It will be used when using the picker
				snacks = {},
			},

			-- Configure editor behavior for describe/commit buffers
			editor = {
				-- When true, automatically enter insert mode only if the description is empty.
				-- If a description already exists, stay in normal mode.
				auto_insert = false,

				-- Configure the describe/commit editor buffer window
				window = {
					type = "vsplit", -- Type of window (hsplit/vsplit/floating/tab)
					split_size = 0.5, -- Size % of split (height for hsplit, width for vsplit)
					floating_width = 0.99, -- Width % for floating window (0.1 to 1.0)
					floating_height = 0.95, -- Height % for floating window (0.1 to 1.0)
				},
			},

			-- Configure terminal behavior
			terminal = {
				-- Cursor render delay in milliseconds (default: 10)
				-- If cursor column is being reset to 0 when refreshing commands, try increasing this value
				-- This delay allows the terminal emulator to complete rendering before restoring cursor position
				cursor_render_delay = 10,

				-- Maximum number of lines retained in terminal output buffers (default: 50000)
				-- If rendered log output jumps erratically, try increasing this value.
				-- Set to nil to use Neovim's own default.
				scrollback = 50000,

				-- Set JJ_PAGER=cat for jj terminals so jj does not page output (jj ignores $PAGER; it reads `ui.pager`)
				-- "auto" (default): only when `ui.pager` is a plain pager (:builtin, less, more, most, cat, or unset),
				--                   so formatting pagers such as delta, diff-so-fancy or bat keep working
				-- true: always set JJ_PAGER=cat, false: never set it
				pager_override = "auto",

				-- Configure terminal window
				window = {
					type = "vsplit", -- Type of window the terminal is displayed in (hsplit/vsplit/floating/tab)
					split_size = 0.5, -- Size % of the split window, either height (hsplit) or width (vsplit) (between 0.1 and 1.0)
					floating_width = 0.99, -- Width % of the floating window (between 0.1 and 1.0)
					floating_height = 0.95, -- Height % of the floating window (between 0.1 and 1.0)
				},
			},

			-- Configure diff module
			diff = { backend = "codediff" },

			-- Configure cmd module (describe editor, keymaps)
			cmd = {
				-- Prompt before immediate destructive keymap actions
				confirm_destructive_actions = true,

				-- Configure describe editor
				describe = {
					editor = {
						type = "buffer",
						keymaps = { close = { "<C-c>", "q" } },
					},
				},

				log = { close_on_edit = false },

				-- Configure keymaps for command buffers
				keymaps = {
					-- Log buffer keymaps (set to nil to disable)
					log = {
						edit = "<CR>", -- Edit revision under cursor
						edit_immutable = "<S-CR>", -- Edit revision (ignore immutability)
						describe = "d", -- Describe revision under cursor
						diff = "<S-d>", -- Diff revision under cursor
						new = "n", -- Create new change branching off
						new_after = "<C-n>", -- Create new change after revision
						new_after_immutable = "<S-n>", -- Create new change after (ignore immutability)
						undo = "<S-u>", -- Undo last operation
						redo = "<S-r>", -- Redo last undone operation
						abandon = "a", -- Abandon revision under cursor
						bookmark = "b", -- Create or move bookmark to revision under cursor
						bookmark_del = "B", -- Delete bookmark of revision under cursor
						fetch = "f", -- Fetch from remote
						push = "p", -- Push bookmark of revision under cursor
						push_all = "<S-p>", -- Push all changes to remote
						open_pr = "o", -- Open PR/MR for revision under cursor
						open_pr_list = "<S-o>", -- Open PR/MR by selecting from all bookmarks
						rebase = "r", -- Enter rebase mode targeting revision under cursor or selected revisions
						rebase_mode = {
							onto = { "<CR>", "o" }, -- Select revision under cursor as rebase onto destination
							after = "a", -- Rebase after revision under cursor
							before = "b", -- Rebase before revision under cursor
							onto_immutable = { "<S-CR>", "<S-o>" }, -- Select revision  as a rebase onto destination (ignore immutability)
							after_immutable = "<S-a>", -- Rebase after revision under cursor (ignore immutability)
							before_immutable = "<S-b>", -- Rebase before revision under cursor (ignore immutability)
							exit_mode = { "<Esc>", "<C-c>" }, -- Exit rebase mode
						},
						duplicate = "<C-y>", -- Enter duplicate mode targeting revision under cursor or selected revisions
						duplicate_mode = {
							onto = { "<CR>", "o" }, -- Select revision under cursor as duplicate onto destination
							after = "a", -- Duplicate after revision under cursor
							before = "b", -- Duplicate before revision under cursor
							onto_immutable = { "<S-CR>", "<S-o>" }, -- Duplicate onto revision under cursor (ignore immutability)
							after_immutable = "<S-a>", -- Duplicate after revision under cursor (ignore immutability)
							before_immutable = "<S-b>", -- Duplicate before revision under cursor (ignore immutability)
							exit_mode = { "<Esc>", "<C-c>" }, -- Exit duplicate mode
						},
						squash = "s", -- Enter standard squash mode for revision under cursor or selected revisions
						squash_interactive = "is", -- Enter interactive squash mode; choose a target, then use jj's interactive UI
						squash_mode = {
							into = "<CR>", -- Squash into revision under cursor
							into_immutable = "<S-CR>", -- Squash into revision under cursor (ignore immutability)
							exit_mode = { "<Esc>", "<C-c>" }, -- Exit standard or interactive squash mode
						},
						quick_squash = "<S-s>", -- Quick squash revision under cursor into its parent (ignore immutability)
						quick_interactive_squash = "<S-i><S-s>", -- Quick interactive squash into parent (ignore immutability)
						split = "<C-s>", -- Split the revision under cursor
						resolve = "gr", -- Resolve conflicts for revision under cursor
						history = "<S-h>", -- Show a history-aware diff for the selected revision range
						change_revset = "<C-r>", -- Change the revset(s) being viewed in the log buffer
						tag_set = "<S-t>", -- Create a tag on the revision under cursor
						summary = "<S-k>", -- Show summary tooltip for revision under cursor
						select_next_revision = "gj", -- Move cursor to the next revision in the log
						select_prev_revision = "gk", -- Move cursor to the previous revision in the log
						summary_tooltip = {
							diff = "<S-d>", -- Diff file at this revision
							edit = "<CR>", -- Edit revision and open file
							edit_immutable = "<S-CR>", -- Edit revision (ignore immutability) and open file
							edit_file = "o", -- Open the file under cursor in a new tab like `:Jtabedit` would
						},
					},
					-- Status buffer keymaps (set to nil to disable)
					status = {
						open_file = "<CR>", -- Open file under cursor
						restore_file = "<S-x>", -- Restore file under cursor
					},
					-- Close keymaps (shared across all buffers)
					close = { "q", "<Esc>" },
					-- Floating buffer keymaps
					floating = {
						close = "q", -- Close floating buffer
						hide = "<Esc>", -- Hide floating buffer
					},
				},
			},
		},
	},
	{
		"esmuellert/codediff.nvim",
		dependencies = { "MunifTanjim/nui.nvim" },
		cmd = "CodeDiff",
		config = function()
			require("codediff").setup({
				diff = {
					hide_merge_artifacts = true,
				},
				keymaps = {
					view = {
						quit = "q", -- Close diff tab
						toggle_explorer = "<c-n>", -- Toggle explorer visibility (explorer mode only)
						next_hunk = "]h", -- Jump to next change
						prev_hunk = "[h", -- Jump to previous change
						next_file = "]f", -- Next file in explorer mode
						prev_file = "[f", -- Previous file in explorer mode
						diff_get = "do", -- Get change from other buffer (like vimdiff)
						diff_put = "dp", -- Put change to other buffer (like vimdiff)
					},
					explorer = {
						select = "<CR>", -- Open diff for selected file
						hover = "K", -- Show file diff preview
						refresh = "R", -- Refresh git status
						toggle_view_mode = "i", -- Toggle between 'list' and 'tree' views
					},
					conflict = {
						accept_incoming = "<leader>ct", -- Accept incoming (theirs/left) change
						accept_current = "<leader>co", -- Accept current (ours/right) change
						accept_both = "<leader>cb", -- Accept both changes (incoming first)
						discard = "<leader>cx", -- Discard both, keep base
						next_conflict = "]x", -- Jump to next conflict
						prev_conflict = "[x", -- Jump to previous conflict
						diffget_incoming = "2do", -- Get hunk from incoming (left/theirs) buffer
						diffget_current = "3do", -- Get hunk from current (right/ours) buffer
					},
				},
			})
		end,
	},
	{
		"lewis6991/gitsigns.nvim",
		cond = not vim.g.vscode,
		event = "VeryLazy",
		config = function()
			require("gitsigns").setup({
				diff_opts = {
					algorithm = "patience",
				},
				signs = {
					add = { text = "┃" },
					change = { text = "┇" },
					delete = { text = "║" },
					topdelete = { text = "║" },
					changedelete = { text = "║" },
					untracked = { text = "·" },
				},
				signs_staged = {
					add = { text = "┃" },
					change = { text = "┇" },
					delete = { text = "║" },
					topdelete = { text = "║" },
					changedelete = { text = "║" },
					untracked = { text = "·" },
				},
				on_attach = function(bufnr)
					local gitsigns = require("gitsigns")

					local function map(mode, l, r, desc) vim.keymap.set(mode, l, r, { buffer = bufnr, desc = desc }) end

					-- Actions
					-- map("v", "<leader>hs", function() gitsigns.stage_hunk {vim.fn.line("."), vim.fn.line("v")} end)
					-- map("v", "<leader>hr", function() gitsigns.reset_hunk {vim.fn.line("."), vim.fn.line("v")} end)
					-- map("n", "<leader>hu", gitsigns.undo_stage_hunk)
					map("n", "<leader>hp", gitsigns.preview_hunk, "Git Preview Hunk")
					map("n", "<leader>hb", function() gitsigns.blame_line({ full = true }) end, "Git Blame Line")
					map("n", "<leader>hB", gitsigns.blame, "Git Blame")
					map("n", "<leader>tb", gitsigns.toggle_current_line_blame, "Git Toggle Blame")
					map("n", "<leader>hd", gitsigns.diffthis, "Git Diff Against Index")
					map("n", "<leader>hD", function() gitsigns.diffthis("~") end, "Git Diff Against HEAD")
					map("n", "<leader>td", gitsigns.preview_hunk_inline, "Git Preview Hunk")
					map("n", "<leader>hr", gitsigns.reset_hunk, "Git Reset Hunk")
					map("n", "<leader>hs", gitsigns.stage_hunk, "Git Stage Hunk")
					map("n", "<leader>hr", gitsigns.reset_hunk, "Git Reset Hunk")
					map("n", "<leader>hS", gitsigns.stage_buffer, "Git Stage Buffer")
					map("n", "<leader>hR", gitsigns.reset_buffer, "Git Reset Buffer")
					map("n", "[h", function() gitsigns.nav_hunk("prev") end, "Git go to last hunk")
					map("n", "]h", function() gitsigns.nav_hunk("next") end, "Git go to last hunk")
					map("n", "[H", function() gitsigns.nav_hunk("first") end, "Git go to last hunk")
					map("n", "]H", function() gitsigns.nav_hunk("last") end, "Git go to last hunk")

					-- Text object
					map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>")
				end,
			})
		end,
	},
	-- {
	--     "NeogitOrg/neogit",
	--     -- "wurli/neogit",
	--     -- branch = "float-highlights",
	--     cond = not vim.g.vscode,
	--     dependencies = {
	--         "nvim-lua/plenary.nvim", -- required
	--         "nvim-telescope/telescope.nvim",
	--         {
	--             "sindrets/diffview.nvim", -- optional - Diff integration
	--             opts = {
	--                 enhanced_diff_hl = true,
	--                 keymaps = {
	--                     view = {
	--                         { "n", "<c-n>", action("toggle_files"),      { desc = "Toggle the file panel." } },
	--                         { "n", "<c-j>", action("select_next_entry"), { desc = "Open the diff for the next file" } },
	--                         { "n", "<c-k>", action("select_prev_entry"), { desc = "Open the diff for the previous file" } },
	--                         { "n", "q",     "<cmd>tabclose<cr>",         { desc = "Close the diff view" } },
	--                     },
	--                     file_panel = {
	--                         { "n", "<c-n>", action("toggle_files"),      { desc = "Toggle the file panel." } },
	--                         { "n", "<c-j>", action("select_next_entry"), { desc = "Open the diff for the next file" } },
	--                         { "n", "<c-k>", action("select_prev_entry"), { desc = "Open the diff for the previous file" } },
	--                         { "n", "q",     "<cmd>tabclose<cr>",         { desc = "Close the diff view" } },
	--                     }
	--                 }
	--             },
	--         },
	--     },
	--     opts = {
	--         kind = "floating",
	--         floating = {
	--             width = 0.85,
	--             height = 0.85
	--         },
	--         integrations = {
	--             snacks = true,
	--             telescope = false,
	--         },
	--         telescope_sorter = function()
	--             return require("telescope.sorters").get_fzy_sorter()
	--         end
	--     },
	--     keys = {
	--         { "<leader>lg", "<cmd>Neogit<cr>", desc = "Neogit" },
	--     },
	-- },
	-- {
	--     -- Not strictly necessary but does make things nicer overall
	--     "echasnovski/mini.diff",
	--     opts = {
	--         view = {
	--             style = "sign",
	--             signs = { add = "┃", change = "┇", delete = "║" }
	--         },
	--         mappings = {
	--             -- Apply hunks inside a visual/operator region
	--             apply = "gh",
	--
	--             -- Reset hunks inside a visual/operator region
	--             reset = "gH",
	--
	--             -- Hunk range textobject to be used inside operator
	--             -- Works also in Visual mode if mapping differs from apply and reset
	--             textobject = "gh",
	--
	--             -- Go to hunk range in corresponding direction
	--             goto_first = "[H",
	--             goto_prev = "[h",
	--             goto_next = "]h",
	--             goto_last = "]H",
	--         },
	--         options = {
	--             algorithm = "patience",
	--         }
	--     },
	-- },
}

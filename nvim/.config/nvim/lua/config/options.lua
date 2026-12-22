-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

--vim.opt.guicursor = ""

vim.opt.nu = true
vim.opt.relativenumber = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = false

vim.opt.smartindent = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undodir = os.getenv("HOME") .. "/.vim/undodir"
vim.opt.undofile = true

vim.opt.hlsearch = false
vim.opt.incsearch = true

vim.opt.termguicolors = true

vim.opt.scrolloff = 8
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")

vim.opt.updatetime = 50

-- vim.opt.colorcolumn = "80"
vim.opt.cursorcolumn = false
vim.opt.cursorline = true

-- LSP Server to use for PHP.
-- Set to "intelephense" to use intelephense instead of phpactor.
vim.g.lazyvim_php_lsp = "intelephense"

-- Set EOL to \n (Unix-style)
vim.opt.fileformat = "unix"

-- Show hidden whitespace characters
vim.opt.list = true
vim.opt.listchars = {
	-- space = "·", -- Show spaces as a middle dot
	tab = "→ ", -- Show tabs as an arrow followed by a space
	trail = "•", -- Show trailing spaces as a bullet
	extends = "❯", -- Show character when the line extends beyond the window
	precedes = "❮", -- Show character when there is text before the start of the window
	nbsp = "␣", -- Show non-breaking spaces as a symbol
	-- eol = "↵", -- Show EOL as a symbol
}

vim.opt.splitbelow = true
vim.opt.splitright = true

vim.opt.clipboard = "unnamedplus"

-- Yank to the local macOS clipboard AND, via OSC 52, to the clipboard of the machine
-- the terminal is displayed on. That way a yank on the Mac mini (reached remotely
-- from the MacBook) also lands in the MacBook's clipboard.
-- Paste stays on pbpaste: reading the clipboard over OSC 52 makes terminals ask
-- for permission, and Cmd-V covers pasting from the viewing machine.
if vim.fn.executable("pbcopy") == 1 then
	local function copy(reg)
		local osc52 = require("vim.ui.clipboard.osc52").copy(reg)
		return function(lines, regtype)
			vim.fn.system({ "pbcopy" }, table.concat(lines, "\n"))
			osc52(lines, regtype)
		end
	end
	vim.g.clipboard = {
		name = "pbcopy + OSC 52",
		copy = { ["+"] = copy("+"), ["*"] = copy("*") },
		paste = { ["+"] = { "pbpaste" }, ["*"] = { "pbpaste" } },
	}
elseif vim.fn.executable("xclip") + vim.fn.executable("xsel") + vim.fn.executable("wl-copy") == 0 then
	-- Headless Linux box (the Pi): no system clipboard, so yank only via OSC 52 and
	-- let p return the last yank made in this Neovim.
	local last = { ["+"] = { {}, "v" }, ["*"] = { {}, "v" } }
	local function copy(reg)
		local osc52 = require("vim.ui.clipboard.osc52").copy(reg)
		return function(lines, regtype)
			last[reg] = { lines, regtype }
			osc52(lines, regtype)
		end
	end
	local function paste(reg)
		return function()
			return last[reg]
		end
	end
	vim.g.clipboard = {
		name = "OSC 52",
		copy = { ["+"] = copy("+"), ["*"] = copy("*") },
		paste = { ["+"] = paste("+"), ["*"] = paste("*") },
	}
end

vim.opt.virtualedit = "block"
vim.g.lazyvim_picker = "snacks"

-- vim.o.winborder = "rounded"
-- vim.o.winborder = "bold"

vim.diagnostic.config({
	virtual_text = true,
	-- 	virtual_lines = { current_line = true },
	jump = {
		float = true,
	},
	underline = true,
	update_in_insert = false,
	float = {
		-- border = "rounded",
	},
})

-- Plugins and treesitter parsers, installed with Neovim's built-in vim.pack.
-- Versions are pinned in nvim-pack-lock.json (next to init.lua); commit it.
-- Language servers, formatters and linters come from mise (~/.config/mise/config.toml).
local M = {}

local function gh(repo)
	return "https://github.com/" .. repo
end

M.specs = {
	{ src = gh("nvim-mini/mini.nvim") },
	-- A release tag lets blink.cmp download its prebuilt fuzzy matcher.
	{ src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") },
	{ src = gh("rafamadriz/friendly-snippets") },
	{ src = gh("stevearc/conform.nvim") },
	{ src = gh("mfussenegger/nvim-lint") },
	{ src = gh("neovim/nvim-lspconfig") },
	{ src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
	{ src = gh("nvim-treesitter/nvim-treesitter-context") },
	-- Queries for mini.ai's function/class/block text objects.
	{ src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" },
	{ src = gh("b0o/SchemaStore.nvim") },
	{ src = gh("folke/which-key.nvim") },
}

-- Built with the tree-sitter CLI and a C compiler (mise tree-sitter, build-essential/Xcode CLT).
M.parsers = {
	"bash", "css", "diff", "dockerfile", "git_config", "git_rebase", "gitcommit", "gitignore",
	"go", "gomod", "gosum", "html", "javascript", "jsdoc", "json", "lua", "luadoc", "make",
	"markdown", "markdown_inline", "nix", "python", "query", "regex", "rust", "sql", "toml",
	"tsx", "typescript", "vim", "vimdoc", "xml", "yaml",
}

-- Interactive startup installs in the background; bootstrap waits for the same queue.
function M.setup(opts)
	vim.pack.add(M.specs, { confirm = false })
	local sync = opts and opts.sync
	if not sync and vim.fn.executable("tree-sitter") ~= 1 then
		return
	end

	local ts = require("nvim-treesitter")
	local installed = ts.get_installed()
	local missing = vim.tbl_filter(function(p)
		return not vim.list_contains(installed, p)
	end, M.parsers)
	if #missing > 0 then
		-- Avoid competing C compilers on memory-limited hosts.
		local task = ts.install(missing, { max_jobs = 1 })
		if sync then
			assert(task:wait(600000), "Failed to install Treesitter parsers")
		end
	end
end

return M

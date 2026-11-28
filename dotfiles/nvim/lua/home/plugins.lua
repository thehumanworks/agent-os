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

local function missing_parsers()
	local ok, ts = pcall(require, "nvim-treesitter")
	if not ok then
		return nil, {}
	end
	local installed = ts.get_installed()
	return ts, vim.tbl_filter(function(p)
		return not vim.list_contains(installed, p)
	end, M.parsers)
end

function M.setup()
	vim.pack.add(M.specs, { confirm = false })
	-- Missing parsers install in the background; buffers pick them up once built.
	local ts, missing = missing_parsers()
	if ts and #missing > 0 and vim.fn.executable("tree-sitter") == 1 then
		ts.install(missing)
	end
end

-- Headless install used by `mise bootstrap` (task bootstrap:nvim). Safe to rerun.
function M.sync()
	local ts, missing = missing_parsers()
	if ts and #missing > 0 then
		ts.install(missing):wait(600000)
	end
end

return M

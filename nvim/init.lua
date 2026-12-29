vim.g.mapleader = " "

vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.undofile = true
vim.opt.scrolloff = 5
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.clipboard:append("unnamedplus")
vim.opt.colorcolumn = "90"
vim.opt.termguicolors = true
vim.opt.completeopt = { "menuone", "noselect", "popup" }

vim.keymap.set("i", "jk", "<Esc>", { desc = "Leave insert mode" })
vim.keymap.set("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
vim.keymap.set("n", "<leader>e", "<Cmd>Explore<CR>", { desc = "Browse files" })

vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/rebelot/kanagawa.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/nvim-mini/mini.surround",
  "https://github.com/nvim-treesitter/nvim-treesitter",
})

require("kanagawa").setup({ background = { dark = "wave", light = "lotus" } })
vim.cmd.colorscheme("kanagawa")

require("which-key").setup({
  icons = { mappings = false },
  spec = { { "<leader>g", group = "Git" } },
})

require("mini.surround").setup({
  mappings = {
    add = "ys",
    delete = "ds",
    replace = "cs",
    find = "",
    find_left = "",
    highlight = "",
  },
})

vim.treesitter.language.register("javascript", "javascriptreact")
vim.treesitter.language.register("tsx", "typescriptreact")

vim.api.nvim_create_autocmd("FileType", {
  desc = "Enable Tree-sitter highlighting when the parser is installed",
  pattern = { "go", "rust", "python", "javascript", "javascriptreact", "typescript", "typescriptreact" },
  callback = function(event)
    local language = vim.treesitter.language.get_lang(event.match)
    if vim.treesitter.language.add(language) then
      vim.treesitter.start(event.buf, language)
    end
  end,
})

local fzf = require("fzf-lua")
fzf.register_ui_select()
vim.keymap.set("n", "<leader>f", fzf.files, { desc = "Find files" })
vim.keymap.set("n", "<leader>/", fzf.live_grep, { desc = "Search file contents" })
vim.keymap.set("n", "<leader>b", fzf.buffers, { desc = "Find open buffers" })
vim.keymap.set("n", "<leader>s", fzf.lsp_document_symbols, { desc = "Find document symbols" })
vim.keymap.set("n", "<leader>d", fzf.diagnostics_workspace, { desc = "Find diagnostics" })

local conform = require("conform")
conform.setup({
  formatters_by_ft = {
    go = { "gofmt" },
    rust = { "rustfmt" },
    python = { "ruff_format" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
  },
})
vim.keymap.set("n", "<leader>=", function()
  conform.format({ async = true })
end, { desc = "Format buffer" })

require("gitsigns").setup({
  on_attach = function(bufnr)
    local gitsigns = require("gitsigns")
    vim.keymap.set("n", "[h", function()
      gitsigns.nav_hunk("prev")
    end, { buffer = bufnr, desc = "Previous Git hunk" })
    vim.keymap.set("n", "]h", function()
      gitsigns.nav_hunk("next")
    end, { buffer = bufnr, desc = "Next Git hunk" })
    vim.keymap.set("n", "<leader>gp", gitsigns.preview_hunk, { buffer = bufnr, desc = "Preview Git hunk" })
  end,
})

vim.diagnostic.config({ severity_sort = true, virtual_text = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client.name == "ruff" then
      -- ty provides Python hover and documentation.
      client.server_capabilities.hoverProvider = false
    end
    if client:supports_method("textDocument/completion", event.buf) then
      vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
      vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get, {
        buffer = event.buf,
        desc = "Trigger completion",
      })
    end

    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = event.buf, desc = "Go to definition" })
    vim.keymap.set("n", "grr", fzf.lsp_references, { buffer = event.buf, desc = "Find references" })
  end,
})

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
      cargo = { targetDir = true },
    },
  },
})
vim.lsp.enable({ "gopls", "rust_analyzer", "ty", "ruff", "tsc" })

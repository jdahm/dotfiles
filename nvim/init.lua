vim.g.mapleader = " "

vim.opt.number = true
vim.opt.signcolumn = "yes"
vim.opt.laststatus = 3
vim.opt.statusline = [[%<%f %h%m%r%=%{get(b:, 'gitsigns_head', '')} %l:%c ]]
vim.opt.undofile = true
vim.opt.scrolloff = 5
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = "split"
vim.opt.clipboard:append("unnamedplus")
vim.opt.colorcolumn = "90"
vim.opt.termguicolors = true
vim.opt.completeopt = { "menuone", "noselect", "popup" }

vim.filetype.add({
  pattern = {
    [".*/git/config"] = "gitconfig",
    [".*/git/macos"] = "gitconfig",
  },
})

vim.keymap.set("i", "jk", "<Esc>", { desc = "Leave insert mode" })
vim.keymap.set("n", "<Esc>", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
vim.keymap.set("n", "<leader>u", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd.Undotree()
end, { desc = "Toggle undo tree" })

vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/stevearc/conform.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/NeogitOrg/neogit",
  "https://github.com/linrongbin16/gitlinker.nvim",
  "https://github.com/rebelot/kanagawa.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/nvim-mini/mini.surround",
  "https://github.com/nvim-mini/mini.splitjoin",
  "https://github.com/nvim-treesitter/nvim-treesitter",
  "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
  "https://github.com/stevearc/oil.nvim",
  "https://github.com/vim-test/vim-test",
  "https://github.com/esmuellert/codediff.nvim",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/georgeguimaraes/review.nvim",
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/pwntester/octo.nvim",
})

vim.api.nvim_create_user_command("PackUpdateAged", function(opts)
  require("pack-update-aged").run(opts.args)
end, { nargs = "?", desc = "Review plugin commits at least seven days old by default" })

require("kanagawa").setup({ background = { dark = "wave", light = "lotus" } })
vim.cmd.colorscheme("kanagawa")

require("oil").setup({ columns = {} })
vim.keymap.set("n", "<leader>e", "<Cmd>Oil<CR>", { desc = "Browse files with Oil" })

require("which-key").setup({
  icons = { mappings = false },
  spec = {
    { "<leader>g", group = "Git" },
    { "<leader>t", group = "Tests" },
  },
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

require("mini.splitjoin").setup()

require("nvim-treesitter-textobjects").setup({})

vim.api.nvim_create_autocmd("FileType", {
  desc = "Enable Tree-sitter highlighting, text objects, and motions",
  pattern = { "go", "rust", "python", "javascript", "javascriptreact", "typescript", "typescriptreact" },
  callback = function(event)
    local language = vim.treesitter.language.get_lang(event.match)
    if not vim.treesitter.language.add(language) then
      return
    end
    vim.treesitter.start(event.buf, language)

    for _, binding in ipairs({
      { "af", "@function.outer", "Around function" },
      { "if", "@function.inner", "Inside function" },
      { "ac", "@class.outer", "Around class" },
      { "ic", "@class.inner", "Inside class" },
    }) do
      local key, capture, desc = unpack(binding)
      vim.keymap.set({ "x", "o" }, key, function()
        require("nvim-treesitter-textobjects.select").select_textobject(capture, "textobjects")
      end, { buffer = event.buf, desc = desc })
    end

    for _, binding in ipairs({
      { "]m", "goto_next_start", "@function.outer", "Next function" },
      { "[m", "goto_previous_start", "@function.outer", "Previous function" },
      { "]]", "goto_next_start", "@class.outer", "Next class" },
      { "[[", "goto_previous_start", "@class.outer", "Previous class" },
    }) do
      local key, motion, capture, desc = unpack(binding)
      vim.keymap.set({ "n", "x", "o" }, key, function()
        require("nvim-treesitter-textobjects.move")[motion](capture, "textobjects")
      end, { buffer = event.buf, desc = desc })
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

vim.g["test#strategy"] = "neovim"
vim.g["test#neovim#start_normal"] = 1
vim.keymap.set("n", "<leader>tn", "<Cmd>TestNearest<CR>", { desc = "Run nearest test" })
vim.keymap.set("n", "<leader>tf", "<Cmd>TestFile<CR>", { desc = "Run tests for current file" })
vim.keymap.set("n", "<leader>tl", "<Cmd>TestLast<CR>", { desc = "Rerun last test command" })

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

require("neogit").setup()
vim.keymap.set("n", "<leader>gg", "<Cmd>Neogit<CR>", { desc = "Open Git status" })

require("gitlinker").setup()
vim.keymap.set({ "n", "x" }, "<leader>gy", "<Cmd>GitLink<CR>", { desc = "Copy Git permalink" })

require("review").setup()
vim.keymap.set("n", "<leader>gr", "<Cmd>Review<CR>", { desc = "Review working tree" })
vim.keymap.set("n", "<leader>gB", "<Cmd>Review branch<CR>", { desc = "Pick a branch to review" })
vim.keymap.set("n", "<leader>gs", ":<C-u>Review commits<Space>", { desc = "Review a commit by SHA or ref" })

require("octo").setup({
  picker = "fzf-lua",
  file_panel = { icons = false },
})
vim.keymap.set("n", "<leader>gP", function()
  vim.ui.input({ prompt = "GitHub PR number: " }, function(input)
    local number = vim.trim(input or "")
    if number == "" then
      return
    end
    if not number:match("^[1-9]%d*$") then
      vim.notify("Enter a positive PR number", vim.log.levels.WARN)
      return
    end
    vim.cmd.Octo({ "pr", "edit", number })
  end)
end, { desc = "Open GitHub PR by number" })

vim.diagnostic.config({ severity_sort = true, virtual_text = { current_line = true } })
vim.keymap.set("n", "<leader>D", function()
  vim.diagnostic.open_float({ scope = "line" })
end, { desc = "Show line diagnostics" })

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
vim.lsp.config("mise", {
  root_dir = function(bufnr, on_dir)
    local path = vim.fs.normalize(vim.api.nvim_buf_get_name(bufnr))
    local name = vim.fs.basename(path)
    if name:match("^%.?mise%.toml$")
      or name:match("^%.?mise%..+%.toml$")
      or path:match("/%.?mise/config%.toml$")
      or path:match("/%.?mise/config%..+%.toml$")
      or path:match("/%.?mise/conf%.d/[^/]+%.toml$")
    then
      on_dir(vim.fs.dirname(path))
    end
  end,
})

vim.lsp.enable({ "gopls", "rust_analyzer", "ty", "ruff", "tsc", "mise" })

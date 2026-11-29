return {
  { -- Highlight, edit, and navigate code
    "nvim-treesitter/nvim-treesitter",
    -- `main` is an incompatible rewrite without `nvim-treesitter.configs`.
    branch = "master",
    build = ":TSUpdate",
    main = "nvim-treesitter.configs",
    -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
    opts = {
      ensure_installed = {
        "bash",
        "diff",
        "go",
        "gomod",
        "gosum",
        "html",
        "javascript",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "sql",
        "terraform",
        "toml",
        "typescript",
        "vim",
        "vimdoc",
      },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    },
    config = function(_, opts)
      -- A failed parser install throws inside the FileType autocmd chain,
      -- which also stops LSP servers from attaching.
      if not require("util").has({ "cc", "gcc", "clang", "zig" }) then
        opts.ensure_installed = {}
        opts.auto_install = false
        vim.notify("No C compiler found: treesitter parsers will not install", vim.log.levels.WARN)
      end
      require("nvim-treesitter.configs").setup(opts)

      -- Folding
      vim.opt.foldmethod = "expr"
      vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
      vim.opt.foldlevel = 99
      vim.opt.foldlevelstart = 99
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = "BufReadPost",
    opts = {
      mode = "cursor",
      max_lines = 3,
    },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
    },
  },
}

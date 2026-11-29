local has = require("util").has

local tools = {
  binary = { "lua-language-server", "stylua", "terraform-ls", "ruff" },
  npm = { "vtsls", "eslint-lsp", "prettier" },
  pypi = { "basedpyright", "sqlfmt" },
}

return {
  {
    "mason-org/mason.nvim",
    dependencies = {
      "WhoIsSethDaniel/mason-tool-installer.nvim",
      { "j-hui/fidget.nvim", opts = {} },
      "saghen/blink.cmp",
    },
    opts = {},
    config = function()
      require("mason").setup()

      local installer = require("mason-tool-installer")
      local function install(ensure_installed)
        installer.setup({ ensure_installed = ensure_installed, run_on_start = false })
        installer.check_install(false)
      end

      local ensure_installed = vim.list_extend({}, tools.binary)
      if has("npm") then
        vim.list_extend(ensure_installed, tools.npm)
      end
      if not has("python3") then
        install(ensure_installed)
        return
      end

      -- Mason's pypi installer needs `venv`, which some distros package separately.
      -- Probed async because spawning python3 costs ~150ms of startup.
      vim.system(
        { "python3", "-c", "import ensurepip" },
        {},
        vim.schedule_wrap(function(result)
          if result.code == 0 then
            vim.list_extend(ensure_installed, tools.pypi)
          end
          install(ensure_installed)
        end)
      )
    end,
  },
}

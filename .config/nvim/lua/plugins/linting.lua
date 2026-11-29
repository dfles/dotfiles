local has = require("util").has
local venv = os.getenv("VIRTUAL_ENV")

return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters_by_ft = {
        python = { "ruff", "mypy" },
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft

      -- Prefer the venv's mypy/ruff so they see the project's dependencies
      if venv then
        for _, name in ipairs({ "mypy", "ruff" }) do
          local venv_cmd = venv .. "/bin/" .. name
          if has(venv_cmd) then
            lint.linters[name].cmd = venv_cmd
          end
        end
      end

      local function is_available(name)
        local linter = lint.linters[name]
        if type(linter) == "function" then
          linter = linter()
        end
        local cmd = linter.cmd
        if type(cmd) == "function" then
          cmd = cmd()
        end
        return has(cmd)
      end

      -- mypy's default parser requires a trailing [error-code], which
      -- reveal_type / note lines lack, so they get dropped.
      local parser = require("lint.parser")
      local note_parser = parser.from_pattern(
        "([^:]+):(%d+):(%d+):(%d+):(%d+): (note): (.*)",
        { "file", "lnum", "col", "end_lnum", "end_col", "severity", "message" },
        { note = vim.diagnostic.severity.HINT },
        { source = "mypy" },
        { end_col_offset = 0 }
      )
      local default_parser = lint.linters.mypy.parser
      lint.linters.mypy.parser = function(output, bufnr, linter_cwd)
        local diags = default_parser(output, bufnr, linter_cwd)
        vim.list_extend(diags, note_parser(output, bufnr, linter_cwd))
        return diags
      end

      -- Create autocommand to trigger linting
      vim.api.nvim_create_autocmd({ "BufWritePost", "BufEnter", "InsertLeave" }, {
        group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
        callback = function()
          local names = lint._resolve_linter_by_ft(vim.bo.filetype)
          lint.try_lint(vim.tbl_filter(is_available, names))
        end,
      })
    end,
  },
}

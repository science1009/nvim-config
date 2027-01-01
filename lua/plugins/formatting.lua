-- 将手动格式化集中到 Conform，并让 LSP 作为兜底。
return {
  {
    "stevearc/conform.nvim",
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({
            async = true,
            lsp_format = "fallback",
          })
        end,
        mode = { "n", "v" },
        desc = "格式化缓冲区",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        markdown = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        python = { "ruff_format" },
        toml = { "taplo" },
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
      -- 保持手动触发，避免保存时改写文件。
      format_on_save = false,
    },
  },
}

-- 独立返回主题配置，方便以后替换。
return {
  {
    -- 使用持续维护的 Catppuccin 主题，并默认选择易读的深色风格。
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    lazy = false,
    opts = {
      -- 选择内置最深色风格，适合长时间编码。
      flavour = "mocha",
      -- 保持背景不透明，确保浮动窗口清晰可读。
      transparent_background = false,
      -- 让常用界面插件使用同一套配色。
      integrations = {
        cmp = true,
        gitsigns = true,
        mason = true,
        nvimtree = true,
        telescope = true,
        treesitter = true,
      },
      custom_highlights = function(colors)
        return {
          FloatBorder = { fg = colors.overlay0, bg = colors.mantle },
          TelescopeSelection = { link = "PmenuSel" },
        }
      end,
    },
    config = function(_, opts)
      -- 先应用 Catppuccin 选项，再启用主题。
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },
}

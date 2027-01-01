local function project_name()
  local root = vim.fn.getcwd(-1, -1)
  local name = vim.fs.basename(root)
  -- 根目录没有名称；状态栏里的百分号需要转义。
  return ((name == "" and root or name):gsub("%%", "%%%%"))
end

-- 将状态栏和图标插件放在独立 UI 模块中返回。
return {
  {
    -- 显示模式、文件、诊断、Git 状态和光标位置。
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    dependencies = {
      -- 有 Nerd Font 时允许 lualine 渲染图标。
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      -- 复用当前 Catppuccin 配色，不硬编码颜色。
      options = {
        theme = "catppuccin-nvim",
        globalstatus = true,
        section_separators = { left = "", right = "" },
        component_separators = { left = "│", right = "│" },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { project_name, "branch" },
        lualine_c = { { "filename", path = 1 } },
        lualine_x = { "diagnostics", "filetype" },
        lualine_y = {},
        lualine_z = { "location" },
      },
    },
  },
}

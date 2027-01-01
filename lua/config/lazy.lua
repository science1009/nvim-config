-- lazy.nvim 缺失时，将它安装到 Neovim 数据目录。
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

-- 使用 lazy.nvim 的 stable 分支，保持插件管理行为稳定。
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    lazyrepo,
    lazypath,
  })

  -- 克隆失败时停止启动，不隐藏损坏的安装结果。
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { output, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

-- 导入插件配置前，将 lazy.nvim 放到 runtimepath 最前面。
vim.opt.rtp:prepend(lazypath)

-- 从模块化的 lua/plugins 目录加载所有插件声明。
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },

  -- 只有启动顺序需要时，才允许插件配置选择提前加载。
  defaults = {
    lazy = true,
  },

  -- 第一次同步插件时安装配置的主题。
  install = {
    colorscheme = { "catppuccin" },
  },

  -- 启动时不检查网络更新；需要时手动执行 :Lazy check。
  checker = {
    enabled = false,
  },

  -- 日常编辑时不显示文件变化通知。
  change_detection = {
    notify = false,
  },

  -- 当前没有插件使用 LuaRocks，因此跳过可选的 rock 支持检查。
  rocks = {
    enabled = false,
  },
})

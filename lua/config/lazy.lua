local legacy = vim.fn.has("nvim-0.12") == 0
local root = vim.fn.stdpath("data") .. (legacy and "/lazy-legacy" or "/lazy")
local lockfile = vim.fn.stdpath("config") .. (legacy and "/lazy-lock-legacy.json" or "/lazy-lock.json")
local lazypath = root .. "/lazy.nvim"
local bootstrap = not vim.uv.fs_stat(lazypath)
local lock = (legacy or bootstrap) and vim.json.decode(table.concat(vim.fn.readfile(lockfile), "\n"))

if bootstrap then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--no-checkout",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Failed to clone lazy.nvim:\n" .. output)
  end

  output = vim.fn.system({ "git", "-C", lazypath, "checkout", "--detach", lock["lazy.nvim"].commit })
  if vim.v.shell_error ~= 0 then
    vim.fn.delete(lazypath, "rf")
    error("Failed to check out lazy.nvim:\n" .. output)
  end
end

vim.opt.rtp:prepend(lazypath)

local spec = { { import = "plugins" } }
if legacy then
  -- :Lazy sync 也不能更新到只支持新版 Neovim 的提交。
  for name, entry in pairs(lock) do
    spec[#spec + 1] = { name, branch = entry.branch, commit = entry.commit, optional = true }
  end
end

require("lazy").setup({
  spec = spec,
  root = root,
  lockfile = lockfile,

  -- 保留 Debian 的系统 runtimepath；自带的解析器位于 /usr/lib/nvim。
  performance = {
    rtp = { reset = not legacy },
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

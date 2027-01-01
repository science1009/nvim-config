-- 在 nvim-tree 接管文件浏览前禁用 netrw。
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- 在整个配置中使用 Space 作为主 leader 键。
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- 将常用编辑器选项集中到这里。
local opt = vim.opt

-- 同时显示绝对行号和相对行号，方便按距离移动。
opt.number = true
opt.relativenumber = true

-- 浏览较大文件时，让光标周围保留可见区域。
opt.scrolloff = 8
opt.sidescrolloff = 8

-- 让分屏按固定方向打开。
opt.splitbelow = true
opt.splitright = true

-- Lua 和配置文件使用空格缩进，每级缩进两列。
opt.expandtab = true
opt.shiftwidth = 2
opt.softtabstop = 2
opt.tabstop = 2

-- 改善搜索行为，但大写查询仍保持大小写敏感。
opt.ignorecase = true
opt.smartcase = true

-- 显示诊断信息，但不修改缓冲区文本。
opt.signcolumn = "yes"
opt.cursorline = true
opt.updatetime = 250

-- 启用颜色、鼠标支持和系统剪贴板。
opt.termguicolors = true
opt.mouse = "a"
opt.clipboard = "unnamedplus"

-- 0.10 没有全局浮窗边框选项，补全、诊断和悬浮文档分别设置。
if vim.fn.exists("+winborder") == 1 then
  opt.winborder = "rounded"
end

-- 默认不换行，除非用户明确开启换行。
opt.wrap = false

-- 保留撤销历史，同时关闭交换文件和备份文件。
opt.undofile = true
opt.backup = false
opt.writebackup = false
opt.swapfile = false

-- 显示补全菜单，但不强制插入选中项。
opt.completeopt = { "menu", "menuone", "noselect" }

-- 给 Leader 等多键映射留出一秒的按键间隔。
opt.timeoutlen = 1000

-- 关闭已修改缓冲区或退出 Neovim 前进行确认。
opt.confirm = true

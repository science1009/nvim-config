-- 统一快捷键声明格式，并为每个映射提供说明。
local map = vim.keymap.set

-- 在 Insert 模式用 jj 退出，同时保留普通 Escape 键。
map("i", "jj", "<Esc>", { desc = "退出 Insert 模式" })

-- 向下移动选中代码块，重新选中并重新缩进。
map("x", "<M-j>", ":m '>+1<CR>gv=gv", { desc = "向下移动选中代码块" })

-- 向上移动选中代码块，重新选中并重新缩进。
map("x", "<M-k>", ":m '<-2<CR>gv=gv", { desc = "向上移动选中代码块" })

-- 按下 < 或 > 后保持 Visual 选区。
map("x", "<", "<gv", { desc = "向左缩进选区" })
map("x", ">", ">gv", { desc = "向右缩进选区" })

-- 在 Normal 模式按 Escape 清除搜索高亮。
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "清除搜索高亮" })

-- 快速保存当前文件。
map("n", "<leader>w", "<cmd>write<CR>", { desc = "保存当前文件" })

-- 不输入命令行，直接关闭当前窗口。
map("n", "<leader>q", "<cmd>quit<CR>", { desc = "退出当前窗口" })

-- 打开 lazy.nvim 插件管理器。
map("n", "<leader>L", "<cmd>Lazy<CR>", { desc = "打开插件管理器" })

-- 使用 Ctrl 加 hjkl 在分屏之间移动。
map("n", "<C-h>", "<C-w>h", { desc = "聚焦左侧分屏" })
map("n", "<C-j>", "<C-w>j", { desc = "聚焦下方分屏" })
map("n", "<C-k>", "<C-w>k", { desc = "聚焦上方分屏" })
map("n", "<C-l>", "<C-w>l", { desc = "聚焦右侧分屏" })

-- 使用 Alt 加 hjkl 调整当前分屏大小。
map("n", "<M-h>", "<cmd>vertical resize -2<CR>", { desc = "缩小分屏宽度" })
map("n", "<M-l>", "<cmd>vertical resize +2<CR>", { desc = "增大分屏宽度" })
map("n", "<M-j>", "<cmd>resize -2<CR>", { desc = "缩小分屏高度" })
map("n", "<M-k>", "<cmd>resize +2<CR>", { desc = "增大分屏高度" })

-- 跳转搜索结果时，让当前行保持居中。
map("n", "n", "nzzzv", { desc = "下一个搜索结果" })
map("n", "N", "Nzzzv", { desc = "上一个搜索结果" })

-- 跳到诊断并显示详情，不打开额外列表。
local function jump_diagnostic(count)
  if vim.fn.has("nvim-0.12") == 1 then
    vim.diagnostic.jump({
      count = count,
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
      end,
    })
  elseif vim.diagnostic.jump then
    vim.diagnostic.jump({ count = count, float = true })
  else
    local jump = count > 0 and vim.diagnostic.goto_next or vim.diagnostic.goto_prev
    -- 0.10 延迟打开浮窗，期间若切换窗口会从错误的光标位置取行。
    jump({ float = false })
    vim.diagnostic.open_float({ scope = "cursor", focus = false })
  end
end

map("n", "]d", function()
  jump_diagnostic(1)
end, { desc = "下一个诊断" })
map("n", "[d", function()
  jump_diagnostic(-1)
end, { desc = "上一个诊断" })

-- 用原生 quickfix 显示诊断，不覆盖搜索结果或其他来源的列表。
local function toggle_diagnostics(scope)
  local qf = vim.fn.getqflist({ context = 0, winid = 0 })
  local active_scope = type(qf.context) == "table" and qf.context.workbench_diagnostics
  if active_scope == scope and qf.winid ~= 0 then
    vim.cmd.cclose()
    return
  end

  local diagnostics, title
  if scope == "project" then
    local root = vim.fn.getcwd(-1, -1)
    title = "项目问题：" .. root
    root = vim.fs.normalize(root, { expand_env = false })
    local prefix = root:sub(-1) == "/" and root or root .. "/"
    diagnostics = vim.tbl_filter(function(diagnostic)
      local buf = diagnostic.bufnr
      local name = vim.api.nvim_buf_get_name(buf)
      if vim.bo[buf].buftype ~= "" or name == "" then
        return false
      end
      name = vim.fs.normalize(name, { expand_env = false })
      return name == root or vim.startswith(name, prefix)
    end, vim.diagnostic.get())
  else
    local buf = vim.api.nvim_get_current_buf()
    if vim.api.nvim_get_current_win() == qf.winid then
      local previous = vim.fn.win_getid(vim.fn.winnr("#"))
      if previous ~= 0 then
        buf = vim.api.nvim_win_get_buf(previous)
      end
    end
    title = "当前文件问题"
    diagnostics = vim.diagnostic.get(buf)
  end

  if #diagnostics == 0 then
    vim.notify(title .. " · 没有已报告的诊断")
    return
  end

  vim.fn.setqflist({}, active_scope and "r" or " ", {
    context = { workbench_diagnostics = scope },
    title = title,
    items = vim.diagnostic.toqflist(diagnostics),
  })
  vim.cmd("botright copen 8")
end

map("n", "<leader>dd", function()
  toggle_diagnostics("buffer")
end, { desc = "切换当前文件问题面板" })
map("n", "<leader>dp", function()
  toggle_diagnostics("project")
end, { desc = "切换项目问题面板" })

-- 浏览 Git hunk，并提供最常用的 hunk 操作。
map("n", "]c", function()
  require("gitsigns").next_hunk()
end, { desc = "下一个 Git hunk" })
map("n", "[c", function()
  require("gitsigns").prev_hunk()
end, { desc = "上一个 Git hunk" })
map("n", "<leader>hs", function()
  require("gitsigns").stage_hunk()
end, { desc = "暂存 Git hunk" })
map("n", "<leader>hr", function()
  require("gitsigns").reset_hunk()
end, { desc = "重置 Git hunk" })


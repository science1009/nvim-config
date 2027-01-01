-- 将用户自动命令分组，重新加载时可安全替换。
local group = vim.api.nvim_create_augroup("user_config", { clear = true })

vim.api.nvim_create_autocmd("VimLeavePre", {
  group = group,
  callback = function()
    local cwd_file = vim.env.NVIM_CWD_FILE
    if not cwd_file or cwd_file == "" then
      return
    end

    vim.fn.writefile({ vim.fn.getcwd(-1, -1) }, cwd_file)
  end,
})

-- 短暂高亮复制文本，让 yank 操作有明显反馈。
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    local hl = vim.hl or vim.highlight
    local highlight_yank = hl.hl_op or hl.on_yank
    highlight_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})

-- 允许 q 关闭临时帮助和诊断窗口，不影响文件。
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "help", "qf", "lspinfo", "checkhealth" },
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<CR>", {
      buffer = args.buf,
      silent = true,
      desc = "关闭临时窗口",
    })
  end,
})

-- 从任意启动目录选择项目根目录，并同步 Neovim 工作目录。
local function choose_project_root()
  vim.ui.input({
    prompt = "项目目录: ",
    default = vim.fn.fnamemodify(vim.fn.getcwd(-1, -1), ":p"),
    completion = "dir",
  }, function(input)
    if not input or input == "" then
      return
    end

    local path = vim.fn.fnamemodify(vim.fn.expand(input), ":p")
    if vim.fn.isdirectory(path) ~= 1 then
      vim.notify("目录不存在: " .. path, vim.log.levels.ERROR)
      return
    end

    vim.cmd("cd " .. vim.fn.fnameescape(path))

    local tree = require("nvim-tree.api").tree
    if not tree.is_visible() then
      tree.open({ path = path })
    end
  end)
end

local tree_opened = false

local function toggle_project_tree()
  local tree = require("nvim-tree.api").tree
  -- 首次打开时使用全局项目目录，后续保留文件树的展开状态。
  local path = not tree_opened and vim.fn.getcwd(-1, -1) or nil
  tree.toggle({ path = path })
end

local function search_project(picker)
  return function()
    require("telescope.builtin")[picker]({ cwd = vim.fn.getcwd(-1, -1) })
  end
end

local function telescope_target()
  if vim.bo.filetype ~= "NvimTree" then
    return 0
  end

  -- 从侧栏发起搜索时，把选中的文件打开到编辑区。
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].buftype == "" and vim.api.nvim_win_get_config(win).relative == "" then
      return win
    end
  end
  vim.cmd("rightbelow vnew")
  return 0
end

local legacy_treesitter = vim.fn.has("nvim-0.12") == 0

local function has_parser_compiler()
  return vim.iter(require("nvim-treesitter.install").compilers):any(function(compiler)
    return type(compiler) == "string" and vim.fn.executable(compiler) == 1
  end)
end

-- 将编辑器和导航插件集中在一个可扩展模块中返回。
return {
  {
    -- 提供文件、缓冲区、帮助和文本模糊搜索。
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    keys = {
      -- 按名称搜索项目文件。
      { "<leader>ff", search_project("find_files"), desc = "查找项目文件" },
      -- 使用 ripgrep 搜索项目文本。
      { "<leader>fg", search_project("live_grep"), desc = "搜索项目文本" },
      -- 切换到 Neovim 已打开的缓冲区。
      { "<leader>fb", "<cmd>Telescope buffers<CR>", desc = "查找缓冲区" },
      -- 搜索 Neovim 帮助标签。
      { "<leader>fh", "<cmd>Telescope help_tags<CR>", desc = "搜索帮助" },
    },
    dependencies = {
      -- Telescope 使用 plenary 提供通用 Lua 工具。
      "nvim-lua/plenary.nvim",
    },
    opts = {
      -- 将搜索框放在顶部，并保持布局紧凑。
      defaults = {
        layout_strategy = "horizontal",
        sorting_strategy = "ascending",
        layout_config = {
          prompt_position = "top",
        },
        file_ignore_patterns = { "%.git/" },
        get_selection_window = telescope_target,
      },
    },
    config = function(_, opts)
      -- 依赖加载后应用 Telescope 选项。
      require("telescope").setup(opts)
    end,
  },

  {
    -- 提供文件和目录树视图。
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFileToggle" },
    keys = {
      -- 切换项目文件浏览器。
      { "<leader>e", toggle_project_tree, desc = "切换文件树" },
      -- 从任意启动目录选择项目根目录。
      { "<leader>fp", choose_project_root, desc = "选择项目目录" },
    },
    dependencies = {
      -- 在文件树中显示文件类型图标。
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      -- 只定位当前文件，不因编辑项目外的文件而更换根目录。
      update_focused_file = { enable = true, update_root = { enable = false } },
      -- 保持浏览器足够窄，为编辑区保留空间。
      view = {
        width = 32,
        side = "left",
      },
      -- 折叠只有一个子目录的文件夹，减少视觉干扰。
      renderer = {
        group_empty = true,
        highlight_git = true,
      },
      -- 默认显示隐藏文件，方便编辑配置。
      filters = {
        dotfiles = false,
      },
      -- 打开文件后保持文件树打开。
      actions = {
        change_dir = {
          enable = true,
          global = true,
        },
        open_file = {
          quit_on_open = false,
        },
      },
    },
    config = function(_, opts)
      require("nvim-tree").setup(opts)
      local api = require("nvim-tree.api")
      api.events.subscribe(api.events.Event.TreeOpen, function()
        tree_opened = true
      end)

      -- 项目由全局目录决定，分屏或标签页的局部目录不影响文件树。
      local tree = api.tree
      local group = vim.api.nvim_create_augroup("user_project_tree", { clear = true })
      vim.api.nvim_create_autocmd("DirChanged", {
        group = group,
        pattern = "global",
        callback = function()
          if not vim.v.event.changed_window then
            tree.change_root(vim.v.event.cwd)
          end
        end,
      })
    end,
  },

  {
    -- 为常见配置文件安装并启用 Tree-sitter 解析器。
    "nvim-treesitter/nvim-treesitter",
    branch = legacy_treesitter and "master" or "main",
    lazy = false,
    build = legacy_treesitter and function()
      if has_parser_compiler() then
        require("nvim-treesitter.install").update({ with_sync = true })()
      end
    end or ":TSUpdate",
    opts = {
      -- 初始解析器集合覆盖常用语言，同时控制规模。
      ensure_installed = {
        "bash",
        "c",
        "cpp",
        "css",
        "html",
        "javascript",
        "json",
        "lua",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "toml",
        "typescript",
        "vim",
        "yaml",
      },
    },
    config = function(_, opts)
      if legacy_treesitter then
        -- 锁定的解析器自带生成好的 C 源码；没有编译器时仍使用 Neovim 自带的解析器。
        require("nvim-treesitter.configs").setup({
          ensure_installed = has_parser_compiler() and opts.ensure_installed or {},
          highlight = {
            enable = true,
            disable = function(lang)
              return not vim.tbl_contains(opts.ensure_installed, lang)
            end,
          },
        })
        return
      end

      local treesitter = require("nvim-treesitter")
      treesitter.setup()
      if vim.fn.executable("tree-sitter") == 1 then
        treesitter.install(opts.ensure_installed)
      end

      -- 按解析器语言匹配文件类型（例如 sh 使用 bash 解析器）。
      local languages = {}
      for _, lang in ipairs(opts.ensure_installed) do
        languages[lang] = true
      end
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local lang = vim.treesitter.language.get_lang(args.match)
          if languages[lang] then
            pcall(vim.treesitter.start, args.buf, lang)
          end
        end,
      })
    end,
  },

  {
    -- 在 Markdown 编辑时渲染标题、列表、引用和代码块。
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    keys = {
      -- 在原文与渲染视图之间切换。
      { "<leader>um", "<cmd>RenderMarkdown toggle<CR>", ft = "markdown", desc = "切换 Markdown 渲染" },
    },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      file_types = { "markdown" },
    },
  },

  {
    -- 在标记列显示新增、修改和删除的行。
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      -- 使用低干扰标记，不遮挡行号。
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
      },
      -- 默认关闭 blame 文本，避免污染所有缓冲区。
      current_line_blame = false,
    },
  },
}

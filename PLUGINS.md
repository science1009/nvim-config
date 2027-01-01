# Neovim 插件

本配置使用 `lazy.nvim` 管理插件，插件声明放在 `lua/plugins/`。
Debian 的 Neovim 0.10.4 使用 `debian` 分支；Arch/CachyOS 的新版 Neovim 使用 `main` 分支。Debian 兼容插件锁在 `lazy-lock-legacy.json`，插件、Tree-sitter 解析器和 Mason 工具与新版分开存放；两边快捷键相同。

学习文档：

- [中文键位总览](docs/neovim-keymaps-zh.md)
- [组合键专题](docs/neovim-combinations-zh.md)
- [退出后同步终端目录](docs/neovim-shell-zh.md)

- Debian 0.10.4：完整安装可用 `sudo apt install git curl unzip build-essential ripgrep`。配置中的 Tree-sitter 解析器带有生成好的源码，不需要额外安装 `tree-sitter` CLI；没有编译器时只使用系统已有的解析器。Mason 安装基于 Node.js 的语言服务器还需要 Node.js 和 npm。
- 新版 Neovim：安装 Tree-sitter 解析器需要 Git、C 编译器和 `tree-sitter` CLI。Arch Linux 可执行 `sudo pacman -S tree-sitter-cli`。Telescope 的实时搜索需要 `ripgrep`。

| 插件 | 用途 | 官方文档 |
| --- | --- | --- |
| `folke/lazy.nvim` | 插件管理、懒加载、锁文件和更新界面 | [lazy.nvim 文档](https://lazy.folke.io/) |
| `catppuccin/nvim` | 配色主题 | [Catppuccin for Neovim](https://github.com/catppuccin/nvim) |
| `nvim-telescope/telescope.nvim` | 文件、缓冲区、帮助和文本模糊搜索 | [Telescope README](https://github.com/nvim-telescope/telescope.nvim) |
| `nvim-lua/plenary.nvim` | Telescope 使用的通用 Lua 工具库 | [Plenary README](https://github.com/nvim-lua/plenary.nvim) |
| `nvim-tree/nvim-tree.lua` | 文件浏览器 | [nvim-tree README](https://github.com/nvim-tree/nvim-tree.lua) |
| `nvim-tree/nvim-web-devicons` | 文件类型图标 | [nvim-web-devicons README](https://github.com/nvim-tree/nvim-web-devicons) |
| `nvim-treesitter/nvim-treesitter` | 语法树、高亮和解析器管理 | [nvim-treesitter README](https://github.com/nvim-treesitter/nvim-treesitter) |
| `lewis6991/gitsigns.nvim` | Git 修改标记和 hunk 操作 | [gitsigns README](https://github.com/lewis6991/gitsigns.nvim) |
| `nvim-lualine/lualine.nvim` | 状态栏 | [lualine README](https://github.com/nvim-lualine/lualine.nvim) |
| `mason-org/mason.nvim` | LSP、格式化工具和其他工具的包管理器 | [Mason README](https://github.com/mason-org/mason.nvim) |
| `mason-org/mason-lspconfig.nvim` | Mason 与 LSP 配置的桥接 | [mason-lspconfig README](https://github.com/mason-org/mason-lspconfig.nvim) |
| `neovim/nvim-lspconfig` | Neovim 内置 LSP server 配置 | [nvim-lspconfig README](https://github.com/neovim/nvim-lspconfig) |
| `hrsh7th/nvim-cmp` | 补全引擎 | [nvim-cmp README](https://github.com/hrsh7th/nvim-cmp) |
| `windwp/nvim-autopairs` | 自动补齐引号和括号，光标留在中间 | [nvim-autopairs README](https://github.com/windwp/nvim-autopairs) |
| `hrsh7th/cmp-nvim-lsp` | LSP 补全来源 | [cmp-nvim-lsp README](https://github.com/hrsh7th/cmp-nvim-lsp) |
| `hrsh7th/cmp-buffer` | 当前缓冲区补全来源 | [cmp-buffer README](https://github.com/hrsh7th/cmp-buffer) |
| `hrsh7th/cmp-path` | 文件系统路径补全来源 | [cmp-path README](https://github.com/hrsh7th/cmp-path) |
| `L3MON4D3/LuaSnip` | 代码片段引擎 | [LuaSnip README](https://github.com/L3MON4D3/LuaSnip) |
| `saadparwaiz1/cmp_luasnip` | nvim-cmp 的 LuaSnip 来源 | [cmp_luasnip README](https://github.com/saadparwaiz1/cmp_luasnip) |
| `rafamadriz/friendly-snippets` | 通用 VS Code 代码片段 | [friendly-snippets README](https://github.com/rafamadriz/friendly-snippets) |
| `folke/lazydev.nvim` | Neovim Lua API 类型与补全 | [lazydev README](https://github.com/folke/lazydev.nvim) |
| `b0o/schemastore.nvim` | JSON/YAML schema 集合 | [SchemaStore README](https://github.com/b0o/schemastore.nvim) |
| `MeanderingProgrammer/render-markdown.nvim` | Markdown 原文内渲染 | [render-markdown README](https://github.com/MeanderingProgrammer/render-markdown.nvim) |
| `stevearc/conform.nvim` | 手动格式化与 LSP 回退 | [Conform README](https://github.com/stevearc/conform.nvim) |
| `ruff` / `taplo` | Python / TOML LSP | [Ruff](https://docs.astral.sh/ruff/) / [Taplo](https://taplo.tamas-feher.dev/) |

## 主要快捷键

| 模式 | 按键 | 功能 |
| --- | --- | --- |
| Insert | `jj` | 退出 Insert 模式 |
| Visual | `Alt+j` | 向下移动选中代码块 |
| Visual | `Alt+k` | 向上移动选中代码块 |
| Normal | `Space` | Leader 键 |
| Normal | `Space ff` | 查找文件 |
| Normal | `Space fg` | 搜索项目文本 |
| Normal | `Space e` | 切换文件树 |
| Normal | `Space fp` | 选择项目目录并切换文件树根目录 |
| Normal | `gd` / `K` | 跳转定义 / 查看悬浮文档 |
| Normal | `Space rn` | 重命名符号 |
| Normal | `Space cf` | 格式化缓冲区 |
| Normal | `Space um` | 切换 Markdown 渲染 |

## 首次启动

1. 将此目录放到 `:lua print(vim.fn.stdpath('config'))` 输出的路径，或复制目录内容。
2. 启动 Neovim，让 lazy.nvim 按对应锁文件安装插件。需要恢复到锁定版本时执行 `:Lazy restore`。旧版锁定提交不会被日常 `:Lazy sync` 升到不兼容版本。
3. 执行 `:Mason` 查看语言服务器安装状态；至少确认 `ruff` 和 `taplo` 已安装。
4. 需要格式化工具时，在 `:Mason` 中安装 `stylua`、`prettier`、`ruff`、`taplo`。
5. 执行 `:checkhealth lazy` 和 `:checkhealth`。
6. 希望退出后终端跟随项目目录时，按[目录同步说明](docs/neovim-shell-zh.md)加载 shell 函数。

## 本配置新增能力

- `nvim-autopairs`：Insert 模式自动补齐 `''`、`""`、`()`、`[]`、`{}`；再输入右侧符号会跳过已有的右侧，空符号对内按 Backspace 一起删除。
- 项目目录同步：文件树根目录与 Neovim 全局工作目录保持一致；加载 shell 函数后，退出时终端切换到该目录。
- `friendly-snippets`：LuaSnip 自动加载常用语言片段。
- `lazydev.nvim`：增强 `lua_ls` 对 `vim`、`vim.api`、`vim.uv` 的识别。
- `ruff`：Python 诊断与导入整理；`pyright` 继续负责类型分析。
- `taplo`：TOML 诊断与格式化。
- `schemastore.nvim`：为 JSON/YAML 自动提供社区 schema。
- `render-markdown.nvim`：Markdown 中按 `<Space>um` 切换渲染。
- `conform.nvim`：`<Space>cf` 手动格式化；无外部格式化器时回退到 LSP。

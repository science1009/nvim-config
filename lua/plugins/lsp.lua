-- 将 Mason 和内置 LSP 配置集中在独立模块中返回。
local servers = {
  -- 为当前配置提供 Lua 语言服务器。
  "lua_ls",
  -- 为常见脚本工作提供 Python 语言服务器。
  "pyright",
  -- TypeScript 和 JavaScript 语言服务器。
  "ts_ls",
  -- 为 shell 脚本提供 Bash 语言服务器。
  "bashls",
  -- 为结构化配置文件提供 JSON 语言服务器。
  "jsonls",
  -- 为 CI 和部署文件提供 YAML 语言服务器。
  "yamlls",
  -- Ruff 语言服务器：Python 诊断、导入整理和代码操作。
  "ruff",
  -- Taplo 语言服务器：TOML 诊断和格式化。
  "taplo",
}

-- 只有服务器附加后，才添加缓冲区级 LSP 快捷键。
local function on_attach(_, buffer)
  -- 为每个 LSP 快捷键提供可发现的说明。
  local map = function(mode, lhs, rhs, description)
    vim.keymap.set(mode, lhs, rhs, {
      buffer = buffer,
      silent = true,
      desc = description,
    })
  end

  -- 跳转到光标下符号的定义。
  map("n", "gd", vim.lsp.buf.definition, "LSP：跳转到定义")
  -- 跳转到光标下符号的声明。
  map("n", "gD", vim.lsp.buf.declaration, "LSP：跳转到声明")
  -- 显示光标下符号的文档。
  map("n", "K", vim.lsp.buf.hover, "LSP：显示悬浮文档")
  -- 列出光标下符号的引用。
  map("n", "gr", vim.lsp.buf.references, "LSP：列出引用")
  -- 在工作区中重命名光标下符号。
  map("n", "<leader>rn", vim.lsp.buf.rename, "LSP：重命名符号")
  -- 应用当前上下文中选中的代码操作。
  map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "LSP：执行代码操作")
end

-- 返回所有 LSP 相关插件配置。
return {
  {
    -- 不依赖外部包脚本，安装并管理语言服务器。
    "mason-org/mason.nvim",
    cmd = "Mason",
    opts = {
      -- 为 Mason 界面使用圆角边框。
      ui = {
        border = "rounded",
      },
    },
  },

  {
    -- 将 Mason 已安装的包连接到 Neovim LSP 配置。
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      -- 桥接配置运行前必须先加载 Mason。
      "mason-org/mason.nvim",
      -- 使用官方服务器配置集合。
      "neovim/nvim-lspconfig",
    },
    opts = {
      -- 只安装明确选择的基础服务器。
      ensure_installed = servers,
      -- 在下方显式启用服务器，保持启动行为可预测。
      automatic_enable = false,
    },
  },

  {
    -- 提供 Neovim 官方服务器配置集合。
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      -- 为每个 LSP 服务器使用支持补全的 capabilities。
      "hrsh7th/cmp-nvim-lsp",
      -- 配置服务器前确保 Mason 已加载。
      "mason-org/mason.nvim",
      -- 为 JSON 和 YAML 提供 SchemaStore 社区 schema。
      "b0o/schemastore.nvim",
    },
    config = function()
      -- 为每个已配置服务器添加补全 capabilities。
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- 保留标记和下划线，详情在跳转或打开问题面板时查看。
      vim.diagnostic.config({
        virtual_text = false,
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
      })

      -- 通过 Neovim 当前 LSP API 配置每个服务器。
      for _, server in ipairs(servers) do
        local server_opts = {
          capabilities = capabilities,
          on_attach = on_attach,
        }

        if server == "lua_ls" then
          server_opts.settings = {
            Lua = {
              runtime = {
                version = "LuaJIT",
                builtin = {
                  package = "enable",
                },
              },
              diagnostics = {
                globals = { "vim" },
              },
              workspace = {
                checkThirdParty = false,
                library = { vim.env.VIMRUNTIME },
              },
            },
          }
        elseif server == "jsonls" then
          server_opts.settings = {
            json = {
              schemas = require("schemastore").json.schemas(),
              validate = { enable = true },
            },
          }
        elseif server == "yamlls" then
          server_opts.settings = {
            yaml = {
              schemaStore = { enable = false, url = "" },
              schemas = require("schemastore").yaml.schemas(),
            },
          }
        end

        vim.lsp.config(server, server_opts)
      end

      -- 只启用本模块顶部列出的服务器。
      vim.lsp.enable(servers)
    end,
  },

  {
    -- 为 Neovim Lua API 提供懒加载类型信息。
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {},
  },
}

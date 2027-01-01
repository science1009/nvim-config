-- 将 Mason 和内置 LSP 配置集中在独立模块中返回。
local legacy = vim.fn.has("nvim-0.12") == 0
local has_winborder = vim.fn.exists("+winborder") == 1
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
      -- Mason 1 和 2 的安装记录格式不同。
      install_root_dir = legacy and vim.fn.stdpath("data") .. "/mason-legacy" or nil,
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
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "hrsh7th/cmp-nvim-lsp",
      "b0o/schemastore.nvim",
    },
    opts = {
      ensure_installed = servers,
      automatic_enable = false,
    },
    config = function(_, opts)
      -- Mason 1 需要在调用各服务器的 setup 前注册配置钩子。
      local mason_lsp = require("mason-lspconfig")
      mason_lsp.setup(opts)
      local lspconfig = legacy and require("lspconfig")
      local pending = {}
      -- 为每个已配置服务器添加补全 capabilities。
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- 保留标记和下划线，详情在跳转或打开问题面板时查看。
      vim.diagnostic.config({
        virtual_text = false,
        signs = true,
        underline = true,
        update_in_insert = false,
        severity_sort = true,
        float = not has_winborder and { border = "rounded" } or nil,
      })

      local handlers = not has_winborder and {
        ["textDocument/hover"] = vim.lsp.with(vim.lsp.handlers.hover, { border = "rounded" }),
        ["textDocument/signatureHelp"] = vim.lsp.with(vim.lsp.handlers.signature_help, { border = "rounded" }),
      } or nil
      for _, server in ipairs(servers) do
        local server_opts = {
          capabilities = capabilities,
          on_attach = on_attach,
          handlers = handlers,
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

        if legacy then
          local config = lspconfig[server]
          local cmd = config.config_def.default_config.cmd
          if vim.fn.executable(cmd[1]) == 0 then
            -- 等待 Mason 安装，避免首次打开文件时启动不存在的程序。
            pending[server] = vim.tbl_extend("force", server_opts, { autostart = true })
            server_opts.autostart = false
          end
          config.setup(server_opts)
        else
          vim.lsp.config(server, server_opts)
        end
      end

      if legacy then
        mason_lsp.setup_handlers({ function(server)
          if pending[server] then
            lspconfig[server].setup(pending[server])
            pending[server] = nil
          end
        end })
      else
        vim.lsp.enable(servers)
      end
    end,
  },

  {
    -- 为 Neovim Lua API 提供懒加载类型信息。
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {},
  },
}

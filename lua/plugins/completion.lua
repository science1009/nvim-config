-- 将补全和代码片段插件放在独立模块中返回。
return {
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    opts = {
      map_cr = false,
    },
  },

  {
    -- 提供 LSP、缓冲区和路径来源使用的补全菜单。
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      -- 将补全连接到内置 LSP 客户端。
      "hrsh7th/cmp-nvim-lsp",
      -- 补全当前缓冲区中已经出现的单词。
      "hrsh7th/cmp-buffer",
      -- 输入斜杠后补全文件系统路径。
      "hrsh7th/cmp-path",
      -- 展开代码片段，并在占位符之间跳转。
      "L3MON4D3/LuaSnip",
      -- 将 LuaSnip 代码片段提供给 nvim-cmp。
      "saadparwaiz1/cmp_luasnip",
      -- 提供 VS Code 格式的通用代码片段集合。
      "rafamadriz/friendly-snippets",
    },
    opts = function()
      -- 第一次进入 Insert 模式加载补全时才导入模块。
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      -- 懒加载 friendly-snippets，避免手写常用语言片段。
      require("luasnip.loaders.from_vscode").lazy_load()

      -- 返回一套便于扩展的补全策略。
      return {
        window = {
          completion = {
            border = "rounded",
            winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
          },
          documentation = { border = "rounded", winhighlight = "Normal:NormalFloat,FloatBorder:FloatBorder" },
        },
        snippet = {
          -- 通过 LuaSnip 展开 LSP 代码片段内容。
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          -- 只确认用户明确选中的补全项。
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          -- 自动补全关闭时，手动打开补全菜单。
          ["<C-Space>"] = cmp.mapping.complete(),
          -- 向前浏览补全项或代码片段字段。
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          -- 向后浏览补全项或代码片段字段。
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        -- 优先使用 LSP 结果，其次是代码片段、缓冲区单词和路径。
        sources = {
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        },
      }
    end,
    config = function(_, opts)
      -- 依赖加载后应用补全策略。
      require("cmp").setup(opts)
    end,
  },
}

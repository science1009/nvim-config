-- 在插件初始化前加载编辑器选项，并设置 Space 为 leader。
require("config.options")

-- 在 lazy.nvim 添加插件映射前加载核心快捷键。
require("config.keymaps")

-- 独立注册编辑器自动命令，避免和插件配置混在一起。
require("config.autocmds")

-- 引导 lazy.nvim，并导入 lua/plugins/ 下的插件配置。
require("config.lazy")

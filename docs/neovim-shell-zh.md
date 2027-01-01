# 退出 Neovim 后同步终端目录

加载本配置的 shell 函数后，在终端运行 `nvim`，用 `<Space>fp` 选择项目目录，再正常退出，终端就会切换到该项目目录。文件树中用 `<C-]>` / `-` 切换根目录，以及手动执行 `:cd`，也会同步。

Neovim 子进程无法直接改变父 shell 的目录，因此需要在 Bash 或 Zsh 中加载 [shell/nvim.sh](../shell/nvim.sh)。它在每次启动时创建独立临时文件；Neovim 退出前写入全局工作目录，shell 读取后执行 `cd`，最后删除临时文件。窗口局部的 `:lcd` 不会改变退出后使用的项目目录。

## 已经安装为独立副本时

如果 `~/.config/nvim` 是本仓库的独立副本，在本仓库根目录执行以下命令同步本次修改；其他个人插件文件会保留：

```sh
nvim_config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
mkdir -p "$nvim_config_dir/shell"
cp lua/config/autocmds.lua "$nvim_config_dir/lua/config/autocmds.lua"
cp lua/plugins/editor.lua "$nvim_config_dir/lua/plugins/editor.lua"
cp lua/plugins/completion.lua "$nvim_config_dir/lua/plugins/completion.lua"
cp shell/nvim.sh "$nvim_config_dir/shell/nvim.sh"
```

## 加载 shell 函数

在 `~/.zshrc`（Zsh）或 `~/.bashrc`（Bash）末尾加一行：

```sh
source "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/shell/nvim.sh"
```

新开终端即可生效。当前终端也可以直接执行上面这一行，无需重启。可以用 `type nvim` 确认它显示为 shell 函数。

重启 Neovim 后执行 `:Lazy install`，安装新增的 `nvim-autopairs`，等安装完成后重新打开 Neovim。

## 验证

1. 从任意目录运行 `nvim`。
2. 按 `<Space>fp`，选择另一个项目目录；`:pwd` 应显示该目录。
3. 用 `:qall` 退出，再在终端执行 `pwd`，应显示同一个目录。
4. 再打开 Neovim，进入 Insert 模式输入 `[`，应得到 `[|]`，`|` 表示光标；引号和其他括号同理。

目录同步适用于在加载了函数的交互 shell 中直接运行 `nvim`。`command nvim`、GUI 或其他程序通过 `$EDITOR` 启动的 Neovim 会绕过这个函数。没有通过函数启动时，Neovim 不会写入目录临时文件。

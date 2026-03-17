# Neovim Compile-mode

一个为Neovim实现的类似Emacs compile-mode的插件，提供强大的编译和错误跳转功能。

## 功能特性

- ✅ 执行任意shell命令并在专用缓冲区显示输出
- ✅ 支持多种编译器错误格式解析（gcc, clang, make等）
- ✅ 实现next-error和previous-error命令
- ✅ 支持点击错误信息跳转到对应位置
- ✅ 错误高亮显示
- ✅ 编译命令历史记录
- ✅ 重新编译功能
- ✅ 缓冲区自动管理

## 安装

将插件添加到你的插件管理器中：

```lua
-- 使用packer.nvim
use 'yourusername/cm.nvim'

-- 使用vim-plug
Plug 'yourusername/cm.nvim'
```

## 快捷键

- `<leader>cc` - 编译（打开命令输入框）
- `<leader>cr` - 重新编译（使用上次命令）
- `]e` - 下一个错误
- `[e` - 上一个错误

## 命令

- `:Compile` - 编译（打开命令输入框）
- `:Recompile` - 重新编译
- `:NextError` - 下一个错误
- `:PrevError` - 上一个错误
- `:CompileClean` - 清理编译状态

## 配置选项

```lua
vim.g.compile_mode = {
  default_command = "make",           -- 默认编译命令
  error_patterns = {                 -- 错误格式模式
    gcc = "([^:]+):(%d+):(%d+): (.*)",
    clang = "([^:]+):(%d+):(%d+): (.*)",
    make = "([^:]+):(%d+): (%w+): (.*)",
  },
  auto_open = true,                  -- 自动打开编译窗口
  auto_close = false,                -- 编译完成后自动关闭窗口
}
```

## 使用方法

1. 打开你的项目文件
2. 按 `<leader>cc` 或运行 `:Compile`
3. 输入编译命令（如 `make` 或 `gcc -o program program.c`）
4. 查看编译输出
5. 使用 `]e` 和 `[e` 在错误之间导航
6. 点击错误信息跳转到对应代码位置

## 支持的编译器

- GCC
- Clang
- Make
- 其他支持标准错误格式的编译器

## 贡献

欢迎提交issue和pull request来改进这个插件！

## 许可证

MIT License

# Neovim Compile-mode 实现计划

## 项目目标
实现一个与Emacs compile-mode功能相同的Neovim插件，提供强大的编译和错误跳转功能。

## 核心功能

### 1. 基础编译功能
- [ ] 执行任意shell命令并在专用缓冲区显示输出
- [ ] 支持命令历史记录
- [ ] 支持默认命令配置
- [ ] 支持重新编译

### 2. 错误解析与跳转
- [ ] 解析编译输出中的错误信息（文件名、行号、列号）
- [ ] 支持多种编译器错误格式（gcc, clang, make等）
- [ ] 实现next-error和previous-error命令
- [ ] 支持点击错误信息跳转到对应位置
- [ ] 错误高亮显示

### 3. 缓冲区管理
- [ ] 创建专用的编译输出缓冲区
- [ ] 缓冲区自动命名和标识
- [ ] 支持多个编译任务同时运行
- [ ] 缓冲区自动清理和重用

### 4. 用户界面
- [ ] 编译状态显示（运行中/成功/失败）
- [ ] 错误计数显示
- [ ] 命令输入界面
- [ ] 快捷键绑定

## 需要的Neovim API

### 核心API
- `vim.ui.input()` - 命令输入对话框
- `vim.fn.jobstart()` - 启动后台进程
- `vim.fn.jobstop()` - 停止后台进程
- `vim.fn.jobwait()` - 等待进程完成
- `vim.fn.system()` - 同步执行命令（备用）

### 缓冲区管理
- `vim.api.nvim_create_buf()` - 创建新缓冲区
- `vim.api.nvim_buf_set_name()` - 设置缓冲区名称
- `vim.api.nvim_buf_set_option()` - 设置缓冲区选项
- `vim.api.nvim_win_set_buf()` - 设置窗口缓冲区
- `vim.api.nvim_win_open()` - 打开新窗口
- `vim.api.nvim_buf_attach()` - 缓冲区事件监听

### 文件和错误处理
- `vim.fn.fnamemodify()` - 路径处理
- `vim.fn.match()` - 正则匹配
- `vim.api.nvim_buf_set_lines()` - 设置缓冲区内容
- `vim.api.nvim_buf_get_lines()` - 获取缓冲区内容
- `vim.api.nvim_buf_set_keymap()` - 设置缓冲区快捷键

### 状态和配置
- `vim.g` - 全局变量
- `vim.o` - 选项设置
- `vim.fn.getbufinfo()` - 获取缓冲区信息
- `vim.fn.win_findbuf()` - 查找缓冲区窗口

### UI和交互
- `vim.api.nvim_echo()` - 显示消息
- `vim.api.nvim_err_writeln()` - 显示错误
- `vim.api.nvim_command()` - 执行Ex命令
- `vim.api.nvim_create_user_command()` - 创建用户命令

## 实现步骤

### 阶段1：基础框架
1. 完善状态管理（当前命令、缓冲区ID、窗口ID）
2. 实现基本的命令执行功能
3. 创建专用编译缓冲区
4. 实现简单的命令输入界面

### 阶段2：错误解析
1. 实现错误信息正则匹配
2. 解析文件名、行号、列号
3. 存储错误位置信息
4. 实现错误高亮

### 阶段3：错误跳转
1. 实现next-error和previous-error
2. 实现点击跳转功能
3. 支持多文件错误导航

### 阶段4：高级功能
1. 支持编译命令历史
2. 实现重新编译功能
3. 添加状态显示
4. 优化UI和用户体验

### 阶段5：测试和文档
1. 编写单元测试
2. 完善文档
3. 处理边界情况
4. 性能优化

## 技术考虑

### 进程管理
- 使用`jobstart`异步执行命令
- 实现输出流处理
- 支持进程终止

### 错误格式
- 支持常见编译器错误格式
- 可配置的错误模式
- 智能错误解析

### 缓冲区特性
- 只读缓冲区
- 语法高亮
- 自动换行

## 快捷键设计

- `<leader>cc` - 编译
- `<leader>cr` - 重新编译
- `]e` - 下一个错误
- `[e` - 上一个错误
- `gd` - 跳转到定义（在错误行）

## 配置选项

```lua
vim.g.compile_mode = {
  default_command = "make",
  error_formats = {
    gcc = "([^:]+):(%d+):(%d+): (.*)",
    clang = "([^:]+):(%d+):(%d+): (.*)",
  },
  auto_open = true,
  auto_close = false,
}
```

这个计划将指导我们逐步实现一个功能完整的Neovim compile-mode插件。
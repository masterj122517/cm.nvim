local M = {}

-- 状态管理
local state = {
	last_command = "make",
	buf_id = nil,
	win_id = nil,
	job_id = nil,
	errors = {},
	current_error_index = 0,
	error_patterns = {
		gcc = "([^:]+):(%d+):(%d+): (.*)",
		clang = "([^:]+):(%d+):(%d+): (.*)",
		make = "([^:]+):(%d+): (%w+): (.*)",
	},
}

-- 创建编译缓冲区
local function create_compile_buffer()
	local buf = vim.api.nvim_create_buf(false, true)
	vim.api.nvim_buf_set_name(buf, "Compile")
	vim.api.nvim_buf_set_option(buf, "buftype", "nofile")
	vim.api.nvim_buf_set_option(buf, "bufhidden", "hide")
	vim.api.nvim_buf_set_option(buf, "swapfile", false)
	vim.api.nvim_buf_set_option(buf, "filetype", "log")
	return buf
end

-- 打开编译窗口
local function open_compile_window(buf)
	local width = math.floor(vim.o.columns * 0.7)
	local height = math.floor(vim.o.lines * 0.7)
	local col = math.floor((vim.o.columns - width) / 2)
	local row = math.floor((vim.o.lines - height) / 2)

	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = col,
		row = row,
		style = "minimal",
		border = "rounded",
	})
	vim.wo[win].winhl = "Normal:Normal"
	return win
end

-- 解析错误信息
local function parse_errors(lines)
	local errors = {}
	local patterns = state.error_patterns

	for _, line in ipairs(lines) do
		for _, pattern in pairs(patterns) do
			local file, line_num, col_num, message = line:match(pattern)
			if file and line_num and col_num and message then
				table.insert(errors, {
					file = file,
					line = tonumber(line_num),
					col = tonumber(col_num),
					message = message,
					text = line,
				})
				break
			end
		end
	end

	return errors
end

-- 执行编译命令
function M._execute(cmd)
	if state.job_id then
		vim.api.nvim_err_writeln("Compilation already in progress")
		return
	end

	-- 创建缓冲区和窗口
	local buf = create_compile_buffer()
	state.buf_id = buf
	local win = open_compile_window(buf)
	state.win_id = win

	-- 添加编译命令到缓冲区
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Compiling: " .. cmd, "" })

	-- 启动后台进程
	state.job_id = vim.fn.jobstart(cmd, {
		on_stdout = function(_, data, _)
			if data then
				vim.api.nvim_buf_set_lines(buf, -1, -1, false, data)
				vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
			end
		end,
		on_stderr = function(_, data, _)
			if data then
				vim.api.nvim_buf_set_lines(buf, -1, -1, false, data)
				vim.api.nvim_win_set_cursor(win, { vim.api.nvim_buf_line_count(buf), 0 })
			end
		end,
		on_exit = function(_, code, _)
			state.job_id = nil
			if code == 0 then
				vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "", "Compilation finished successfully" })
			else
				-- 解析错误
				local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
				local errors = parse_errors(lines)
				state.errors = errors
				state.current_error_index = 0
				
				if #errors > 0 then
					vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "", "Compilation failed with " .. #errors .. " errors" })
				else
					vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "", "Compilation failed with code " .. code })
				end
			end
		end,
	})
end

-- 编译功能
function M.compile()
	vim.ui.input({
		prompt = "Compile command: ",
		default = state.last_command,
		completion = "shellcmd",
	}, function(input)
		if not input or input == "" then
			print("Compilation cancelled")
			return
		end
		state.last_command = input

		M._execute(input)
	end)
end

-- 重新编译
function M.recompile()
	if state.last_command then
		M._execute(state.last_command)
	else
		vim.api.nvim_err_writeln("No previous command to recompile")
	end
end

-- 下一个错误
function M.next_error()
	if #state.errors == 0 then
		vim.api.nvim_err_writeln("No errors found")
		return
	end

	state.current_error_index = (state.current_error_index % #state.errors) + 1
	local error = state.errors[state.current_error_index]
	vim.api.nvim_err_writeln("Next error: " .. error.file .. ":" .. error.line .. ":" .. error.col .. " - " .. error.message)
	
	-- 跳转到错误位置
	vim.cmd("edit " .. error.file)
	vim.api.nvim_win_set_cursor(0, { error.line, error.col - 1 })
end

-- 上一个错误
function M.previous_error()
	if #state.errors == 0 then
		vim.api.nvim_err_writeln("No errors found")
		return
	end

	state.current_error_index = (state.current_error_index - 2 + #state.errors) % #state.errors + 1
	local error = state.errors[state.current_error_index]
	vim.api.nvim_err_writeln("Previous error: " .. error.file .. ":" .. error.line .. ":" .. error.col .. " - " .. error.message)
	
	-- 跳转到错误位置
	vim.cmd("edit " .. error.file)
	vim.api.nvim_win_set_cursor(0, { error.line, error.col - 1 })
end

-- 清理状态
function M.cleanup()
	if state.job_id then
		vim.fn.jobstop(state.job_id)
		state.job_id = nil
	end
	state.buf_id = nil
	state.win_id = nil
	state.errors = {}
	state.current_error_index = 0
end

-- 创建用户命令
vim.api.nvim_create_user_command("Compile", M.compile, {})
vim.api.nvim_create_user_command("Recompile", M.recompile, {})
vim.api.nvim_create_user_command("NextError", M.next_error, {})
vim.api.nvim_create_user_command("PrevError", M.previous_error, {})
vim.api.nvim_create_user_command("CompileClean", M.cleanup, {})

return M

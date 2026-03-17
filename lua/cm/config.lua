-- Compile-mode configuration
local config = {
	default_command = "make",
	error_patterns = {
		gcc = "([^:]+):(%d+):(%d+): (.*)",
		clang = "([^:]+):(%d+):(%d+): (.*)",
		make = "([^:]+):(%d+): (%w+): (.*)",
	},
	auto_open = true,
	auto_close = false,
}

-- Set default configuration
for key, value in pairs(config) do
	if vim.g["compile_mode_" .. key] == nil then
		vim.g["compile_mode_" .. key] = value
	end
end

-- Apply configuration to state
state.error_patterns = vim.g.compile_mode_error_patterns or config.error_patterns
state.last_command = vim.g.compile_mode_default_command or config.default_command

-- Key mappings
vim.api.nvim_set_keymap("n", "<leader>cc", "<cmd>Compile<CR>", { noremap = true, silent = true, desc = "Compile" })
vim.api.nvim_set_keymap("n", "<leader>cr", "<cmd>Recompile<CR>", { noremap = true, silent = true, desc = "Recompile" })
vim.api.nvim_set_keymap("n", "]e", "<cmd>NextError<CR>", { noremap = true, silent = true, desc = "Next error" })
vim.api.nvim_set_keymap("n", "[e", "<cmd>PrevError<CR>", { noremap = true, silent = true, desc = "Previous error" })


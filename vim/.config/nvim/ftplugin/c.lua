if vim.fn.executable("clangd") == 0 then
	return
end

vim.lsp.start({
	name = "clangd",
	cmd = { "clangd" },
	root_dir = vim.fs.dirname(vim.fs.find({ ".git" }, { upward = true })[1]),
})

-- clangd echoes the declaration, and Apple SDK headers omit parameter names
-- (see pthread.h), so hover is useless for libc. Keep man pages on gK, since
-- the LSP default takes K for hover. `3gK` selects a section.
vim.keymap.set("n", "gK", function()
	vim.cmd(("normal! %sK"):format(vim.v.count ~= 0 and vim.v.count or ""))
end, { buffer = true, desc = "man page for word under cursor" })

local dap = require("dap")

dap.adapters.lldb = {
	type = "executable",
	command = "/home/linuxbrew/.linuxbrew/bin/lldb-vscode",
	name = "lldb",
}

dap.configurations.c = {
	{
		name = "Launch (lldb via integrated terminal)",
		type = "lldb",
		request = "launch",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = true,
		args = {},
		runInTerminal = true,
	},
}

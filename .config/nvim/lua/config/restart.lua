-- :Restart  -> restart Neovim (reloads the whole config) and reopen the same
-- files, splits, tabs and cursor positions. Needs Neovim 0.12+ (:restart).
--
-- How it works: save a session file, run the built-in :restart, and source the
-- session again on the next VimEnter.

local session = vim.fn.stdpath("state") .. "/restart-session.vim"
local MAX_AGE_S = 60 -- ignore a leftover session file if a restart never happened

local function is_tree_buffer(buf)
	return vim.bo[buf].filetype == "NvimTree"
		or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t"):match("^NvimTree_%d+$") ~= nil
end

-- Remove nvim-tree buffers in every tab (NvimTreeClose only handles the current
-- tab, and the hidden buffer itself can still end up in the session).
local function wipe_tree_buffers()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_valid(buf) and is_tree_buffer(buf) then
			pcall(vim.api.nvim_buf_delete, buf, { force = true })
		end
	end
end

vim.api.nvim_create_user_command("Restart", function()
	if vim.fn.exists(":restart") ~= 2 then
		vim.notify(":Restart needs Neovim 0.12+ (built-in :restart)", vim.log.levels.ERROR)
		return
	end

	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].buflisted and vim.bo[buf].modified then
			local name = vim.api.nvim_buf_get_name(buf)
			vim.notify(
				"Unsaved changes in " .. (name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "[No Name]")
					.. " — save first (:wa)",
				vim.log.levels.WARN
			)
			return
		end
	end

	-- the file tree would come back as an empty file named "NvimTree_N"
	wipe_tree_buffers()

	local saved = vim.o.sessionoptions
	vim.o.sessionoptions = "buffers,curdir,folds,tabpages,winsize"
	local ok, err = pcall(vim.cmd, "mksession! " .. vim.fn.fnameescape(session))
	vim.o.sessionoptions = saved
	if not ok then
		vim.notify("Could not save session: " .. tostring(err), vim.log.levels.ERROR)
		return
	end

	vim.cmd("restart")
end, { desc = "Restart Neovim and reopen the same files" })

vim.api.nvim_create_autocmd("VimEnter", {
	group = vim.api.nvim_create_augroup("restart-session", { clear = true }),
	nested = true, -- let FileType/BufRead fire so treesitter and LSP attach
	callback = function()
		local stat = vim.uv.fs_stat(session)
		if not stat then
			return
		end
		local fresh = os.time() - stat.mtime.sec <= MAX_AGE_S
		if fresh then
			local ok, err = pcall(vim.cmd, "silent source " .. vim.fn.fnameescape(session))
			if not ok then
				vim.notify("Could not restore session: " .. tostring(err), vim.log.levels.WARN)
			end
			-- safety net, e.g. for sessions saved before this fix
			wipe_tree_buffers()
		end
		os.remove(session)
	end,
})

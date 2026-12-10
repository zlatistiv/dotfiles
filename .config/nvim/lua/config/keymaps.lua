-- Space is the leader: make it do nothing on its own in normal/visual mode,
-- so a slow leader combo no longer falls back to "move cursor right".
vim.keymap.set({ 'n', 'x' }, '<Space>', '<Nop>', { silent = true })

vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Telescope mappings live in lua/plugins/telescope.lua
-- so telescope loads on first use instead of at startup.

-- filetree
vim.keymap.set("n", "<leader>t", "<cmd>NvimTreeFindFileToggle<cr>", { desc = "Toggle file tree" })

-- Move to next/previous buffer
vim.keymap.set("n", "<S-l>", "<cmd>bn<cr>")
vim.keymap.set("n", "<S-h>", "<cmd>bp<cr>")

-- yank to clipboard
vim.keymap.set({"n", "v"}, "<leader>y", [["+y]])

-- Errors
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = "Open diagnostic float" })
vim.keymap.set('n', 'gl', vim.diagnostic.open_float, { desc = "Open diagnostic float" })

-- close the current buffer and go to the last one
vim.keymap.set("n", "<leader>bd", function()
  local current = vim.api.nvim_get_current_buf()
  if vim.bo[current].modified then
    vim.notify("Buffer has unsaved changes", vim.log.levels.WARN)
    return
  end

  local alt = vim.fn.bufnr("#")
  if alt > 0 and alt ~= current and vim.fn.buflisted(alt) == 1 then
    vim.cmd("buffer " .. alt)
  else
    vim.cmd("bnext")
  end

  if vim.api.nvim_buf_is_valid(current) then
    pcall(vim.cmd, "bdelete " .. current)
  end
end, { desc = "Close buffer and switch to previous" })


-- Go-to-definition that remembers which buffers were open before the jump,
-- so <C-o> can close buffers that were only opened by the jump.
_G.pre_jump_buffers = _G.pre_jump_buffers or {}
local MAX_JUMP_SNAPSHOTS = 100

function _G.tracked_definition()
  local origin = vim.api.nvim_get_current_buf()
  local open = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted then
      open[buf] = true
    end
  end

  vim.lsp.buf.definition({
    on_list = function(opts)
      local items = opts.items or {}
      if #items == 0 then
        vim.notify("No definition found", vim.log.levels.INFO)
        return
      end
      if #items > 1 then
        vim.fn.setqflist({}, " ", opts)
        vim.cmd("botright copen")
        return
      end

      local item = items[1]
      local buf = item.bufnr or vim.fn.bufadd(item.filename)
      vim.cmd("normal! m'") -- add current position to the jumplist
      vim.bo[buf].buflisted = true
      vim.api.nvim_win_set_buf(0, buf)
      pcall(vim.api.nvim_win_set_cursor, 0, { item.lnum, math.max(item.col - 1, 0) })
      vim.cmd("normal! zv")

      if buf ~= origin then
        table.insert(_G.pre_jump_buffers, open)
        if #_G.pre_jump_buffers > MAX_JUMP_SNAPSHOTS then
          table.remove(_G.pre_jump_buffers, 1)
        end
      end
    end,
  })
end

vim.keymap.set("n", "<C-o>", function()
  local current_buf = vim.api.nvim_get_current_buf()

  vim.cmd("normal! " .. vim.v.count1 .. "\15") -- \15 == <C-o>

  -- Only clean up when we actually left the buffer
  if vim.api.nvim_get_current_buf() == current_buf then
    return
  end

  local snapshot_idx
  for i = #_G.pre_jump_buffers, 1, -1 do
    if not _G.pre_jump_buffers[i][current_buf] then
      snapshot_idx = i
      break
    end
  end
  if not snapshot_idx then
    return
  end

  for i = #_G.pre_jump_buffers, snapshot_idx, -1 do
    table.remove(_G.pre_jump_buffers, i)
  end

  -- Don't close buffers with unsaved edits or that are visible in another window
  if vim.api.nvim_buf_is_valid(current_buf)
      and not vim.bo[current_buf].modified
      and #vim.fn.win_findbuf(current_buf) == 0 then
    pcall(vim.api.nvim_buf_delete, current_buf, { force = false })
  end
end, { desc = "Jump back (close transient buffers)" })

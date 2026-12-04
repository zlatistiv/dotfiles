return {
  cmd = { "clangd" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { ".git", "compile_commands.json", "compile_flags.txt" },
  -- capabilities come from blink.cmp (vim.lsp.config('*')), keymaps from the
  -- LspAttach autocmd in lua/config/autocmds.lua
}

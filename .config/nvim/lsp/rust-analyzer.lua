return {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", ".git" },
  -- capabilities come from blink.cmp (vim.lsp.config('*')), keymaps from the
  -- LspAttach autocmd in lua/config/autocmds.lua

  settings = {
    ["rust-analyzer"] = {
      cargo = {
        allFeatures = true,
      },
      check = {
        command = "clippy",
      },
      diagnostics = {
        enable = true,
      },
    },
  },
}

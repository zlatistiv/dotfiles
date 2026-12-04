vim.lsp.enable({
--    "gopls",
--    "lua_ls"
      "clangd",
      "rust-analyzer",
})

-- Diagnostics only show as a coloured marker in the sign column (left of the
-- line number): red = error, yellow = warning. Read the message with
-- <leader>e / gl (see lua/config/keymaps.lua).
vim.diagnostic.config({
    virtual_lines = false,
    virtual_text = false,
    underline = false,
    update_in_insert = false,
    severity_sort = true, -- errors win over warnings when a line has both
    float = {
        border = "rounded",
        source = true,
    },
    signs = {
        -- plain glyphs (no Nerd Font needed); colour comes from DiagnosticSign* highlights
        text = {
            [vim.diagnostic.severity.ERROR] = "●",
            [vim.diagnostic.severity.WARN] = "●",
            [vim.diagnostic.severity.INFO] = "●",
            [vim.diagnostic.severity.HINT] = "●",
        },
    },
})

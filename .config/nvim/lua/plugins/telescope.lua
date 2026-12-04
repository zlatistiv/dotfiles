local function builtin(name, opts)
  return function()
    require("telescope.builtin")[name](opts)
  end
end

return {
  {
    "nvim-telescope/telescope.nvim",
    version = "*",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      -- faster sorting
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
      },
    },
    keys = {
      { "<leader>fs", builtin("find_files"), desc = "Find files" },
      { "<leader>fp", builtin("git_files"), desc = "Git files" },
      { "<leader>fz", builtin("live_grep"), desc = "Live grep" },
      { "<leader>fo", builtin("oldfiles"), desc = "Old files" },
      { "<leader>ws", builtin("lsp_dynamic_workspace_symbols"), desc = "Workspace symbols" },
      { "<leader>ds", builtin("lsp_document_symbols"), desc = "Document symbols" },
      { "gr", builtin("lsp_references"), desc = "LSP references" },
      {
        "<leader>fd",
        function()
          -- vim.ui.input returns nil on <Esc>/<C-c> instead of throwing
          vim.ui.input({ prompt = "Dir: ", completion = "dir" }, function(dir)
            if dir == nil then return end
            if dir == "" then dir = "." end
            require("telescope.builtin").live_grep({ search_dirs = { dir } })
          end)
        end,
        desc = "Grep in directory",
      },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({})
      -- the fzf extension needs a successful `make`; don't error if it failed
      pcall(telescope.load_extension, "fzf")
    end,
  },
}

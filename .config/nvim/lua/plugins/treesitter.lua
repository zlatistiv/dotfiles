-- nvim-treesitter `main` branch (requires Neovim 0.12+ and the tree-sitter CLI).
-- The old `master`-style options (highlight/indent/textobjects/...) don't exist
-- on this branch, so highlighting and indent are enabled per buffer below.
local parsers = {
    "bash",
    "c",
    "html",
    "json",
    "lua",
    "luadoc",
    "luap",
    "query",
    "regex",
    "vim",
    "vimdoc",
    "yaml",
    "rust",
    "go",
    "gomod",
    "gowork",
    "gosum",
}

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- this branch does not support lazy-loading
        build = ":TSUpdate",
        config = function(plugin)
            local ts = require("nvim-treesitter")

            -- An old `master` checkout lacks `install()`; lazy.nvim won't switch
            -- branches on its own, so move to the locked `main` commit and reload.
            if type(ts.install) ~= "function" then
                if vim.g.ts_branch_migrated then
                    vim.notify("nvim-treesitter: still not on `main` after restore; run :Lazy sync", vim.log.levels.WARN)
                    return
                end
                vim.g.ts_branch_migrated = true
                vim.schedule(function()
                    vim.notify("nvim-treesitter: switching old `master` checkout to `main`...")
                    require("lazy").restore({ plugins = { "nvim-treesitter" }, wait = true, show = false })
                    -- parsers built by `master` are incompatible with `main`
                    vim.fn.delete(plugin.dir .. "/parser", "rf")
                    vim.fn.delete(plugin.dir .. "/parser-info", "rf")
                    vim.cmd("Lazy reload nvim-treesitter")
                end)
                return
            end

            -- async; already-installed parsers are skipped
            ts.install(parsers)

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
                callback = function(args)
                    local lang = vim.treesitter.language.get_lang(args.match)
                    if not lang then
                        return
                    end
                    -- fails if no parser is installed for this language
                    if not pcall(vim.treesitter.start, args.buf, lang) then
                        return
                    end
                    local ok, indents = pcall(vim.treesitter.query.get, lang, "indents")
                    if ok and indents then
                        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            require("nvim-treesitter-textobjects").setup({
                select = {
                    lookahead = true,
                    selection_modes = {
                        ["@parameter.outer"] = "v",   -- charwise
                        ["@parameter.inner"] = "v",   -- charwise
                        ["@function.outer"] = "v",    -- charwise
                        ["@conditional.outer"] = "V", -- linewise
                        ["@loop.outer"] = "V",        -- linewise
                        ["@class.outer"] = "<c-v>",   -- blockwise
                    },
                    include_surrounding_whitespace = false,
                },
                move = {
                    set_jumps = true, -- whether to set jumps in the jumplist
                },
            })

            local select = require("nvim-treesitter-textobjects.select")
            local move = require("nvim-treesitter-textobjects.move")
            local swap = require("nvim-treesitter-textobjects.swap")

            local selects = {
                af = { "@function.outer", "around a function" },
                ["if"] = { "@function.inner", "inner part of a function" },
                ac = { "@class.outer", "around a class" },
                ic = { "@class.inner", "inner part of a class" },
                ai = { "@conditional.outer", "around an if statement" },
                ii = { "@conditional.inner", "inner part of an if statement" },
                al = { "@loop.outer", "around a loop" },
                il = { "@loop.inner", "inner part of a loop" },
                ap = { "@parameter.outer", "around parameter" },
                ip = { "@parameter.inner", "inside a parameter" },
            }
            for lhs, def in pairs(selects) do
                vim.keymap.set({ "x", "o" }, lhs, function()
                    select.select_textobject(def[1], "textobjects")
                end, { desc = def[2] })
            end

            local moves = {
                ["[f"] = { "goto_previous_start", "@function.outer", "Previous function" },
                ["[c"] = { "goto_previous_start", "@class.outer", "Previous class" },
                ["[p"] = { "goto_previous_start", "@parameter.inner", "Previous parameter" },
                ["]f"] = { "goto_next_start", "@function.outer", "Next function" },
                ["]c"] = { "goto_next_start", "@class.outer", "Next class" },
                ["]p"] = { "goto_next_start", "@parameter.inner", "Next parameter" },
            }
            for lhs, def in pairs(moves) do
                vim.keymap.set({ "n", "x", "o" }, lhs, function()
                    move[def[1]](def[2], "textobjects")
                end, { desc = def[3] })
            end

            vim.keymap.set("n", "<leader>a", function()
                swap.swap_next("@parameter.inner")
            end, { desc = "Swap with next parameter" })
            vim.keymap.set("n", "<leader>A", function()
                swap.swap_previous("@parameter.inner")
            end, { desc = "Swap with previous parameter" })
        end,
    },
}

return {
    "nvim-tree/nvim-tree.lua",
    -- not lazy-loaded: it has to be up at startup to take over `nvim <dir>` (netrw is disabled)
    lazy = false,
    opts = {
        sort = {
            sorter = "case_sensitive",
        },
        view = {
            width = 30,
        },
        renderer = {
            group_empty = true,
        },
        filters = {
            dotfiles = true,
        },
    },
}

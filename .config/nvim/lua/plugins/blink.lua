return {
    {
        "saghen/blink.cmp",
        dependencies = {
            "L3MON4D3/LuaSnip",
            "rafamadriz/friendly-snippets",
        },
        version = "*",
        opts = {
            snippets = { preset = "luasnip" },
            signature = { enabled = true },
            appearance = {
                nerd_font_variant = "normal",
            },
            sources = {
                default = { "lsp", "path", "snippets", "buffer" },
                per_filetype = {
                    -- lazydev only matters for lua; keeps it from loading elsewhere
                    lua = { inherit_defaults = true, "lazydev" },
                },
                providers = {
                    lazydev = {
                        name = "LazyDev",
                        module = "lazydev.integrations.blink",
                        -- make lazydev completions top priority (see `:h blink.cmp`)
                        score_offset = 100,
                    },
                },
            },
            keymap = {
                -- <Tab> accepts the completion (or the first item if none is
                -- selected), then jumps through snippet placeholders; with no
                -- menu open it inserts a normal tab. <S-Tab> jumps back.
                preset = "super-tab",
                ["<C-f>"] = {},
            },
            cmdline = {
                enabled = false,
            },
            completion = {
                menu = {
                    scrolloff = 1,
                    scrollbar = false,
                    draw = {
                        columns = {
                            { "kind_icon" },
                            { "label",      "label_description", gap = 1 },
                            { "kind" },
                            { "source_name" },
                        },
                    },
                },
                documentation = {
                    window = {
                        scrollbar = false,
                        winhighlight = 'Normal:BlinkCmpDoc,FloatBorder:BlinkCmpDocBorder,EndOfBuffer:BlinkCmpDoc',
                    },
                    auto_show = true,
                    auto_show_delay_ms = 500,
                },
            },
        },
        config = function(_, opts)
            require("blink.cmp").setup(opts)
            require("luasnip.loaders.from_vscode").lazy_load()
        end,
    },
}

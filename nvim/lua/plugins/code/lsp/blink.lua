return {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = { "rafamadriz/friendly-snippets" },
    opts = {
        keymap = {
            preset = "enter",
            ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
            ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
        },
        completion = {
            list = { selection = { preselect = true, auto_insert = false } },
            documentation = { auto_show = true, auto_show_delay_ms = 300 },
            ghost_text = { enabled = true },
        },
        signature = { enabled = true },
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
            providers = {
                lsp = { score_offset = 10 },
                snippets = { score_offset = -5 },
                buffer = { score_offset = -10 },
            },
        },
        fuzzy = { implementation = "prefer_rust_with_warning" },
    },
}

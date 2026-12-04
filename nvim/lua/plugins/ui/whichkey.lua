return {
    "folke/which-key.nvim",
    dependencies = {
        "echasnovski/mini.icons"
    },
    event = "VeryLazy",
    init = function()
        vim.o.timeout = true
        vim.o.timeoutlen = 300
    end,
    opts = {
        filter = function(mapping)
            return not (mapping.lhs and mapping.lhs:find("^<Plug>"))
        end,
        spec = {
            { "K", desc = "LSP: Hover docs" },
            { "gr", group = "LSP" },
            { "gra", desc = "LSP: Code action", mode = { "n", "x" } },
            { "grn", desc = "LSP: Rename" },
            { "grr", desc = "LSP: References" },
            { "gri", desc = "LSP: Go to implementation" },
            { "grt", desc = "LSP: Go to type definition" },
            { "grx", desc = "LSP: Run code lens" },
            { "gO", desc = "LSP: Document symbols" },
        },
    },
    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = true })
            end,
            desc = "All Keymaps (which-key)",
        },
    },
}

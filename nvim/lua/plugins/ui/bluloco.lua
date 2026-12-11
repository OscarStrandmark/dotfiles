return {
    "uloco/bluloco.nvim",
    lazy = false,
    priority = 1000,
    dependencies = { "rktjmp/lush.nvim" },
    config = function()
        require("bluloco").setup({
            style = "dark",
            transparent = true,
            italics = false,
            terminal = true,
            guicursor = true,
        })
        vim.cmd.colorscheme("bluloco")
    end
}

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("config.lazy")

vim.o.tabstop = 4
vim.o.expandtab = true
vim.o.softtabstop = 4
vim.o.shiftwidth = 4
vim.o.wrap = false

require("notify").setup({
    background_colour = "#000000",
    merge_duplicates = true
})

vim.opt.clipboard = "unnamedplus"
vim.cmd("set number")

return {
    "nvim-mini/mini.base16",
    lazy = false,
    priority = 1000,
    config = function()
        local ok, palette = pcall(require, "rice_palette")
        if not ok then
            vim.cmd.colorscheme("habamax")
            return
        end
        require("mini.base16").setup({ palette = palette, use_cterm = true })
        vim.g.colors_name = "rice"
        for _, group in ipairs({ "Normal", "NormalNC", "NormalFloat", "SignColumn", "LineNr", "FoldColumn", "EndOfBuffer" }) do
            vim.api.nvim_set_hl(0, group, vim.tbl_extend("force", vim.api.nvim_get_hl(0, { name = group }), { bg = "NONE" }))
        end
    end
}

local age_scale = {
    { max_days = 1, hl = "BlameAge1", color = "#ff4d3d" },
    { max_days = 7, hl = "BlameAge2", color = "#ff8c2b" },
    { max_days = 30, hl = "BlameAge3", color = "#ffc233" },
    { max_days = 90, hl = "BlameAge4", color = "#dcd24a" },
    { max_days = 180, hl = "BlameAge5", color = "#a3cc5c" },
    { max_days = 365, hl = "BlameAge6", color = "#5cc48f" },
    { max_days = 730, hl = "BlameAge7", color = "#4aa8c4" },
    { max_days = math.huge, hl = "BlameAge8", color = "#5b7fb5" },
}

local function age_hl(timestamp)
    local days = (os.time() - timestamp) / 86400
    for _, step in ipairs(age_scale) do
        if days < step.max_days then
            return step.hl
        end
    end
    return age_scale[#age_scale].hl
end

return {
    "FabijanZulj/blame.nvim",
    cmd = "BlameToggle",
    opts = {
        date_format = "%Y-%m-%d",
        virtual_style = "right_align",
        format_fn = function(line_porcelain, config, idx)
            local utils = require("blame.utils")
            local hash = string.sub(line_porcelain.hash, 0, 7)
            if hash == "0000000" then
                return {
                    idx = idx,
                    values = { { textValue = "Not commited", hl = "Comment" } },
                    format = "%s",
                }
            end
            local hl = age_hl(line_porcelain.committer_time)
            local date_text = config.relative_date_if_recent
                and utils.format_recent_date(config.date_format, line_porcelain.committer_time)
                or utils.format_time(config.date_format, line_porcelain.committer_time)
            return {
                idx = idx,
                values = {
                    { textValue = hash, hl = "Comment" },
                    { textValue = date_text, hl = hl },
                    { textValue = line_porcelain.author, hl = hl },
                },
                format = "%s  %s  %s",
            }
        end,
    },
    config = function(_, opts)
        for _, step in ipairs(age_scale) do
            vim.api.nvim_set_hl(0, step.hl, { fg = step.color })
        end
        require("blame").setup(opts)
    end,
    keys = {
        { "<leader>gb", "<cmd>BlameToggle virtual<cr>", desc = "Git blame (virtual)" },
        { "<leader>gB", "<cmd>BlameToggle window<cr>", desc = "Git blame (window)" },
    },
}

return {
    'dmtrKovalenko/fff.nvim',
    build = function()
        -- Downloads a prebuilt binary, or falls back to `cargo build --release`
        require("fff.download").download_or_build_binary()
    end,
    -- Load at startup so frecency tracking starts immediately
    lazy = false,
    opts = {
        layout = {
            width = 0.95,
            height = 0.95,
        },
    },
    keys = {
        { '<leader>ff', function() require('fff').find_files() end, desc = "FFF: Find Files" },
        { '<leader>fg', function() require('fff').live_grep() end,  desc = "FFF: Live Grep" },
    }
}

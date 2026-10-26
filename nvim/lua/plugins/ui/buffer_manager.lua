return {
    'j-morano/buffer_manager.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = {
        short_file_names = true
    },
    keys = {
        { '<leader>fb', function() require('buffer_manager.ui').toggle_quick_menu() end, desc = "Buffer Manager: Quick Menu" },
    }
}

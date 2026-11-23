return {
    "idelice/nvim-jls",
    dependencies = { "mason-org/mason.nvim" },
    opts = {},
    config = function(_, opts)
        local jls = require("jls")
        jls.setup(opts)

        -- nvim-jls starts JLS on every `FileType java` event, including nameless
        -- scratch/preview buffers (e.g. fff.nvim's file preview, or `:setf java` on
        -- an unnamed buffer). For those, Neovim sends `textDocument/didOpen` with
        -- `uri = "file://"` (empty path), which crashes the JLS server's URI parser
        -- (java.net.URISyntaxException: Expected authority at index 7: file://).
        -- Only let JLS attach to real, on-disk Java files.
        local orig_start = jls.start
        jls.start = function(...)
            local buf = vim.api.nvim_get_current_buf()
            if vim.bo[buf].buftype ~= "" then
                return
            end
            if vim.api.nvim_buf_get_name(buf) == "" then
                return
            end
            return orig_start(...)
        end
    end,
}

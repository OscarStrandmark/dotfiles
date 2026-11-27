local ensure_installed = {
    "lua-language-server",
    "vtsls",
    "vue-language-server",
    "html-lsp",
    "css-lsp",
}

return {
    "mason-org/mason.nvim",
    lazy = false,
    opts = {},
    config = function(_, opts)
        require("mason").setup(opts)
        local registry = require("mason-registry")
        registry.refresh(function()
            for _, name in ipairs(ensure_installed) do
                local ok, pkg = pcall(registry.get_package, name)
                if ok and not pkg:is_installed() then
                    pkg:install()
                end
            end
        end)
    end,
}

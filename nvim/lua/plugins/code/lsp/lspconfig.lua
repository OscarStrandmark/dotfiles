local vue_plugin_path = vim.fn.stdpath("data")
    .. "/mason/packages/vue-language-server/node_modules/@vue/language-server"

return {
    "neovim/nvim-lspconfig",
    lazy = false,
    dependencies = { "mason-org/mason.nvim" },
    config = function()
        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    runtime = { version = "LuaJIT" },
                    workspace = {
                        checkThirdParty = false,
                        library = { vim.env.VIMRUNTIME },
                    },
                },
            },
        })

        vim.lsp.config("vtsls", {
            filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue" },
            settings = {
                vtsls = {
                    tsserver = {
                        globalPlugins = {
                            {
                                name = "@vue/typescript-plugin",
                                location = vue_plugin_path,
                                languages = { "vue" },
                                configNamespace = "typescript",
                            },
                        },
                    },
                },
            },
        })

        vim.lsp.enable({
            "lua_ls",
            "vtsls",
            "vue_ls",
            "html",
            "cssls",
            "rust_analyzer",
            "kotlin_lsp",
        })
    end,
}

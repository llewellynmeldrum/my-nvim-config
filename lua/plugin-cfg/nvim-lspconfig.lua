return {
    "neovim/nvim-lspconfig",
    dependencies = {
        { "j-hui/fidget.nvim", opts = {} },
        "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
        -- =========================
        -- LSP attach: keymaps, etc.
        -- =========================
        vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup("custom-lsp-attach", { clear = true }),
            callback = function(event)
                local client = vim.lsp.get_client_by_id(event.data.client_id)
                if client:supports_method('textDocument/completion') then
                  -- Enable built-in completion
                  vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
                end
                local map = function(keys, func, desc, mode)
                    mode = mode or "n"
                    vim.keymap.set(mode, keys, func, {
                        buffer = event.buf,
                        desc = "LSP: " .. desc,
                    })
                end

                map("gd", require("telescope.builtin").lsp_definitions, "[G]oto [D]efinition")
                map("gr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")
                map("gI", require("telescope.builtin").lsp_implementations, "[G]oto [I]mplementation")
                map("<leader>D", require("telescope.builtin").lsp_type_definitions, "Type [D]efinition")
                map("<leader>ds", require("telescope.builtin").lsp_document_symbols, "[D]ocument [S]ymbols")
                map("<leader>ws", require("telescope.builtin").lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")
                map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
                map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction", { "n", "x" })
                map("<leader>oe", vim.diagnostic.open_float, "[O]pen [E]rror")

                if client
                    and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf)
                then
                    local highlight_augroup =
                        vim.api.nvim_create_augroup("custom-lsp-highlight", { clear = false })

                    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
                        buffer = event.buf,
                        group = highlight_augroup,
                        callback = vim.lsp.buf.document_highlight,
                    })

                    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
                        buffer = event.buf,
                        group = highlight_augroup,
                        callback = vim.lsp.buf.clear_references,
                    })

                    vim.api.nvim_create_autocmd("LspDetach", {
                        group = vim.api.nvim_create_augroup("custom-lsp-detach", { clear = true }),
                        callback = function(event2)
                            vim.lsp.buf.clear_references()
                            vim.api.nvim_clear_autocmds({
                                group = "custom-lsp-highlight",
                                buffer = event2.buf,
                            })
                        end,
                    })
                end

                if client
                    and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf)
                then
                    map("<leader>th", function()
                        vim.lsp.inlay_hint.enable(
                            not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf })
                        )
                    end, "[T]oggle Inlay [H]ints")
                end

                map("<leader>td", function()
                    local cfg = vim.diagnostic.config()
                    local enabled = cfg.virtual_text ~= false
                    vim.diagnostic.config({ virtual_text = not enabled })
                end, "[T]oggle inline [D]iagnostics")

                vim.api.nvim_create_autocmd("FileType", {
                    pattern = "c",
                    callback = function()
                        vim.opt_local.cindent = true
                        vim.opt_local.cinoptions = ":0,l1,g0,(0"
                    end,
                })
            end,
        })

        -- =================
        -- Diagnostic config
        -- =================
        vim.diagnostic.config({
            severity_sort = true,
            float = { border = "rounded", source = "if_many" },
            underline = { severity = vim.diagnostic.severity.ERROR },
            signs = vim.g.have_nerd_font and {
                text = {
                    [vim.diagnostic.severity.ERROR] = "󰅚 ",
                    [vim.diagnostic.severity.WARN] = "󰀪 ",
                    [vim.diagnostic.severity.INFO] = "󰋽 ",
                    [vim.diagnostic.severity.HINT] = "󰌶 ",
                },
            } or {},
            virtual_text = {
                current_line = true,
                source = "if_many",
                spacing = 2,
                format = function(diagnostic)
                    return diagnostic.message
                end,
            },
        })

        -- ============
        -- Capabilities
        -- ============
        local capabilities = vim.lsp.protocol.make_client_capabilities()
        capabilities = vim.tbl_deep_extend(
            "force",
            capabilities,
            require("cmp_nvim_lsp").default_capabilities()
        )

        -- ==========================
        -- Define server configs
        -- ==========================
        vim.lsp.config("clangd", {
            cmd = {
                "/usr/bin/clangd-22",
                "--background-index",
                "--clang-tidy",
                "--completion-style=detailed",
                "--header-insertion=iwyu",
                "--pch-storage=memory",
            },
            capabilities = capabilities,
        })

        vim.lsp.config("pylsp", {
            capabilities = capabilities,
        })

        vim.lsp.config("sqlls", {
            capabilities = capabilities,
        })

        vim.lsp.config("lua_ls", {
            capabilities = capabilities,
            settings = {
                Lua = {
                    completion = {
                        callSnippet = "Replace",
                    },
                },
            },
        })

        -- ==============
        -- Enable servers
        -- ==============
        vim.lsp.enable("clangd")
        vim.lsp.enable("pylsp")
        vim.lsp.enable("sqlls")
        vim.lsp.enable("lua_ls")
    end,
}

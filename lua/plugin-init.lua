local M = {}
local plugin_helper = require("plugin-cfg.helper")
plugin_helper.check_lazy_install()

-- [[ PLUGINS ]] :Lazy
-- setup in such a way that you can 'gd/gf' and check any config from here.
M = require("lazy").setup({
    require("plugin-cfg.zen-mode"),
    require("plugin-cfg.gitsigns"),
    require("plugin-cfg.which-key"),
    require("plugin-cfg.telescope"),
    require("plugin-cfg.lazydev"),
    require("plugin-cfg.nvim-lspconfig"),
    require("plugin-cfg.clangd-extensions"),
    require("plugin-cfg.conform"),
    require("plugin-cfg.nvim-cmp"),
    require("plugin-cfg.tokyonight"),
    require("plugin-cfg.todo-comments"),
    require("plugin-cfg.mini"),
    require("plugin-cfg.nvim-treesitter"),
    require("plugin-cfg.ccc"), -- color picker
    require("plugin-cfg.toggleterm"),
    require("plugin-cfg.nvim-surround"), -- 'ysiw)'
}, {
    require("nerdfont-icons"),
})

return M

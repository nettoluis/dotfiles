-- lua/user/plugins.lua

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Lista de plugins
local plugins = {
    -- Tema
    {
        "folke/tokyonight.nvim",
        lazy = false,
        priority = 1000,
        config = function()
            vim.cmd.colorscheme "tokyonight"
        end,
    },

    -- Barra de status bonita e informativa
    {
        'nvim-lualine/lualine.nvim',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        config = function()
            require('lualine').setup({
                options = {
                    theme = 'tokyonight'
                }
            })
        end,
    },

    -- Explorador de arquivos (árvore de diretórios)
    {
        'nvim-tree/nvim-tree.lua',
        dependencies = { 'nvim-tree/nvim-web-devicons' },
        config = function()
            require('nvim-tree').setup()
            -- Atalho para abrir/fechar o nvim-tree
            vim.keymap.set('n', '<Leader>e', '<cmd>NvimTreeToggle<CR>', { desc = "Abrir explorador de arquivos" })
        end,
    },
}
require("lazy").setup(plugins, {})

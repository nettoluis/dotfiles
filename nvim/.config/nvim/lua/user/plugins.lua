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

    -- Telescope: busca de arquivos, texto, buffers, etc.
    {
        'nvim-telescope/telescope.nvim',
        version = '0.2.*',
        dependencies = {
            'nvim-lua/plenary.nvim',
            {
                'nvim-telescope/telescope-fzf-native.nvim',
                build = 'make',
                cond = function() return vim.fn.executable('make') == 1 end,
            },
        },
        config = function()
            local telescope = require('telescope')
            telescope.setup({
                defaults = {
                    -- São padrões Lua: '%.' é um ponto literal
                    file_ignore_patterns = { '^%.git/', '/%.git/', 'node_modules/' },
                },
                pickers = {
                    -- Inclui arquivos ocultos (ex.: .config, .bashrc)
                    find_files = { hidden = true },
                    live_grep = { additional_args = { '--hidden' } },
                },
            })
            pcall(telescope.load_extension, 'fzf')
        end,
    },

    -- Gerenciador de servidores LSP (instala com :Mason)
    {
        'mason-org/mason.nvim',
        cmd = 'Mason',
        build = ':MasonUpdate',
        opts = {},
    },

    -- LSP: autocompletar, diagnósticos, definição, renomear, etc.
    {
        'neovim/nvim-lspconfig',
        dependencies = {
            'mason-org/mason.nvim',
            'mason-org/mason-lspconfig.nvim',
        },
        config = function()
            -- Não inserir nem pré-selecionar sugestões sozinho
            vim.opt.completeopt = { 'menuone', 'noselect', 'popup' }

            -- Faz o lua_ls reconhecer a API do Neovim (global `vim`)
            vim.lsp.config('lua_ls', {
                settings = {
                    Lua = {
                        runtime = { version = 'LuaJIT' },
                        workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
                    },
                },
            })

            require('mason-lspconfig').setup({
                -- Servidores instalados automaticamente pelo Mason
                ensure_installed = { 'lua_ls', 'pyright', 'ts_ls', 'bashls' },
            })

            -- Java: instalado fora do Mason (o download que ele usa está fora do ar)
            -- https://download.eclipse.org/jdtls/milestones/ -> ~/.local/share/jdtls
            local jdtls = vim.fn.expand('~/.local/share/jdtls/bin/jdtls')
            if vim.fn.executable(jdtls) == 1 then
                vim.lsp.config('jdtls', { cmd = { jdtls } })
                vim.lsp.enable('jdtls')
            end

            -- Atalhos só são criados quando um servidor LSP se conecta ao buffer
            vim.api.nvim_create_autocmd('LspAttach', {
                group = vim.api.nvim_create_augroup('UserLspAttach', { clear = true }),
                callback = function(ev)
                    -- Autocompletar nativo: <C-n>/<C-p> navega, <C-y> aceita
                    local client = vim.lsp.get_client_by_id(ev.data.client_id)
                    if client and client:supports_method('textDocument/completion') then
                        vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
                    end

                    local function lmap(keys, fn, desc)
                        vim.keymap.set('n', keys, fn, { buffer = ev.buf, desc = 'LSP: ' .. desc })
                    end
                    local tb = require('telescope.builtin')
                    lmap('gd', tb.lsp_definitions, 'Ir para definição')
                    lmap('grr', tb.lsp_references, 'Referências')
                    lmap('gri', tb.lsp_implementations, 'Implementações')
                    lmap('<Leader>ds', tb.lsp_document_symbols, 'Símbolos do arquivo')
                    lmap('K', vim.lsp.buf.hover, 'Documentação (hover)')
                    lmap('<Leader>rn', vim.lsp.buf.rename, 'Renomear símbolo')
                    lmap('<Leader>ca', vim.lsp.buf.code_action, 'Ações de código')
                    lmap('<Leader>lf', function() vim.lsp.buf.format({ async = true }) end, 'Formatar')
                    lmap('[d', function() vim.diagnostic.jump({ count = -1, float = true }) end, 'Diagnóstico anterior')
                    lmap(']d', function() vim.diagnostic.jump({ count = 1, float = true }) end, 'Próximo diagnóstico')
                    lmap('<Leader>dl', vim.diagnostic.open_float, 'Mostrar diagnóstico')
                end,
            })
        end,
    },
}
require("lazy").setup(plugins, {})

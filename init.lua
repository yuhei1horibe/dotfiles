vim.opt.tabstop       = 4
vim.opt.expandtab     = true
vim.opt.softtabstop   = 4
vim.opt.shiftwidth    = 4
vim.opt.number        = true
vim.opt.hlsearch      = true

vim.opt.completeopt   = menu,menuone,noselect

vim.o.termguicolors   = true

vim.g.loaded_netrw       = 1
vim.g.loaded_netrwPlugin = 1

vim.g.termdebug_popup = 0
vim.g.termdebug_wide  = 163

vim.iter(vim.pack.get())
   :filter(function(x) return not x.active end)
   :map(function(x) return x.spec.name end)
   :totable()

vim.pack.add({
    -- Color scheme
    -- { src = 'https://github.com/nielsmadan/harlequin'            },
    -- { src = 'https://github.com/morhetz/gruvbox'                 },
    -- { src = 'https://github.com/loctvl842/monokai-pro.nvim'      },
    -- { src = 'https://github.com/rebelot/kanagawa.nvim'           },
    { src = 'https://github.com/savq/melange-nvim'               },

    { src = 'https://github.com/nvim-tree/nvim-web-devicons'     },
    { src = 'https://github.com/nvim-tree/nvim-tree.lua'         },
    { src = 'https://github.com/will133/vim-dirdiff'             },
    { src = 'https://github.com/nachumk/systemverilog.vim'       },
    { src = 'https://github.com/lewis6991/gitsigns.nvim'         },
    { src = 'https://github.com/ibhagwan/fzf-lua'                },
    { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
    { src = 'https://github.com/windwp/nvim-autopairs'           },
    { src = 'https://github.com/neovim/nvim-lspconfig'           },
    { src = 'https://github.com/mason-org/mason.nvim'            }
})
require('nvim-autopairs').setup({})
-- require('kanagawa').setup({})

require('mason').setup({})
require('fzf-lua').setup({})

local nvim_tree_on_attach = function(bufnr)
    local api = require('nvim-tree.api')

    api.map.on_attach.default(bufnr)

    -- Unmap...
    vim.api.nvim_buf_del_keymap(bufnr, 'n', 'M')
    vim.api.nvim_buf_del_keymap(bufnr, 'n', '<C-e>')
end

require('nvim-tree').setup({
    on_attach = nvim_tree_on_attach
})

vim.cmd.packadd('termdebug')

-- Color scheme
vim.cmd('colorscheme melange')

vim.keymap.set('n', '<C-p>', ':FzfLua files<CR>');
vim.keymap.set('n', '<C-n>', ':NvimTreeToggle<CR>');

-- Tree sitter
local tree_sitter = require('nvim-treesitter')

tree_sitter.setup {}
tree_sitter.install {
    'bash',
    'c',
    'cpp',
    'lua',
    'typescript',
    'vim',
    'verilog',
    'systemverilog'
}
vim.api.nvim_create_autocmd('FileType', {
    pattern = { 'c', 'cc', 'cpp', 'lua', 'sh', 'ts', 'vim', 'verilog', 'systemverilog' },
    callback = function()
        vim.treesitter.start()
    end,
})

-- Auto completion setup
-- Use an on_attach function to only map the following keys
-- after the language server attaches to the current buffer
local lsp_on_attach = function(client, bufnr)
  local function buf_set_keymap(...) vim.api.nvim_buf_set_keymap(bufnr, ...) end
  local function buf_set_option(...) vim.api.nvim_buf_set_option(bufnr, ...) end

  -- Enable code completion
  if client:supports_method('textDocument/completion') then
    vim.lsp.completion.enable(true, client.id, bufnr, {
      autotrigger = true,
      convert = function(item)
        return { abbr = item.label:gsub('%b()', '')}
      end,
    });
  end

  -- Enable completion triggered by <c-x><c-o>
  buf_set_option('omnifunc', 'v:lua.vim.lsp.omnifunc')

  -- Mappings.
  local opts = { noremap=true, silent=true }

  -- See `:help vim.lsp.*` for documentation on any of the below functions
  buf_set_keymap('n', 'gD', '<cmd>lua vim.lsp.buf.declaration()<CR>', opts)
  buf_set_keymap('n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', opts)
  buf_set_keymap('n', 'K', '<cmd>lua vim.lsp.buf.hover()<CR>', opts)
  buf_set_keymap('n', 'gi', '<cmd>lua vim.lsp.buf.implementation()<CR>', opts)
  buf_set_keymap('n', '<C-k>', '<cmd>lua vim.lsp.buf.signature_help()<CR>', opts)
  buf_set_keymap('n', '<space>wa', '<cmd>lua vim.lsp.buf.add_workspace_folder()<CR>', opts)
  buf_set_keymap('n', '<space>wr', '<cmd>lua vim.lsp.buf.remove_workspace_folder()<CR>', opts)
  buf_set_keymap('n', '<space>wl', '<cmd>lua print(vim.inspect(vim.lsp.buf.list_workspace_folders()))<CR>', opts)
  buf_set_keymap('n', '<space>D', '<cmd>lua vim.lsp.buf.type_definition()<CR>', opts)
  buf_set_keymap('n', '<space>rn', '<cmd>lua vim.lsp.buf.rename()<CR>', opts)
  buf_set_keymap('n', '<space>ca', '<cmd>lua vim.lsp.buf.code_action()<CR>', opts)
  buf_set_keymap('n', 'gr', '<cmd>lua vim.lsp.buf.references()<CR>', opts)
  buf_set_keymap('n', '<space>e', '<cmd>lua vim.lsp.diagnostic.show_line_diagnostics()<CR>', opts)
  buf_set_keymap('n', '[d', '<cmd>lua vim.lsp.diagnostic.goto_prev()<CR>', opts)
  buf_set_keymap('n', ']d', '<cmd>lua vim.lsp.diagnostic.goto_next()<CR>', opts)
  buf_set_keymap('n', '<space>q', '<cmd>lua vim.lsp.diagnostic.set_loclist()<CR>', opts)
  buf_set_keymap('n', '<space>f', '<cmd>lua vim.lsp.buf.formatting()<CR>', opts)
end

-- Use a loop to conveniently call 'setup' on multiple servers and
-- map buffer local keybindings when the language server attaches
local servers = { 'ccls', 'bashls', 'cmake', 'tsserver', 'slang_server' }
for _, lsp in ipairs(servers) do
  vim.lsp.config[lsp] = {
    on_attach = lsp_on_attach,
    flags = {
      debounce_text_changes = 150,
    }
  }
  vim.lsp.enable(lsp)
end

vim.lsp.inlay_hint.enable()
vim.lsp.inline_completion.enable()
vim.diagnostic.config({ virtual_lines = true })
-- vim.diagnostic.config({ virtual_text = true })

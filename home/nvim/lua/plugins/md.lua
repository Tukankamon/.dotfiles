return {
  {  -- Inline rendering, latex doesnt work properly
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { -- if you use the mini.nvim suite
      'nvim-treesitter/nvim-treesitter',
      'echasnovski/mini.nvim'
    },
    ---@module 'render-markdown'
    opts = {}
  },
  { -- Preview in browser (doesnt work properly at the bottom of the page)
    'brianhuster/live-preview.nvim',
    dependencies = {
      -- You can choose one of the following pickers
      'nvim-telescope/telescope.nvim',
      --'ibhagwan/fzf-lua',
      --'echasnovski/mini.pick',
      --'folke/snacks.nvim',
    },
  }
}

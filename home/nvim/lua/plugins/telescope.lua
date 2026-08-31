return {
  'nvim-telescope/telescope.nvim',

  version = '*',
  dependencies = {'nvim-lua/plenary.nvim'},

  -- This part was vibecoded
  config = function()
    local builtin = require("telescope.builtin")
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")

    local function copy_relative_path(prompt_bufnr)
      local entry = action_state.get_selected_entry()
      local git_root = vim.fn.systemlist("git rev-parse --show-toplevel")[1]
      local path = vim.fn.fnamemodify(entry.path, ":p")

      path = vim.fn.fnamemodify(path, ":.")
      path = path:gsub("^" .. git_root .. "/", "")

      vim.fn.setreg('"', path)
      actions.close(prompt_bufnr)
    end

    -- C-y copies path relative of the git root
    vim.keymap.set('n', '<leader>ff', function()
      builtin.find_files({
        attach_mappings = function(_, map)
          map('i', '<C-y>', copy_relative_path)
          map('n', '<C-y>', copy_relative_path)
          return true
        end,
      })
    end, {})

    vim.keymap.set('n', '<leader>fg', builtin.live_grep, {})
  end
}

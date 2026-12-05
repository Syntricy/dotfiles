return {
  {
    'nvim-telescope/telescope.nvim',
    branch = 'master',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
    },
    opts = {
      pickers = {
        find_files = {
          hidden = true,
          -- Search hidden files, but exclude heavy/cluttered directories
          find_command = {
            "fd",
            "--type", "f",
            "--strip-cwd-prefix",
            "--hidden",
            "--exclude", ".git",
            "--exclude", ".cache",
            "--exclude", ".local/share",
            "--exclude", "node_modules",
            "--exclude", ".wine",
            "--exclude", ".vscode-oss",
            "--exclude", ".local/state",
            "--exclude", ".config/obs-studio",
            "--exclude", ".wine",
            "--exclude", ".wine",
          },
        },
        live_grep = {
          additional_args = function()
            return {
              "--hidden",
              "--glob=!.git/*",
              "--glob=!.cache/*",
              "--glob=!.local/share/*",
            }
          end,
        },
      },
    },
    config = function(_, opts)
      local telescope = require("telescope")
      telescope.setup(opts)
      
      pcall(telescope.load_extension, "fzf")

      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = 'Telescope find files' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
      vim.keymap.set('n', '<leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = 'Telescope help tags' })

      -- Optional: Dedicated keymap (<leader>fc) to search directly inside your ~/.config directory
      vim.keymap.set('n', '<leader>fc', function()
        builtin.find_files({
          prompt_title = "< Config Files >",
          cwd = vim.fn.expand("~/.config"),
          hidden = true,
        })
      end, { desc = 'Telescope search ~/.config' })
    end,
  },
}

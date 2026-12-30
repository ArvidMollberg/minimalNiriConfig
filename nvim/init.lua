require 'plugins.neo-tree'
require 'plugins.lint'
 -- [[ Colorscheme ]]
  -- You can easily change to a different colorscheme.
  -- Change the name of the colorscheme plugin below, and then
  -- change the command under that to load whatever the name of that colorscheme is.
  --
  -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
  vim.pack.add { 'https://github.com/folke/tokyonight.nvim' }
  ---@diagnostic disable-next-line: missing-fields
  require('tokyonight').setup {
    transparent = true,
    styles = {
      comments = { italic = true }, -- Enable italics in comments
      sidebars = 'transparent',      -- Makes Neo-tree transparent
      floats = 'transparent',        -- Makes floating windows transparent
    },
    on_colors = function(colors)
	    colors.comment = '#ffe091' 
	end,
  }

  -- Load the colorscheme here.
  -- Like many other themes, this one has different styles, and you could load
  -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
  vim.cmd.colorscheme 'tokyonight-moon'

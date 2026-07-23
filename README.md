# telescope-shell-history.nvim

A telescope extension for executing your shell command. 


# Get Started

Using packer

```lua
use {'nvim-telescope/telescope.nvim'}
use {'tknightz/telescope-shell-history.nvim'}
```

Load extension

```lua
require('telescope').load_extension("shell_history")
```

Using lazy

```lua
{
    "alps2006/telescope-shell-history.nvim",
    dependencies = { "nvim-telescope/telescope.nvim" },
    config = function()
      --
      -- This is default configuration below.
      --
      -- To set up opts for a Telescope extension like this (or put it onto telescope opts), you need to call setup before loading:
      require("telescope").setup({
        extensions = {
          shell_history = {
            -- Default is `!`, you can set to `OverseerShell`, `AsyncRun` etc.
            executor = "!",
            -- You can define your own mappings.
            mappings = {
                ['<Enter>'] = function(cmd, executor) vim.cmd(executor .. ' ' .. cmd) end
            }
          }
        }
      })
      
      -- Set a key to open shell history picker
      vim.keymap.set({ "n", "c", "i" }, "<c-r><c-e>", "<Cmd>Telescope shell_history<CR>", { desc = "Shell History" })

      -- Load extension
      require("telescope").load_extension("shell_history")
    end,
  }

```

# Usage

```
:Telescope shell_history
```


# Mappings

|Keys| Action|
|---|---|
|`<Enter>` | Execute shell command|
|`<C-e>` | Prefill command-line|
|`<C-y>` | Copy command to the unnamed and system clipboard|

# Custom mappings
```lua
-- in telescope's config file.
extensions = {
    shell_history = {
        mappings = {
            ['<c-o>'] = function(cmd, executor) end,
        }
    }
}
```

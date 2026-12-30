return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- formatear al guardar
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "lua",
        "luadoc",
        "printf",
        "vim",
        "vimdoc",
        "python",
        "go",
        "gomod",
        "gosum",
        "gowork",
        "java",
        "bash",
        "json",
        "yaml",
        "toml",
        "markdown",
        "markdown_inline",
      },
    },
  },

  -- ── Git ──────────────────────────────────────────────
  {
    "kdheepak/lazygit.nvim",
    cmd = { "LazyGit", "LazyGitCurrentFile", "LazyGitFilter" },
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>gg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
      { "<leader>gl", "<cmd>LazyGitFilterCurrentFile<cr>", desc = "LazyGit historial del archivo" },
    },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Diffview cambios sin commit" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Diffview historial del archivo" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Diffview historial del repo" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Diffview cerrar" },
    },
  },

  -- ── Diagnósticos ─────────────────────────────────────
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
    keys = {
      { "<leader>tt", "<cmd>Trouble diagnostics toggle<cr>", desc = "Trouble errores del proyecto" },
      { "<leader>tb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Trouble errores del archivo" },
      { "<leader>ts", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Trouble símbolos (funciones, clases)" },
      { "<leader>tr", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>", desc = "Trouble referencias LSP" },
      { "<leader>tq", "<cmd>Trouble qflist toggle<cr>", desc = "Trouble quickfix" },
    },
  },

  {
    "folke/todo-comments.nvim",
    event = { "BufReadPost", "BufNewFile" },
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {},
    keys = {
      {
        "]t",
        function()
          require("todo-comments").jump_next()
        end,
        desc = "Siguiente TODO",
      },
      {
        "[t",
        function()
          require("todo-comments").jump_prev()
        end,
        desc = "TODO anterior",
      },
      { "<leader>ft", "<cmd>TodoTelescope<cr>", desc = "Buscar TODOs (Telescope)" },
      { "<leader>tT", "<cmd>Trouble todo toggle<cr>", desc = "Trouble TODOs" },
    },
  },

  -- ── Archivos ─────────────────────────────────────────
  {
    "stevearc/oil.nvim",
    lazy = false, -- para que "nvim carpeta/" abra oil
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
      default_file_explorer = true, -- oil abre carpetas; nvim-tree queda con <C-n>
      view_options = { show_hidden = true },
      keymaps = { ["q"] = "actions.close" },
    },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Oil carpeta actual" },
    },
  },

  -- ── Sesiones ─────────────────────────────────────────
  {
    "folke/persistence.nvim",
    event = "BufReadPre",
    opts = {},
    keys = {
      {
        "<leader>qs",
        function()
          require("persistence").load()
        end,
        desc = "Restaurar sesión de esta carpeta",
      },
      {
        "<leader>qS",
        function()
          require("persistence").select()
        end,
        desc = "Elegir sesión",
      },
      {
        "<leader>ql",
        function()
          require("persistence").load { last = true }
        end,
        desc = "Restaurar última sesión",
      },
      {
        "<leader>qd",
        function()
          require("persistence").stop()
        end,
        desc = "No guardar esta sesión",
      },
    },
  },
  -- ── Discord ──────────────────────────────────────────
  {
    "vyfor/cord.nvim",
    build = ":Cord update",
    event = "VeryLazy",
    opts = {},
  },
}

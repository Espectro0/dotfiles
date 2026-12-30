return {
  -- Markdown con formato dentro del editor
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    opts = {},
  },

  -- Deja fija arriba la función o clase actual
  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    opts = { max_lines = 3 },
  },

  -- Errores en línea más legibles
  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach",
    priority = 1000,
    config = function()
      require("tiny-inline-diagnostic").setup()
      vim.diagnostic.config { virtual_text = false } -- evita mensajes duplicados
    end,
  },

  -- Saltar a cualquier punto visible: s + letras
  {
    "folke/flash.nvim",
    opts = {},
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash saltar",
      },
      {
        "S",
        mode = { "n", "o" }, -- en visual, S es de nvim-surround
        function()
          require("flash").treesitter()
        end,
        desc = "Flash seleccionar bloque",
      },
    },
  },

  -- Cambiar comillas y paréntesis: ys, cs, ds
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    opts = {},
  },
}

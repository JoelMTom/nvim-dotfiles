local opts = {
  transparent = true,
  styles = {
    sidebars = "transparent",
    floats = "transparent",
  }
}

return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = opts,
  },
  {
    "nyoom-engineering/oxocarbon.nvim",
    lazy = false,
    priority = 1000,
  },
  {
    "EdenEast/nightfox.nvim",
    lazy = false,
    priority = 1000,
  },
}

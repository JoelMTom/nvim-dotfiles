return {
  'stevearc/overseer.nvim',
  opts = {},
  keys = {
    {
      "<leader>or",
      function()
        require("overseer").run_task({})
      end,
      desc = "Overseer Run task",
    },
    {
      "<leader>ot",
      function()
        require("overseer").toggle({})
      end,
      desc = "Overseer toggle",
    },
 }
}

local lsp_progress_config = {
  "lsp_progress",
  separators = {
    component = " ",
    progress = " | ",
    percentage = { pre = "", post = "%% " },
    title = { pre = "", post = ": " },
    lsp_client_name = { pre = "[", post = "]" },
    spinner = { pre = "", post = "" },
    message = {
      pre = "(",
      post = ")",
      commenced = "In Progress",
      completed = "Completed",
    },
  },
  display_components = { "lsp_client_name", "spinner", { "title", "percentage", "message" } },
  timer = { progress_enddelay = 500, spinner = 1000, lsp_client_name_enddelay = 1000 },
  spinner_symbols = { "", "", "", "", "", "", "", "", "", "", "", "" },
}

return {
  "nvim-lualine/lualine.nvim",
  lazy = false,
  dependencies = { "arkav/lualine-lsp-progress" },
  opts = {
    options = {
      icons_enabled = true,
      theme = function()
        local name = require("config.theme").name()
        if name == "oxocarbon" or name == "nightfox" or name == "carbonfox" then
          return name
        end
        return "tokyonight"
      end,
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      disabled_filetypes = {
        statusline = {},
        winbar = {},
      },
      ignore_focus = {},
      always_divide_middle = true,
      globalstatus = true,
      refresh = {
        statusline = 1000,
        tabline = 1000,
        winbar = 1000,
      },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff", "diagnostics" },
      lualine_c = { "filename" },
      lualine_x = { lsp_progress_config },
      lualine_y = { "encoding", "fileformat", "filetype" },
      lualine_z = { "progress", "location" },
    },
    inactive_sections = {
      lualine_a = {},
      lualine_b = {},
      lualine_c = { "filename" },
      lualine_x = { "location" },
      lualine_y = {},
      lualine_z = {},
    },
    tabline = {},
    extensions = { "lazy" },
  },
}

return {
  "saghen/blink.cmp",
  version = "1.*",
  lazy = false,
  dependencies = { "L3MON4D3/LuaSnip" },
  opts = {
    keymap = {
      preset = "default",
      ["<C-space>"] = { "show" },
      ["<C-u>"] = { "scroll_documentation_up", "fallback" },
      ["<C-d>"] = { "scroll_documentation_down", "fallback" },
      ["<CR>"] = { "select_and_accept", "fallback" },
      ["<C-f>"] = { "snippet_forward", "fallback" },
      ["<C-b>"] = { "snippet_backward", "fallback" },
    },
    appearance = {
      nerd_font_variant = "mono",
      kind_icons = {
        Text = "󰉿",
        Method = "󰆧",
        Function = "󰊕",
        Constructor = "",
        Field = "󰜢",
        Variable = "󰀫",
        Class = "󰠱",
        Interface = "",
        Module = "",
        Property = "󰜢",
        Unit = "󰑭",
        Value = "󰎠",
        Enum = "",
        Keyword = "󰌋",
        Snippet = "",
        Color = "󰏘",
        File = "󰈙",
        Reference = "󰈇",
        Folder = "󰉋",
        EnumMember = "",
        Constant = "󰏿",
        Struct = "󰙅",
        Event = "",
        Operator = "󰆕",
        TypeParameter = "",
      },
    },
    snippets = { preset = "luasnip" },
    completion = {
      list = {
        selection = {
          preselect = false,
          auto_insert = false,
        },
      },
      menu = {
        border = "rounded",
        draw = {
          columns = { { "label", "label_description", gap = 1 }, { "kind_icon", "kind" } },
        },
      },
      documentation = {
        window = { border = "rounded" },
      },
    },
    sources = {
      default = { "lsp", "snippets" },
    },
  },
  config = function(_, opts)
    require("blink.cmp").setup(opts)
    vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

    local function set_transparent_hl(group, source)
      local hl = vim.api.nvim_get_hl(0, { name = source, link = false })
      vim.api.nvim_set_hl(0, group, {
        fg = hl.fg,
        bg = "NONE",
        sp = hl.sp,
        bold = hl.bold,
        italic = hl.italic,
        underline = hl.underline,
      })
    end

    local function apply_transparent_highlights()
      set_transparent_hl("BlinkCmpMenu", "Pmenu")
      set_transparent_hl("BlinkCmpMenuBorder", "Pmenu")
      set_transparent_hl("BlinkCmpDoc", "NormalFloat")
      set_transparent_hl("BlinkCmpDocBorder", "NormalFloat")
      set_transparent_hl("BlinkCmpDocSeparator", "NormalFloat")
      set_transparent_hl("BlinkCmpSignatureHelp", "NormalFloat")
      set_transparent_hl("BlinkCmpSignatureHelpBorder", "NormalFloat")
    end

    apply_transparent_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("BlinkCmpTransparent", { clear = true }),
      callback = function()
        vim.schedule(apply_transparent_highlights)
      end,
    })
  end,
}

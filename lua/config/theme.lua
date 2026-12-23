local M = {}

local state_path = vim.fn.expand("~/.config/quickshell-theme")

function M.read()
  local file = io.open(state_path, "r")
  if not file then
    return "tokyonight"
  end
  local value = (file:read("*a") or ""):gsub("%s+", "")
  file:close()
  if value == "oxocarbon" or value == "nightfox" or value == "carbonfox" then
    return value
  end
  return "tokyonight"
end

function M.name()
  return M.read()
end

local function rounded_borders()
  vim.opt.winborder = "rounded"
  if vim.g.current_theme == "oxocarbon" then
    vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#525252", bg = "#131313" })
    vim.api.nvim_set_hl(0, "FloatTitle", { fg = "#78a9ff", bg = "#131313", bold = true })
  end
end

local ui_highlights = {
  NormalFloat = "Normal",
  FloatNormal = "Normal",
  FloatBorder = "NormalFloat",
  FloatTitle = "Title",
  FloatFooter = "FloatTitle",
  FloatShadow = "NormalFloat",
  FloatShadowThrough = "NormalFloat",
  Pmenu = "Normal",
  TelescopeNormal = "NormalFloat",
  TelescopeBorder = "FloatBorder",
  TelescopeTitle = "FloatTitle",
  NoicePopup = "NormalFloat",
  NoicePopupBorder = "FloatBorder",
  NoicePopupmenu = "Pmenu",
  NoicePopupmenuBorder = "FloatBorder",
  NoiceCmdlinePopup = "NormalFloat",
  NoiceCmdlinePopupBorder = "FloatBorder",
  NoiceCmdlinePopupTitle = "FloatTitle",
  NoiceCmdlinePopupBorderSearch = "FloatBorder",
  NoiceConfirm = "NormalFloat",
  NoiceConfirmBorder = "FloatBorder",
  StatusLine = "Normal",
  StatusLineNC = "Normal",
  StatusLineTerm = "Normal",
  StatusLineTermNC = "Normal",
  lualine_c_normal = "Normal",
  lualine_x_normal = "Normal",
}

local function apply_transparent_highlights()
  for group, fallback in pairs(ui_highlights) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    if next(hl) == nil then
      local fb = vim.api.nvim_get_hl(0, { name = fallback, link = false })
      hl = { fg = fb.fg }
    end
    hl.bg = "NONE"
    vim.api.nvim_set_hl(0, group, hl)
  end
end

function M.apply()
  local name = M.read()
  local schemes = {
    tokyonight = "tokyonight-night",
    oxocarbon = "oxocarbon",
    nightfox = "nightfox",
    carbonfox = "carbonfox",
  }
  local scheme = schemes[name] or "tokyonight-night"
  local ok = pcall(vim.cmd.colorscheme, scheme)
  if not ok then
    vim.cmd.colorscheme("tokyonight-night")
    name = "tokyonight"
  end
  vim.g.current_theme = name
  rounded_borders()
  apply_transparent_highlights()
end

function M.start()
  local function apply()
    M.apply()
    pcall(vim.cmd, "redrawstatus!")
  end
  if vim.v.vim_did_enter == 1 then
    apply()
  else
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        vim.schedule(apply)
      end,
    })
  end

  local timer = vim.uv.new_timer()
  timer:start(1000, 1000, vim.schedule_wrap(function()
    local name = M.read()
    if name ~= vim.g.current_theme then
      apply()
    end
  end))
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("ConfigThemeTransparent", { clear = true }),
    callback = function()
      vim.schedule(apply_transparent_highlights)
    end,
  })
  vim.api.nvim_create_autocmd("VimLeavePre", {
    once = true,
    callback = function()
      timer:stop()
      timer:close()
    end,
  })
end

return M

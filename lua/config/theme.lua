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
  vim.api.nvim_create_autocmd("VimLeavePre", {
    once = true,
    callback = function()
      timer:stop()
      timer:close()
    end,
  })
end

return M

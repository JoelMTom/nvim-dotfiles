return {
  "williamboman/mason.nvim",
  lazy = false,
  opts = {
    ui = { border = "rounded" },
  },
  config = function(_, opts)
    require("mason").setup(opts)
    local registry = require("mason-registry")
    for _, name in ipairs({ "clangd", "lua-language-server" }) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and not pkg:is_installed() then
        pkg:install()
      end
    end
  end,
}

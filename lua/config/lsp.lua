vim.opt.signcolumn = "yes"

-- LSP diagnostics
vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "✘",
      [vim.diagnostic.severity.WARN] = "▲",
      [vim.diagnostic.severity.HINT] = "⚑",
      [vim.diagnostic.severity.INFO] = "»",
    },
  },
  virtual_text = true,
})

-- Rounded borders on LSP floating windows
local orig_util_open_floating_preview = vim.lsp.util.open_floating_preview
---@diagnostic disable-next-line: duplicate-set-field
function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
  opts = opts or {}
  ---@diagnostic disable-next-line: inject-field
  opts.border = "rounded"
  return orig_util_open_floating_preview(contents, syntax, opts, ...)
end

-- LSP keymaps
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "LSP Actions",
  callback = function(event)
    local buf = event.buf

    vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = buf, desc = "Preview " })
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = buf, desc = "Goto Definition(LSP)" })
    vim.keymap.set("n", "gD", vim.lsp.buf.declaration, { buffer = buf, desc = "Goto Declaration(LSP)" })
    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, { buffer = buf, desc = "Goto Implementation(LSP)" })
    vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, { buffer = buf, desc = "Goto Type Definition(LSP)" })
    vim.keymap.set("n", "gr", vim.lsp.buf.references, { buffer = buf, desc = "Goto References(LSP)" })
    vim.keymap.set("n", "gs", vim.lsp.buf.signature_help, { buffer = buf, desc = "Signature Help(LSP)" })
    vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, { buffer = buf, desc = "Rename variable under cursor(LSP)" })
    vim.keymap.set({ "n", "x" }, "<F3>", vim.lsp.buf.format, { buffer = buf, desc = "Format file(LSP)" })
    vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, { buffer = buf, desc = "Code Actions(LSP)" })
  end,
})

-- clangd
local function clangd_switch_source_header(bufnr, client)
  local method_name = "textDocument/switchSourceHeader"
  if not client or not client:supports_method(method_name) then
    return vim.notify(("method %s is not supported by any servers active on the current buffer"):format(method_name))
  end
  local params = vim.lsp.util.make_text_document_params(bufnr)
  client:request(method_name, params, function(err, result)
    if err then
      error(tostring(err))
    end
    if not result then
      vim.notify("corresponding file cannot be determined")
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end, bufnr)
end

local function clangd_symbol_info(bufnr, client)
  local method_name = "textDocument/symbolInfo"
  if not client or not client:supports_method(method_name) then
    return vim.notify("Clangd client not found", vim.log.levels.ERROR)
  end
  local win = vim.api.nvim_get_current_win()
  local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
  client:request(method_name, params, function(err, res)
    if err or #res == 0 then
      return
    end
    local container = string.format("container: %s", res[1].containerName)
    local name = string.format("name: %s", res[1].name)
    vim.lsp.util.open_floating_preview({ name, container }, "", {
      height = 2,
      width = math.max(string.len(name), string.len(container)),
      focusable = false,
      focus = false,
      title = "Symbol Info",
    })
  end, bufnr)
end

vim.lsp.config("clangd", {
  cmd = { "clangd" },
  filetypes = { "c", "c.doxygen", "cpp", "cpp.doxygen", "objc", "objcpp", "cuda" },
  root_markers = {
    ".clangd",
    ".clang-tidy",
    ".clang-format",
    "compile_commands.json",
    "compile_flags.txt",
    "configure.ac",
    ".git",
  },
  get_language_id = function(_, ftype)
    local t = { objc = "objective-c", objcpp = "objective-cpp", cuda = "cuda-cpp" }
    return t[ftype] or ftype
  end,
  capabilities = {
    textDocument = {
      completion = { editsNearCursor = true },
    },
    offsetEncoding = { "utf-8", "utf-16" },
  },
  on_init = function(client, init_result)
    if init_result.offsetEncoding then
      client.offset_encoding = init_result.offsetEncoding
    end
  end,
  on_attach = function(client, bufnr)
    vim.api.nvim_buf_create_user_command(bufnr, "LspClangdSwitchSourceHeader", function()
      clangd_switch_source_header(bufnr, client)
    end, { desc = "Switch between source/header" })
    vim.api.nvim_buf_create_user_command(bufnr, "LspClangdShowSymbolInfo", function()
      clangd_symbol_info(bufnr, client)
    end, { desc = "Show symbol info" })
  end,
})

-- lua_ls
vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = {
    { ".emmyrc.json", ".luarc.json", ".luarc.jsonc" },
    { ".luacheckrc", ".stylua.toml", "stylua.toml", "selene.toml", "selene.yml" },
    { ".git" },
  },
  settings = {
    Lua = {
      codeLens = { enable = true },
      hint = { enable = true, semicolon = "Disable" },
    },
  },
})

-- jdtls
local function jdtls_java()
  local javas = vim.fn.glob("/usr/lib/jvm/java-*/bin/java", false, true)
  table.sort(javas, function(a, b)
    local va = tonumber(a:match("java%-(%d+)")) or 0
    local vb = tonumber(b:match("java%-(%d+)")) or 0
    return va > vb
  end)
  return javas[1] or "java"
end

local function jdtls_cmd(dispatchers, config)
  local data_dir = vim.fn.stdpath("cache") .. "/jdtls/workspace"
  if config.root_dir then
    data_dir = data_dir .. "/" .. vim.fn.fnamemodify(config.root_dir, ":p:h:t")
  end

  local jdtls = vim.fn.executable("/usr/bin/jdtls") == 1 and "/usr/bin/jdtls" or "jdtls"
  local cmd = { jdtls, "-data", data_dir, "--java-executable", jdtls_java() }
  for arg in string.gmatch(os.getenv("JDTLS_JVM_ARGS") or "", "%S+") do
    table.insert(cmd, "--jvm-arg=" .. arg)
  end

  return vim.lsp.rpc.start(cmd, dispatchers, {
    cwd = config.cmd_cwd,
    env = config.cmd_env,
    detached = config.detached,
  })
end

vim.lsp.config("jdtls", {
  cmd = jdtls_cmd,
  filetypes = { "java" },
  root_markers = {
    { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts", ".git" },
    { "build.xml", "pom.xml", "build.gradle", "build.gradle.kts" },
  },
  init_options = {
    extendedClientCapabilities = {
      actionableRuntimeNotificationSupport = true,
      advancedExtractRefactoringSupport = true,
      advancedGenerateAccessorsSupport = true,
      advancedIntroduceParameterRefactoringSupport = true,
      advancedOrganizeImportsSupport = true,
      advancedUpgradeGradleSupport = true,
      classFileContentsSupport = true,
      clientDocumentSymbolProvider = false,
      clientHoverProvider = false,
      executeClientCommandSupport = true,
      extractInterfaceSupport = true,
      generateConstructorsPromptSupport = true,
      generateDelegateMethodsPromptSupport = true,
      generateToStringPromptSupport = true,
      gradleChecksumWrapperPromptSupport = true,
      hashCodeEqualsPromptSupport = true,
      inferSelectionSupport = {
        "extractConstant",
        "extractField",
        "extractInterface",
        "extractMethod",
        "extractVariableAllOccurrence",
        "extractVariable",
      },
      moveRefactoringSupport = true,
      onCompletionItemSelectedCommand = "editor.action.triggerParameterHints",
      overrideMethodsPromptSupport = true,
    },
  },
  settings = {
    java = {},
  },
})

vim.lsp.enable({ "clangd", "lua_ls", "jdtls" })

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = {
        version = "LuaJIT",
        path = vim.split(package.path, ";"),
      },
      diagnostics = {
        globals = { "vim" },
        disable = { "missing-fields" },
      },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
          vim.fn.stdpath("config"),
          "${3rd}/luv/library",
        },
      },
      completion = {
        callSnippet = "Replace",
        displayContext = 10,
        keywordSnippet = "Disable",
      },
      hint = {
        enable = true,
        arrayIndex = "Disable",
        await = true,
        paramName = "Disable",
        paramType = true,
        semicolon = "Disable",
        setType = false,
      },
      telemetry = {
        enable = false,
      },
    },
  },
})

-- clangd específico para Arduino --------------------------------------------------
-- Arduino .ino files exigem includes mágicos (Arduino.h, std::String, etc).
-- O clangd resolve isso via compile_commands.json — geramos automaticamente
-- via `:ArduinoInitLsp`. Veja lua/config/arduino.lua.
vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
    "--function-arg-placeholders",
    "-j=4",
  },
  init_options = {
    clangdFileStatus = true,
    usePlaceholders = true,
  },
  filetypes = { "c", "cpp", "arduino", "objc", "objcpp", "cuda" },
  -- Em .ino, força o filetype cpp pra herdar includes
  single_file_support = true,
})

-- Só habilita LSPs cujo executável está disponível. Sem esta proteção, o
-- Neovim 0.12 registra erros (e o noice os exibe como notificações) para cada
-- servidor configurado mas ainda não instalado pelo Mason.
local function enable_if_available(server)
  local config = vim.lsp.config[server]
  local cmd = config and config.cmd

  if type(cmd) == "table" and type(cmd[1]) == "string" and vim.fn.executable(cmd[1]) == 0 then
    return
  end

  vim.lsp.enable(server)
end

-- basedpyright é compatível com Pyright, mas indexa melhor pacotes da venv
-- para sugestões de auto-import (por exemplo: Groq e load_dotenv).
vim.lsp.config("basedpyright", {
  -- Anuncia ao basedpyright que o blink.cmp suporta as edições extras
  -- necessárias para inserir a declaração de import ao aceitar uma sugestão.
  capabilities = require("blink.cmp").get_lsp_capabilities(),
  settings = {
    basedpyright = {
      analysis = {
        autoImportCompletions = true,
        diagnosticMode = "workspace",
        -- Indexa os símbolos públicos destes pacotes da venv para que
        -- Groq e load_dotenv sejam oferecidos no auto-import.
        packageIndexDepths = {
          { name = "groq", depth = 2, includeAllSymbols = true },
          { name = "dotenv", depth = 2, includeAllSymbols = true },
        },
      },
    },
  },
})

enable_if_available("basedpyright")
enable_if_available("ruff")
-- enable_if_available("jdtls")
enable_if_available("lua_ls")
enable_if_available("bashls")
enable_if_available("vimls")
enable_if_available("html")
enable_if_available("cssls")
vim.lsp.config("ts_ls", {
  root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
  settings = {
    typescript = {
      inlayHints = {
        parameterNames = { enabled = "all" },
        parameterTypes = { enabled = true },
        variableTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
      },
    },
    javascript = {
      inlayHints = {
        parameterNames = { enabled = "all" },
        parameterTypes = { enabled = true },
        variableTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
      },
    },
  },
})

vim.lsp.config("eslint", {
  root_markers = {
    "eslint.config.js",
    "eslint.config.mjs",
    "eslint.config.cjs",
    ".eslintrc",
    ".eslintrc.js",
    ".eslintrc.cjs",
    ".eslintrc.json",
    "package.json",
    ".git",
  },
  settings = {
    workingDirectory = { mode = "auto" },
  },
})

enable_if_available("ts_ls")
enable_if_available("eslint")
-- enable_if_available("hyprls")
enable_if_available("clangd")
enable_if_available("taplo")
enable_if_available("lemminx")
enable_if_available("rust_analyzer")
enable_if_available("dockerls")
enable_if_available("docker_compose_language_service")
enable_if_available("nginx_language_server")
enable_if_available("omnisharp")
enable_if_available("sqls")
enable_if_available("djlsp")

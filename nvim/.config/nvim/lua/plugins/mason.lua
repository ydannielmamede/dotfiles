return {
  {
    "mason-org/mason.nvim",
    config = function()
      require("mason").setup({
        registries = {
          "github:mason-org/mason-registry",
          "github:Crashdummyy/mason-registry", -- para o roslyn
        },
        ui = {
          icons = {
            package_installed = "✓",
            package_pending = "➜",
            package_uninstalled = "✗",
          },
        },
      })
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "jdtls",
        "java-debug-adapter",
        "java-test",
        "google-java-format",
        "basedpyright",
        "ruff",
        "black",
        "djlint",
        "django-template-lsp",
        "debugpy",
        "lua-language-server",
        "stylua",
        "selene",
        "bash-language-server",
        "dockerfile-language-server",
        "docker-compose-language-service",
        "hadolint",
        "nginx-language-server",
        "nginx-config-formatter",
        "prettier",
        "typescript-language-server",
        "eslint-lsp",
        "biome",
        "js-debug-adapter",
        "clangd",
        "arduino-language-server",
      },
      auto_update = false,
      run_on_start = true,
    },
  },
}

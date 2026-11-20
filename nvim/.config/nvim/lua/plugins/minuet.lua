return {
  {
    "milanglacier/minuet-ai.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    config = function()
      -- Verifica se o llama-server está acessível antes de ativar o auto-trigger.
      -- Sem isso, cada tentativa de completar gera "Request failed with exit code 7"
      -- via noice/notify quando o servidor não está rodando.
      local function llama_server_running()
        local handle = io.popen("curl -sf --connect-timeout 1 http://127.0.0.1:8080/health 2>/dev/null")
        if handle then
          local result = handle:read("*a")
          handle:close()
          return result and #result > 0
        end
        return false
      end

      local auto_ft = llama_server_running() and { "*" } or {}

      require("minuet").setup({
        -- Provedor FIM (Fill-In-The-Middle) compatível com llama-server
        provider = "openai_fim_compatible",
        n_completions = 1,      -- 1 sugestão por vez para economizar VRAM na GPU
        context_window = 1024,  -- Janela de contexto compacta para manter latência mínima na RX 580

        provider_options = {
          openai_fim_compatible = {
            -- Minuet lê uma variável de ambiente para a chave; 'TERM' sempre existe no Linux
            api_key = "TERM",
            name = "Llama.cpp",
            -- Endpoint de completions (FIM) do llama-server
            end_point = "http://127.0.0.1:8080/v1/completions",
            model = "qwen2.5-coder-1.5b-instruct",
            stream = true,
            optional = {
              max_tokens = 64,  -- Tamanho ideal de completude rápida (inline)
              top_p = 0.9,
            },
            -- Template oficial FIM com tokens especiais do Qwen 2.5 Coder para llama.cpp
            template = {
              prompt = function(context_before_cursor, context_after_cursor, _)
                return "<|fim_prefix|>"
                  .. context_before_cursor
                  .. "<|fim_suffix|>"
                  .. context_after_cursor
                  .. "<|fim_middle|>"
              end,
              suffix = false,
            },
          },
        },

        -- Configurações de debounce e throttle para modo Copilot com IA local
        throttle = 1000,        -- Intervalo mínimo entre requisições (evita sobrecarregar a GPU)
        debounce = 400,         -- Aguarda 400ms de pausa na digitação para disparar a sugestão

        -- Modo Virtual Text (estilo Copilot / ghost text inline automático)
        virtualtext = {
          -- Só ativa o trigger automático se o llama-server estiver rodando
          auto_trigger_ft = auto_ft,
          auto_trigger_ignore_ft = { "TelescopePrompt", "fzf", "toggleterm", "help" },
          keymap = {
            -- Aceita a sugestão inteira
            accept = "<A-A>",
            -- Aceita apenas a linha atual da sugestão
            accept_line = "<A-a>",
            -- Aceita n linhas (ex: <A-z> seguido de 2 e Enter aceita 2 linhas)
            accept_n_lines = "<A-z>",
            -- Volta para a sugestão anterior ou dispara manualmente a requisição
            prev = "<A-[>",
            -- Próxima sugestão ou dispara manualmente a requisição
            next = "<A-]>",
            -- Descarta a sugestão atual
            dismiss = "<A-e>",
          },
          -- Não exibe o ghost text quando o popup menu do blink.cmp estiver ativo
          show_on_completion_menu = false,
        },
      })
    end,
  },
}

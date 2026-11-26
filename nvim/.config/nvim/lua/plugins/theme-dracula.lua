return {
	"Mofiqul/dracula.nvim",
	lazy = false,
	priority = 1000,
	config = function()
		-- The light palette follows the supplied Dracula Light token specification.
		local palettes = {
			dark = {
				bg = "#282A36",
				fg = "#F8F8F2",
				selection = "#44475A",
				comment = "#6272A4",
				red = "#FF5555",
				orange = "#FFB86C",
				yellow = "#F1FA8C",
				green = "#50FA7B",
				purple = "#BD93F9",
				cyan = "#8BE9FD",
				pink = "#FF79C6",
				bright_red = "#FF6E6E",
				bright_green = "#69FF94",
				bright_yellow = "#FFFFA5",
				bright_blue = "#D6ACFF",
				bright_magenta = "#FF92DF",
				bright_cyan = "#A4FFFF",
				bright_white = "#FFFFFF",
				menu = "#21222C",
				visual = "#3E4452",
				gutter_fg = "#4B5263",
				nontext = "#3B4048",
				white = "#ABB2BF",
				black = "#191A21",
			},
			light = {
				bg = "#FFFBEB",
				fg = "#1F1F1F",
				selection = "#CFCFDE",
				comment = "#6C664B",
				red = "#CB3A2A",
				orange = "#A34D14",
				yellow = "#846E15",
				green = "#14710A",
				purple = "#644AC9",
				cyan = "#036A96",
				pink = "#A3144D",
				bright_red = "#CB3A2A",
				bright_green = "#14710A",
				bright_yellow = "#846E15",
				bright_blue = "#036A96",
				bright_magenta = "#A3144D",
				bright_cyan = "#036A96",
				bright_white = "#FFFBEB",
				menu = "#F4EFD9",
				visual = "#CFCFDE",
				gutter_fg = "#6C664B",
				nontext = "#CFCFDE",
				white = "#FFFBEB",
				black = "#1F1F1F",
			},
		}

		local function overrides(colors)
			return {
				Comment = { fg = colors.comment, italic = true },
				CursorLine = { bg = colors.comment },
				Visual = { bg = colors.selection },
				Error = { fg = colors.red },
				ErrorMsg = { fg = colors.red },
				DiagnosticError = { fg = colors.red },
				DiagnosticWarn = { fg = colors.red },

				-- Variáveis mantêm a cor padrão de primeiro plano.
				["@variable"] = { fg = colors.fg },
				["@variable.builtin"] = { fg = colors.fg },
				["@variable.member"] = { fg = colors.fg },
				["@variable.parameter"] = { fg = colors.fg },
				["@variable.field"] = { fg = colors.fg },

				-- Suporte, classes e tipos em cyan.
				["@module"] = { fg = colors.cyan },
				["@module.builtin"] = { fg = colors.cyan },
				["@module.import"] = { fg = colors.cyan },
				["@type"] = { fg = colors.cyan },
				["@type.definition"] = { fg = colors.cyan },
				["@type.builtin"] = { fg = colors.cyan },
				["@class"] = { fg = colors.cyan },
				["@constructor"] = { fg = colors.green },

				-- Constantes roxas; números e booleanos em laranja.
				["@constant"] = { fg = colors.purple },
				["@constant.builtin"] = { fg = colors.purple },
				["@number"] = { fg = colors.orange },
				["@boolean"] = { fg = colors.orange },
				["@string"] = { fg = colors.yellow },

				-- Funções e métodos em verde.
				["@function"] = { fg = colors.green },
				["@function.builtin"] = { fg = colors.green },
				["@function.call"] = { fg = colors.green },
				["@function.method"] = { fg = colors.green },
				["@function.method.call"] = { fg = colors.green },

				-- Palavras-chave e armazenamento em rosa.
				["@keyword"] = { fg = colors.pink },
				["@keyword.conditional"] = { fg = colors.pink },
				["@keyword.coroutine"] = { fg = colors.pink },
				["@keyword.debug"] = { fg = colors.pink },
				["@keyword.directive"] = { fg = colors.pink },
				["@keyword.directive.define"] = { fg = colors.pink },
				["@keyword.exception"] = { fg = colors.pink },
				["@keyword.function"] = { fg = colors.pink },
				["@keyword.import"] = { fg = colors.pink },
				["@keyword.operator"] = { fg = colors.pink },
				["@keyword.repeat"] = { fg = colors.pink },
				["@keyword.return"] = { fg = colors.pink },
				["@keyword.storage"] = { fg = colors.pink },
				["@operator"] = { fg = colors.pink },
				["@punctuation.delimiter"] = { fg = colors.fg },
				["@punctuation.bracket"] = { fg = colors.fg },
				["@punctuation.special"] = { fg = colors.fg },

				-- Destaque do Illuminate.
				IlluminatedWordRead = { fg = colors.fg, bg = colors.selection },
				IlluminatedWordWrite = { fg = colors.fg, bg = colors.selection },
			}
		end

		local active_mode
		local function apply(mode)
			if mode == active_mode then
				return
			end

			active_mode = mode
			local colors = palettes[mode]
			require("dracula").setup({
				transparent_bg = true,
				italic_comment = true,
				colors = colors,
				overrides = function()
					return overrides(colors)
				end,
			})
			vim.cmd("colorscheme dracula")

			-- dracula.nvim always sets `background` to dark as it loads. Changing the
			-- option afterwards resets Neovim's default highlights; clear the active
			-- scheme first to prevent a recursive colorscheme reload, then restore the
			-- generated Dracula groups after setting the system mode.
			vim.g.colors_name = nil
			vim.o.background = mode
			local config = require("dracula").configs()
			local groups = require("dracula.groups").setup(config)
			for group, opts in pairs(overrides(colors)) do
				groups[group] = opts
			end
			if config.transparent_bg then
				for _, group in ipairs({ "Normal", "SignColumn", "NvimTreeNormal", "NvimTreeVertSplit", "NeoTreeNormal", "NeoTreeNormalNC" }) do
					groups[group].bg = nil
				end
			end
			for group, opts in pairs(groups) do
				vim.api.nvim_set_hl(0, group, opts)
			end
			vim.g.colors_name = "dracula"
		end

		local function system_mode()
			local result = vim.fn.system({ "gsettings", "get", "org.gnome.desktop.interface", "color-scheme" })
			return result:match("prefer%-light") and "light" or "dark"
		end

		apply(system_mode())

		-- Keep an already-open Neovim synchronized with Noctalia/GNOME changes.
		local timer = vim.uv.new_timer()
		timer:start(3000, 3000, vim.schedule_wrap(function()
			apply(system_mode())
		end))
		vim.api.nvim_create_autocmd("VimLeavePre", {
			once = true,
			callback = function()
				timer:stop()
				timer:close()
			end,
		})
	end,
}

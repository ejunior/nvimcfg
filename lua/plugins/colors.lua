-- Mistura duas cores hexadecimais (#RRGGBB) usando o fator alpha (0.0 a 1.0)
local function blend_hex(fg, bg, alpha)
  local function parse(hex)
    hex = hex:gsub("#", "")
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
  end
  local r1, g1, b1 = parse(fg)
  local r2, g2, b2 = parse(bg)
  local r = math.floor(r1 * alpha + r2 * (1 - alpha) + 0.5)
  local g = math.floor(g1 * alpha + g2 * (1 - alpha) + 0.5)
  local b = math.floor(b1 * alpha + b2 * (1 - alpha) + 0.5)
  return string.format("#%02x%02x%02x", r, g, b)
end

return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      on_highlights = function(hl, c)
        if type(c.bg) ~= "string" or c.bg:sub(1, 1) ~= "#" then
          return
        end

        -- Suaviza o background do código inline (`...`) com alpha = 0.2 e mantém os demais em 1.0 (100%)
        for name, spec in pairs(hl) do
          local is_inline = name == "@markup.raw.markdown_inline"
            or name == "@text.literal.markdown_inline"
            or name == "markdownCode"
          local is_text_bg = is_inline
            or name:match("^@markup%.")
            or name:match("^@text%.literal")
            or name:match("^markdown")
          if is_text_bg and type(spec) == "table" and type(spec.bg) == "string" and spec.bg:sub(1, 1) == "#" then
            spec.bg = blend_hex(spec.bg, c.bg, is_inline and 0.2 or 1.0)
          end
        end

        -- Garante alpha = 0.2 para `@markup.raw.markdown_inline` caso venha como link
        local raw_inline = hl["@markup.raw.markdown_inline"]
        if (type(raw_inline) ~= "table" or not raw_inline.bg)
          and type(c.terminal_black) == "string"
          and c.terminal_black:sub(1, 1) == "#"
        then
          hl["@markup.raw.markdown_inline"] = {
            fg = c.blue,
            bg = blend_hex(c.terminal_black, c.bg, 0.2),
          }
        end
      end,
    },
    config = function(_, opts)
      require("tokyonight").setup(opts)
      vim.cmd.colorscheme("tokyonight")
    end,
  },
  {
    "nvim-mini/mini.icons",
    version = false,
    lazy = true,
    opts = {},
    init = function()
      -- Emula nvim-web-devicons para que lualine, telescope e outros plugins usem mini.icons
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = {
      "nvim-mini/mini.icons",
    },
    opts = {
      options = {
        theme = "tokyonight",
      },
    },
  },
}

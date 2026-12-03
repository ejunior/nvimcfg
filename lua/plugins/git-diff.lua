return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(bufnr)
        local gitsigns = require("gitsigns")

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navegação entre hunks (preserva ]c / [c nativo em modo diff)
        map("n", "]c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gitsigns.nav_hunk("next")
          end
        end, { desc = "Git: Próximo hunk" })

        map("n", "[c", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gitsigns.nav_hunk("prev")
          end
        end, { desc = "Git: Hunk anterior" })

        -- Ações em hunks
        map("n", "<leader>hs", gitsigns.stage_hunk, { desc = "Git: Stage hunk" })
        map("n", "<leader>hr", gitsigns.reset_hunk, { desc = "Git: Reset hunk" })
        map("v", "<leader>hs", function()
          gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, { desc = "Git: Stage hunk selecionado" })
        map("v", "<leader>hr", function()
          gitsigns.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
        end, { desc = "Git: Reset hunk selecionado" })

        map("n", "<leader>hS", gitsigns.stage_buffer, { desc = "Git: Stage buffer" })
        map("n", "<leader>hR", gitsigns.reset_buffer, { desc = "Git: Reset buffer" })
        map("n", "<leader>hu", gitsigns.undo_stage_hunk, { desc = "Git: Desfazer stage do hunk" })
        map("n", "<leader>hp", gitsigns.preview_hunk, { desc = "Git: Preview do hunk" })
        map("n", "<leader>hb", function()
          gitsigns.blame_line({ full = true })
        end, { desc = "Git: Blame completo da linha" })
        map("n", "<leader>hd", gitsigns.diffthis, { desc = "Git: Diff contra o index" })
        map("n", "<leader>hD", function()
          gitsigns.diffthis("~")
        end, { desc = "Git: Diff contra último commit" })

        -- Alternar blame inline
        map("n", "<leader>tb", gitsigns.toggle_current_line_blame, { desc = "Alternar Git blame na linha" })

        -- Text object para hunks (ex: vih, dih, yih)
        map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Selecionar Git hunk" })
      end,
    },
  },
  {
    "sindrets/diffview.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFocusFiles",
      "DiffviewFileHistory",
    },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Git: Abrir Diffview" },
      { "<leader>gx", "<cmd>DiffviewClose<cr>", desc = "Git: Fechar Diffview" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Git: Histórico do arquivo" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Git: Histórico do repositório" },
    },
    opts = {},
  },
}

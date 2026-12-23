return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    keys = {
      -- ]c / [c fall back to built-in diff-mode hunk jumps
      {
        "[c",
        function()
          if vim.wo.diff then return vim.cmd.normal({ "[c", bang = true }) end
          require("gitsigns").nav_hunk("prev", { target = "all" })
        end,
        desc = "Prev Hunk",
      },
      {
        "]c",
        function()
          if vim.wo.diff then return vim.cmd.normal({ "]c", bang = true }) end
          require("gitsigns").nav_hunk("next", { target = "all" })
        end,
        desc = "Next Hunk",
      },
      { "<leader>vb", function() require("gitsigns").blame_line({ full = true }) end,          desc = "Blame line (full)" },
      { "<leader>vB", function() require("gitsigns").blame() end,                              desc = "Blame" },
      { "<leader>vp", function() require("gitsigns").preview_hunk() end,                       desc = "Preview Hunk" },
      { "<leader>vP", function() require("gitsigns").preview_hunk_inline() end,                desc = "Preview Hunk (inline)" },
      { "<leader>vd", function() require("gitsigns").diffthis() end,                           desc = "Diff This" },
      { "<leader>vD", function() require("gitsigns").diffthis("~") end,                        desc = "Diff This (~)" },
      { "<leader>vr", "<cmd>Gitsigns diff --patch<CR>",                                        desc = "Review All Changes" },
    },
    opts = {
      -- current_line_blame = true,
      -- current_line_blame_formatter = "<abbrev_sha> <author_time:%Y.%m.%d %H:%M> <author>: <summary>",
      -- word_diff = true,
    },
  },
  {
    -- diff viewer for Neogit's `d` popup; also standalone via :CodeDiff
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    keys = {
      { "<leader>vw", "<cmd>CodeDiff<CR>",             desc = "Diff Working Tree" },
      { "<leader>vc", "<cmd>CodeDiff HEAD~1 HEAD<CR>", desc = "Diff Last Commit" },
    },
  },
  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "esmuellert/codediff.nvim",

      -- Only one of these is needed, not both.
      -- "nvim-telescope/telescope.nvim",
      "ibhagwan/fzf-lua",
    },
    keys = {
      { "<leader>vv", "<cmd>Neogit<CR>", desc = "Neogit" },
    },
    opts = {
      graph_style = "unicode",
      commit_date_format = "%Y-%m-%d %H:%M",
      log_date_format = "%Y-%m-%d %H:%M",
      remember_settings = false,
      commit_editor = {
        kind = "vsplit",
      },
      integrations = {
        codediff = true,
        fzf_lua = true,
      },
      -- TODO: ui.icons
      -- signs = {
      --   hunk = { "", "" },
      --   item = { "", "" },
      --   section = { "", "" },
      -- },
    },
  },
}

{
  lib,
  pkgs,
  ...
}: let
  zettelPattern = "^" + lib.concatStrings (lib.replicate 12 "%d") + "%-[a-z0-9][a-z0-9%-]*$";
  mapKey = key: action: desc: {
    mode = "n";
    key = "<leader>${key}";
    inherit action;
    options.desc = desc;
  };
in {
  programs.nixvim = {
    enable = true;
    nixpkgs.source = pkgs.path;

    opts = {
      number = true;
      relativenumber = true;
      swapfile = false;
      smoothscroll = true;
      showmode = false;
      tabstop = 2;
      textwidth = 80;
      colorcolumn = "80";
    };

    colorschemes.kanagawa = {
      enable = true;
      settings.theme = "wave";
    };

    autoCmd = [
      {
        event = "FileType";
        pattern = "typst";
        command = "setlocal spell spelllang=en_us";
      }
    ];

    filetype.extension.blood = "blood";
    lsp.servers.blood = {
      enable = true;
      config = {
        cmd = ["blood" "lsp" "--stdio"];
        filetypes = ["blood"];
        root_markers = ["package.blood" ".git"];
      };
    };

    plugins = {
      lsp = {
        enable = true;
        # Project shells and Home Manager supply the server binaries.
        servers =
          lib.genAttrs [
            "gopls"
            "clangd"
            "pyright"
            "julials"
            "fortls"
            "tinymist"
            "rust_analyzer"
            "ts_ls"
          ] (name:
            {
              enable = true;
              package = null;
            }
            // lib.optionalAttrs (name == "rust_analyzer") {
              installCargo = false;
              installRustc = false;
            });
      };

      mini = {
        enable = true;
        modules = {
          icons = {};
          starter = {};
          files = {};
          pick = {};
          git = {};
          diff = {};
          completion = {};
          pairs = {};
          statusline.content.active.__raw = ''
            function()
              local _, mode_hl = MiniStatusline.section_mode({})
              local icon = MiniIcons.get('filetype', vim.bo.filetype)
              local git = vim.b.minigit_summary
              local branch = (git and git.head_name) and (' ' .. git.head_name) or ""
              -- %p puts line 1 at 1%; this makes the first line 0%
              local line, last = vim.fn.line('.'), vim.fn.line('$')
              local percent = last > 1 and math.floor((line - 1) * 100 / (last - 1)) or 0
              return MiniStatusline.combine_groups({
                { hl = mode_hl, strings = { icon, '%t', vim.bo.modified and '●' or "" } },
                { hl = 'MiniStatuslineDevinfo', strings = { branch } },
                '%<',
                { hl = 'MiniStatuslineFilename', strings = {} },
                '%=',
                { hl = 'MiniStatuslineDevinfo', strings = { percent .. '%%' } },
                { hl = mode_hl, strings = { '%l:' .. vim.fn.charcol('.') } },
              })
            end
          '';
        };
      };
      typst-preview.enable = true;
    };

    keymaps = [
      (mapKey "ff" "<cmd>Pick files<cr>" "Find files")
      (mapKey "fg" "<cmd>Pick grep_live<cr>" "Live grep")
      (mapKey "fb" "<cmd>Pick buffers<cr>" "Buffers")
      (mapKey "fh" "<cmd>Pick help<cr>" "Help tags")
      (mapKey "fr" "<cmd>Pick resume<cr>" "Resume last picker")
      (mapKey "e" "<cmd>lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<cr>" "Explorer (current file)")
      (mapKey "E" "<cmd>lua MiniFiles.open(vim.uv.cwd())<cr>" "Explorer (cwd)")
    ];
  };
}

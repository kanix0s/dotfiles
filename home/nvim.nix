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
      render-markdown.enable = true;
      obsidian = {
        enable = true;
        settings = {
          legacy_commands = false;
          workspaces = [
            {
              name = "zettelkasten";
              path = "~/Documents/Documents - MattBook/zettelkasten";
            }
          ];
          picker.name = "mini.pick";
          notes_subdir = "01 - Inbox";
          new_notes_location = "notes_subdir";
          note.template = "thought.md";
          note_id_func.__raw = ''
            function(title)
              assert(title, 'Enter a title for the new zettel')
              if title:match('${zettelPattern}') and not title:find('--', 1, true) and not vim.endswith(title, '-') then
                return title
              end
              local slug = vim.fn.tolower(title):gsub('[^a-z0-9]+', '-'):gsub('^-', ""):gsub('-$', "")
              assert(slug ~= "", 'The zettel title needs at least one letter or digit')
              return os.date('%Y%m%d%H%M') .. '-' .. slug
            end
          '';
          note_path_func.__raw = ''
            function(spec)
              local path = spec.dir / (spec.id .. '.md')
              assert(not vim.uv.fs_lstat(tostring(path)), 'Note already exists: ' .. tostring(path))
              return path
            end
          '';
          frontmatter.enabled = false;
          templates = {
            folder = "99 - Metadata/templates";
            date_format = "YYYY-MM-DD";
            customizations = {
              thought.notes_subdir = "01 - Inbox";
              input.notes_subdir = "02 - Input";
              output.notes_subdir = "03 - Output";
              poem.notes_subdir = "04 - Poetry";
            };
            substitutions.date.__raw = ''
              function(ctx, format)
                -- A supplied timestamp can be older than today; keep `created` in sync with it.
                local id = ctx.type == 'clone_template' and tostring(ctx.partial_note.id)
                if not format and id and id:match('${zettelPattern}') then
                  return id:sub(1, 4) .. '-' .. id:sub(5, 6) .. '-' .. id:sub(7, 8)
                end
                return require('obsidian.date').format(os.time(), format or Obsidian.opts.templates.date_format)
              end
            '';
          };
          link = {
            format = "shortest";
            auto_update = false;
            style.__raw = ''
              function(opts)
                local path = tostring(opts.path or "")
                if path ~= "" then
                  path = vim.fs.basename(path):gsub('%.md$', "")
                elseif not opts.anchor and not opts.block then
                  path = opts.label or "" -- Display label for the completion menu, not inserted text.
                end
                local anchor = opts.anchor
                if type(anchor) == 'table' then anchor = '#' .. anchor.header end
                return require('obsidian.builtin').wiki_link({ path = path, anchor = anchor, block = opts.block })
              end
            '';
          };
          completion.create_new = false;
          attachments.folder = "/99 - Metadata/attachments";
          daily_notes.enabled = false;
          ui.enable = false; # render-markdown handles display.
        };
      };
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

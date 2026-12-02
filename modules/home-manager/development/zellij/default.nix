{
  pkgs,
  lib,
  config,
  ...
}:
let
  c = config.lib.stylix.colors.withHashtag;

  # Reconnects to the last ssh target run in this zellij session; bound
  # to "Shift s" below. See files/record-ssh.zsh for how it's recorded.
  resumeSsh = pkgs.writeShellScriptBin "zellij-resume-ssh" (
    builtins.readFile ./files/zellij-resume-ssh.sh
  );

  # zjstatus instead of compact-bar: compact-bar can't hide its swap
  # layout label ("BASE"). Locked is our base mode, so it's shown dimmed.
  topBar = ''
    default_tab_template {
        pane size=1 borderless=true {
            plugin location="zjstatus" {
                format_left  "{tabs}"
                format_right "{mode}#[fg=${c.base03}]({session}) "
                format_space ""
                mode_locked  "#[fg=${c.base03}] {name} "
                mode_normal  "#[fg=${c.base09},bold] {name} "

                tab_normal    "#[fg=${c.base05},bg=${c.base02}] {name} "
                tab_active    "#[fg=${c.base01},bg=${c.base0E},bold] {name} "
            }
        }
        children
    }
  '';

  # Tabs opened from a layout file don't inherit the session's template,
  # so this one repeats the top bar.
  resumeSshLayout = pkgs.writeText "resume-ssh.kdl" ''
    layout {
    ${topBar}
        tab {
            pane command="zellij-resume-ssh"
        }
    }
  '';
in
{
  home.packages = [ resumeSsh ];

  # Records ssh targets for zellij-resume-ssh; only useful inside zellij.
  programs.zsh.initContent = builtins.readFile ./files/record-ssh.zsh;

  stylix.targets.zellij.enable = true;

  programs.zellij = {
    enable = true;

    plugins = [ pkgs.zellijPlugins.zjstatus ];

    # One top bar (tabs left; mode and session right) and no bottom hint bar.
    layouts.compact-top = ''
      layout {
      ${topBar}
      }
    '';
    settings = {
      default_layout = "compact-top";
      # Plain rectangular tabs instead of arrow-shaped separators.
      simplified_ui = true;
      show_startup_tips = false;
      show_release_notes = false;

      # $SHELL is unreliable in some contexts, so pin it. mkDefault lets
      # another home override it with a plain assignment.
      default_shell = lib.mkDefault "zsh";

      # Start locked so zellij never steals zsh/nvim keybinds; Ctrl g unlocks.
      default_mode = "locked";

      # No borders around panes.
      pane_frames = false;
    };

    themes.stylix.themes.default = {
      # list_selected.background = lib.mkForce c.base02;
      text_selected.background = lib.mkForce c.base02;
    };

    extraConfig = ''
      keybinds clear-defaults=true {
          locked {
              bind "Ctrl g" { SwitchToMode "normal"; }
          }
          pane {
              bind "h" "left" { MoveFocus "left"; }
              bind "j" "down" { MoveFocus "down"; }
              bind "k" "up" { MoveFocus "up"; }
              bind "l" "right" { MoveFocus "right"; }
              bind "c" { SwitchToMode "renamepane"; PaneNameInput 0; }
              bind "d" { NewPane "down"; SwitchToMode "locked"; }
              bind "e" { TogglePaneEmbedOrFloating; SwitchToMode "locked"; }
              bind "f" { ToggleFocusFullscreen; SwitchToMode "locked"; }
              bind "i" { TogglePanePinned; SwitchToMode "locked"; }
              bind "n" { NewPane; SwitchToMode "locked"; }
              bind "p" { SwitchFocus; }
              bind "Ctrl a" { SwitchToMode "locked"; }
              bind "r" { NewPane "right"; SwitchToMode "locked"; }
              bind "s" { NewPane "stacked"; SwitchToMode "locked"; }
              bind "Shift s" { Run "zellij-resume-ssh"; SwitchToMode "locked"; }
              bind "w" { ToggleFloatingPanes; SwitchToMode "locked"; }
              bind "x" { CloseFocus; SwitchToMode "locked"; }
              bind "z" { TogglePaneFrames; SwitchToMode "locked"; }
          }
          tab {
              bind "h" "left" "up" "k" { GoToPreviousTab; }
              bind "l" "right" "down" "j" { GoToNextTab; }
              bind "1" { GoToTab 1; SwitchToMode "locked"; }
              bind "2" { GoToTab 2; SwitchToMode "locked"; }
              bind "3" { GoToTab 3; SwitchToMode "locked"; }
              bind "4" { GoToTab 4; SwitchToMode "locked"; }
              bind "5" { GoToTab 5; SwitchToMode "locked"; }
              bind "6" { GoToTab 6; SwitchToMode "locked"; }
              bind "7" { GoToTab 7; SwitchToMode "locked"; }
              bind "8" { GoToTab 8; SwitchToMode "locked"; }
              bind "9" { GoToTab 9; SwitchToMode "locked"; }
              bind "[" { BreakPaneLeft; SwitchToMode "locked"; }
              bind "]" { BreakPaneRight; SwitchToMode "locked"; }
              bind "b" { BreakPane; SwitchToMode "locked"; }
              bind "n" { NewTab; SwitchToMode "locked"; }
              bind "Shift s" {
                  NewTab {
                      layout "${resumeSshLayout}"
                  }
                  SwitchToMode "locked"
              }
              bind "r" { SwitchToMode "renametab"; TabNameInput 0; }
              bind "s" { ToggleActiveSyncTab; SwitchToMode "locked"; }
              bind "Ctrl t" { SwitchToMode "locked"; }
              bind "x" { CloseTab; SwitchToMode "locked"; }
              bind "tab" { ToggleTab; }
          }
          resize {
              bind "h" "left" { Resize "Increase left"; }
              bind "j" "down" { Resize "Increase down"; }
              bind "k" "up" { Resize "Increase up"; }
              bind "l" "right" { Resize "Increase right"; }
              bind "H" { Resize "Decrease left"; }
              bind "J" { Resize "Decrease down"; }
              bind "K" { Resize "Decrease up"; }
              bind "L" { Resize "Decrease right"; }
              bind "Ctrl r" { SwitchToMode "locked"; }
          }
          move {
              bind "h" "left" { MovePane "left"; }
              bind "j" "down" { MovePane "down"; }
              bind "k" "up" { MovePane "up"; }
              bind "l" "right" { MovePane "right"; }
              bind "Ctrl m" { SwitchToMode "locked"; }
              bind "n" { MovePane; }
              bind "p" { MovePaneBackwards; }
              bind "tab" { MovePane; }
          }
          scroll {
              bind "e" { EditScrollback; SwitchToMode "locked"; }
              bind "s" { SwitchToMode "entersearch"; SearchInput 0; }
          }
          search {
              bind "c" { SearchToggleOption "CaseSensitivity"; }
              bind "n" { Search "down"; }
              bind "o" { SearchToggleOption "WholeWord"; }
              bind "p" { Search "up"; }
              bind "w" { SearchToggleOption "Wrap"; }
          }
          session {
              bind "a" {
                  LaunchOrFocusPlugin "zellij:about" {
                      floating true
                      move_to_focused_tab true
                  }
                  SwitchToMode "locked"
              }
              bind "c" {
                  LaunchOrFocusPlugin "configuration" {
                      floating true
                      move_to_focused_tab true
                  }
                  SwitchToMode "locked"
              }
              bind "l" {
                  LaunchOrFocusPlugin "zellij:layout-manager" {
                      floating true
                      move_to_focused_tab true
                  }
                  SwitchToMode "locked"
              }
              bind "Ctrl u" { SwitchToMode "locked"; }
              bind "p" {
                  LaunchOrFocusPlugin "plugin-manager" {
                      floating true
                      move_to_focused_tab true
                  }
                  SwitchToMode "locked"
              }
              bind "s" {
                  LaunchOrFocusPlugin "zellij:share" {
                      floating true
                      move_to_focused_tab true
                  }
                  SwitchToMode "locked"
              }
              bind "w" {
                  LaunchOrFocusPlugin "session-manager" {
                      floating true
                      move_to_focused_tab true
                  }
                  SwitchToMode "locked"
              }
              bind "d" { Detach; }
          }
          shared_except "locked" {
              bind "Alt left" { MoveFocusOrTab "left"; }
              bind "Alt down" { MoveFocus "down"; }
              bind "Alt up" { MoveFocus "up"; }
              bind "Alt right" { MoveFocusOrTab "right"; }
              bind "Alt +" { Resize "Increase"; }
              bind "Alt -" { Resize "Decrease"; }
              bind "Alt =" { Resize "Increase"; }
              bind "Alt [" { PreviousSwapLayout; }
              bind "Alt ]" { NextSwapLayout; }
              bind "Alt f" { ToggleFloatingPanes; }
              bind "Ctrl g" { SwitchToMode "locked"; }
              bind "Alt h" { MoveFocusOrTab "left"; }
              bind "Alt i" { MoveTab "left"; }
              bind "Alt j" { MoveFocus "down"; }
              bind "Alt k" { MoveFocus "up"; }
              bind "Alt l" { MoveFocusOrTab "right"; }
              bind "Alt n" { NewPane; }
              bind "Alt o" { MoveTab "right"; }
              bind "Alt p" { TogglePaneInGroup; }
              bind "Alt Shift p" { ToggleGroupMarking; }
              bind "Ctrl Shift q" { Quit; }
              bind "Ctrl Shift h" { MovePane "left"; SwitchToMode "locked"; }
              bind "Ctrl Shift j" { MovePane "down"; SwitchToMode "locked"; }
              bind "Ctrl Shift k" { MovePane "up"; SwitchToMode "locked"; }
              bind "Ctrl Shift l" { MovePane "right"; SwitchToMode "locked"; }
          }
          shared_except "locked" "move" {
              bind "Ctrl m" { SwitchToMode "move"; }
          }
          shared_except "locked" "session" {
              bind "Ctrl u" { SwitchToMode "session"; }
          }
          shared_except "locked" "scroll" "search" {
              bind "Ctrl s" { SwitchToMode "scroll"; }
              bind "Ctrl f" { ToggleFloatingPanes; SwitchToMode "locked"; }
          }
          shared_except "locked" "tab" {
              bind "Ctrl t" { SwitchToMode "tab"; }
          }
          shared_except "locked" "pane" {
              bind "Ctrl p" { SwitchToMode "pane"; }
          }
          shared_except "locked" "resize" {
              bind "Ctrl r" { SwitchToMode "resize"; }
          }
          shared_except "normal" "locked" "entersearch" {
              bind "enter" { SwitchToMode "locked"; }
          }
          shared_except "locked" "entersearch" "renametab" "renamepane" {
              bind "esc" { SwitchToMode "locked"; }
          }
          shared_among "scroll" "search" {
              bind "h" "left" "Ctrl b" "PageUp" { PageScrollUp; }
              bind "l" "right" "Ctrl f" "PageDown" { PageScrollDown; }
              bind "j" "down" { ScrollDown; }
              bind "k" "up" { ScrollUp; }
              bind "Ctrl c" { ScrollToBottom; SwitchToMode "locked"; }
              bind "d" { HalfPageScrollDown; }
              bind "Ctrl s" { SwitchToMode "locked"; }
              bind "u" { HalfPageScrollUp; }
          }
          entersearch {
              bind "Ctrl c" { SwitchToMode "scroll"; }
              bind "esc" { SwitchToMode "scroll"; }
              bind "enter" { SwitchToMode "search"; }
          }
          renametab {
              bind "esc" { UndoRenameTab; SwitchToMode "tab"; }
          }
          shared_among "renametab" "renamepane" {
              bind "Ctrl c" { SwitchToMode "locked"; }
          }
          renamepane {
              bind "esc" { UndoRenamePane; SwitchToMode "pane"; }
          }
      }
    '';
  };
}

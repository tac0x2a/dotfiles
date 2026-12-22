-- Rex configuration
-- Managed by dotfiles (stowed to ~/.config/rex/init.lua)

-- Focus next pane with Ctrl+O
rex.bind("ctrl+o", "pane.focus_next")

-- Emacs-style Copy Mode keybindings (Cmd as Meta)
rex.bind("copy/ctrl+p", "pane.copy_mode.move", { to = "up" })
rex.bind("copy/ctrl+n", "pane.copy_mode.move", { to = "down" })
rex.bind("copy/ctrl+b", "pane.copy_mode.move", { to = "left" })
rex.bind("copy/ctrl+f", "pane.copy_mode.move", { to = "right" })
rex.bind("copy/ctrl+a", "pane.copy_mode.move", { to = "line_start" })
rex.bind("copy/ctrl+e", "pane.copy_mode.move", { to = "line_end" })
rex.bind("copy/cmd+f", "pane.copy_mode.move", { to = "word_forward" })
rex.bind("copy/cmd+b", "pane.copy_mode.move", { to = "word_backward" })
rex.bind("copy/ctrl+v", "pane.copy_mode.move", { to = "page_down" })
rex.bind("copy/cmd+v", "pane.copy_mode.move", { to = "page_up" })
rex.bind("copy/cmd+shift+,", "pane.copy_mode.move", { to = "history_top" })
rex.bind("copy/cmd+shift+.", "pane.copy_mode.move", { to = "history_bottom" })

rex.bind("copy/ctrl+space", "pane.copy_mode.select", { mode = "char" })
rex.bind("copy/cmd+w", "pane.copy_mode.yank")
rex.bind("copy/ctrl+k", "pane.copy_mode.copy_to_line_end")

rex.bind("copy/ctrl+s", "pane.copy_mode.search", { direction = "forward" })
rex.bind("copy/ctrl+r", "pane.copy_mode.search", { direction = "backward" })
rex.bind("copy/ctrl+g", "pane.copy_mode.exit")

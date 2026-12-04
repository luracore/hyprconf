hl.window_rule({
  name = "fix-xwayland-drags",
  match = {
    class      = "^$",
    title      = "^$",
    xwayland   = true,
    float      = true,
    fullscreen = false,
    pin        = false,
  },
  no_focus = true,
})

hl.window_rule({
  name = "move-hyprland-run",
  match = {
    class = "hyprland-run",
  },
  move = "20 monitor_h-120",
  float = true,
})

hl.window_rule({
  name = "package-app",
  match = {
    class = "^lura-repos$",
  },
  float = true,
  size = "1300 780",
  center = true,
})

-- namespaces do Lura Power, Lura Launch, Lura Settings e da barra
hl.layer_rule({
  name = "blur-bar-overlays",
  match = {
    namespace = "^lura-(power|launch|settings)$",
  },
  blur = true,
})

return {
    profiles = {
        default = {
            center = {},
            leading = {
                "workspaces",
                "app-menu",
            },
            trailing = {
                "volume",
                "wifi",
                "control-center",
                "battery-details",
                "clock",
            },
            widgets = {
                workspaces = {
                    compact = true,
                    indicator = "dots",
                    occupiedBackground = false,
                    showColumnGroups = false,
                },
                clock = {
                    date = false,
                    icon = false,
                },
                ["battery-details"] = {
                    percent = "inside",
                },
                stats = {
                    variant = "meters",
                },
            },
            theme = "wallpaper",
            scheme = "content",
            workspaceBar = {
                height = 32,
                backgroundOpacity = 0,
                transparentBackground = true,
                position = "left",
            },
        },
    },
    profile = "default",
}

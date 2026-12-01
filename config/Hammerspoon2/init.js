// Hammerspoon 2 entry point. Each require() loads one file from this directory.
// ~/.config/Hammerspoon2 should link to config/hammerspoon in the nix-config repo:
// edit, then reload (menu bar icon, or hs.reload() in the console). No build step.

// One timeout for every Accessibility call (v1 could set it per element). The macOS
// default waits ~6 s on a hung app, longer than macOS lets an event tap callback run.
hs.accessibilityTimeout = 0.5

// Mission Control
require("./mission_control_focus.js")
require("./mission_control_spotlight.js")
const missionControlScroll = require("./mission_control_scroll.js")

// Windows
require("./focus_after_close.js")
require("./green_button_fill.js")

// Safari
const safariTabScroll = require("./safari_tab_scroll.js")

// Mouse
require("./mouse_side_buttons.js")

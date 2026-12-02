// Hammerspoon 2 entry point. ~/.config/Hammerspoon2 links to config/Hammerspoon2
// in nix-config (dotfiles.live), so edits apply on reload, without a switch.

// Every event tap and accessibility query below needs this
if (!hs.permissions.checkAccessibility()) hs.permissions.requestAccessibility()

// Applies to every accessibility call. The macOS default waits ~6 s on a hung
// app, longer than an event tap callback is allowed to take.
hs.accessibilityTimeout = 0.5

// Modules kept in globals are reachable from the console

// Mission Control
require("./mission_control_spotlight.js")
const missionControlScroll = require("./mission_control_scroll.js")

// Windows
require("./focus_after_close.js")
// Off for now: double-click the title bar to fill instead
// const greenButtonFill = require("./green_button_fill.js")

// Dock
require("./dock_minimized.js")

// Safari
const safariTabScroll = require("./safari_tab_scroll.js")

// Mouse
require("./mouse_side_buttons.js")

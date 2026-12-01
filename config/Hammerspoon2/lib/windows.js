// lib/windows.js

// The frontmost normal, visible window on screen, or null.
function topWindow() {
  return hs.window.orderedWindows().find((win) => win.isStandard && win.isVisible) ?? null
}

module.exports = { topWindow }

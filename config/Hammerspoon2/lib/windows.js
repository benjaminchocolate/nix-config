function topWindow() {
  return hs.window.orderedWindows().find((win) => win.isStandard && win.isVisible) ?? null
}

module.exports = { topWindow }

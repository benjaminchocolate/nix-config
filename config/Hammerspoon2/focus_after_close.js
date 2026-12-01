// When you close the last window of the frontmost app, macOS leaves that
// (now windowless) app focused. This focuses the next window in the stack instead.

const { topWindow } = require("./lib/windows.js")

const delay = 0.15 // give macOS a moment to settle focus on its own first

/** @param {string | null} closedAppName */
function focusNextWindow(closedAppName) {
  const front = hs.application.frontmost()
  if (!front || front.name !== closedAppName) return // macOS already moved on

  // isStandard: Finder reports its desktop as a focused window
  if (front.focusedWindow?.isStandard) return

  topWindow()?.focus()
}

hs.windowfilter.defaultFilter.on("windowDestroyed", (_win, appName) => {
  hs.timer.doAfter(delay, () => focusNextWindow(appName))
})

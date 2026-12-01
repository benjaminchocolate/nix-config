// focus_after_close.js
// When you close the last window of the frontmost app, macOS leaves that
// (now windowless) app focused. This focuses the next window in the stack instead.

const { topWindow } = require("./lib/windows.js")

const delay = 0.15 // give macOS a moment to settle focus on its own first

/** @param {string | null} closedAppName */
function focusNextWindow(closedAppName) {
  const front = hs.application.frontmost()

  // macOS already switched apps (e.g. the app quit): nothing to do
  if (!front || front.name !== closedAppName) return

  // The app still has another window focused: macOS handled it
  if (front.focusedWindow) return

  // Otherwise focus the topmost normal, visible window on screen
  topWindow()?.focus()
}

hs.windowfilter.defaultFilter.on("windowDestroyed", (_win, appName) => {
  hs.timer.doAfter(delay, () => focusNextWindow(appName))
})

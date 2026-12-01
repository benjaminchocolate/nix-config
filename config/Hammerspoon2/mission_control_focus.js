// mission_control_focus.js
// After you pick a window in Mission Control, macOS sometimes raises it
// without giving it keyboard focus. This listens for Mission Control closing
// (the Dock's AXExposeExit accessibility notification) and focuses the top window.

const { DOCK, dockApp } = require("./lib/dock.js")
const { topWindow } = require("./lib/windows.js")

const delay = 0.3 // let the exit animation finish before checking focus

function focusTopWindow() {
  const top = topWindow()
  if (!top) return // e.g. you picked an empty Space

  // Only act when the raised window and the focused window disagree
  if (hs.window.focusedWindow()?.id !== top.id) top.focus()
}

function onExposeExit() {
  hs.timer.doAfter(delay, focusTopWindow)
}

function watchDock() {
  const dock = dockApp()?.axElement()
  if (!dock) return
  try {
    hs.ax.on(dock, "AXExposeExit", onExposeExit)
  } catch (err) {
    console.error("mission_control_focus: can't watch the Dock:", err)
  }
}

watchDock()

// If the Dock restarts (e.g. `killall Dock`), its watcher is dropped with it:
// re-attach to the new process
hs.application.on("didLaunch", (app) => {
  if (app?.bundleID === DOCK) hs.timer.doAfter(1, watchDock)
})

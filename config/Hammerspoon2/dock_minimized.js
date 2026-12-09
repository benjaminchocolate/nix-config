// Minimized windows in the Dock: swap click and ⌘-click, so a plain click
// opens the window on the current desktop instead of its original one

const types = hs.eventtap.eventTypes

/** @type {string[] | null} */
let newFlags = null // modifiers for the click in progress

hs.eventtap
  .addWatcher([types.leftMouseDown, types.leftMouseUp], (event) => {
    if (event.code === types.leftMouseDown) {
      newFlags = null
      // Leave clicks with other modifiers alone
      if (event.flags.some((mod) => ["alt", "ctrl", "shift"].includes(mod))) return hs.eventtap.emit

      const pos = event.location
      const el = hs.ax.elementAtPoint(new HSPoint(pos.x, pos.y))
      if (el?.subrole === "AXMinimizedWindowDockItem") {
        newFlags = event.flags.includes("cmd") ? [] : ["cmd"]
      }
    }
    if (newFlags) event.flags = newFlags
    return hs.eventtap.emit
  })
  ?.start()

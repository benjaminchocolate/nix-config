// green_button_fill.js
// Green button: plain click acts like ⌥-click (native Fill)

const types = hs.eventtap.eventTypes
const MODIFIERS = ["alt", "cmd", "ctrl", "shift"]
let onGreen = false

/** @param {Record<string, number>} pos */
function isGreenButton(pos) {
  const el = hs.ax.elementAtPoint(new HSPoint(pos.x, pos.y))
  return el?.subrole === "AXFullScreenButton"
}

hs.eventtap.addWatcher([types.leftMouseDown, types.leftMouseUp], (event) => {
  // leave modified clicks alone
  if (event.flags.some((mod) => MODIFIERS.includes(mod))) return hs.eventtap.emit

  if (event.code === types.leftMouseDown) {
    onGreen = isGreenButton(event.location)
  }
  if (onGreen) {
    event.flags = ["alt"]
    if (event.code === types.leftMouseUp) onGreen = false
  }
  return hs.eventtap.emit // pass the (edited) event through
})?.start()

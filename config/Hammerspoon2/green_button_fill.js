// Green button: plain click zooms the window, like ⌥-click (native Fill)
//
// Console: greenButtonFill.debug = true   // log what each click hit and how it was handled

const M = { debug: false }

const types = hs.eventtap.eventTypes
const MODIFIERS = ["alt", "cmd", "ctrl", "shift"]
// The button's own zoom action. Faking ⌥ on the click instead fails now and
// then (right after dragging a window), even with ⌥ on every event.
const ZOOM_ACTION = "AXZoomWindow"

/** @type {HSAXElement | null} */
let zoomTarget = null // green button whose click is being swallowed
let altClick = false // fallback for a button without ZOOM_ACTION: fake ⌥ after all

/** @param {...any} values */
function log(...values) {
  if (M.debug) console.log("green_button_fill:", ...values)
}

/** @param {Record<string, number>} pos */
function greenButtonAt(pos) {
  const el = hs.ax.elementAtPoint(new HSPoint(pos.x, pos.y))
  log(el?.role ?? "(nothing)", el?.subrole ?? "", "at", pos.x, pos.y)
  // In full screen the same button reports AXZoomButton (exit full screen): leave that alone
  return el?.subrole === "AXFullScreenButton" ? el : null
}

// Drag events matter too: the mouse often moves a little during a click
const CLICK_TYPES = [types.leftMouseDown, types.leftMouseDragged, types.leftMouseUp]

hs.eventtap
  .addWatcher(CLICK_TYPES, (event) => {
    if (event.code === types.leftMouseDown) {
      zoomTarget = null
      altClick = false
      if (event.flags.some((mod) => MODIFIERS.includes(mod))) return hs.eventtap.emit

      const button = greenButtonAt(event.location)
      if (!button) return hs.eventtap.emit

      const actions = button.actionNames()
      log("actions:", actions.join(", "))
      if (actions.includes(ZOOM_ACTION)) zoomTarget = button
      else altClick = true
    }

    if (zoomTarget) {
      if (event.code === types.leftMouseUp) {
        const button = zoomTarget
        zoomTarget = null
        // After the tap returns, so a slow app can't stall the mouse
        hs.timer.doAfter(0, () => {
          log(ZOOM_ACTION, button.performAction(ZOOM_ACTION) ? "done" : "refused")
        })
      }
      return hs.eventtap.consume
    }

    if (altClick) {
      event.flags = ["alt"]
      log(event.name, "+ alt")
      if (event.code === types.leftMouseUp) altClick = false
    }
    return hs.eventtap.emit
  })
  ?.start()

module.exports = M

// In Mission Control, the mouse wheel switches desktops (like a 3-finger swipe).
// Everywhere else, scrolling is left alone.
//
// Console: missionControlScroll.tap?.stop()   // off until the next reload

const { missionControlOpen } = require("./lib/mission_control.js")

const M = {
  // Goal, like GNOME's overview: wheel toward you -> right, away -> left.
  // true gets that with Mos reversing the wheel; without Mos it's false.
  invert: true,
  cooldown: 0.35, // seconds; one switch per cooldown however fast the wheel spins
  tap: /** @type {HSEventTap | null} */ (null),
  missionControlOpen, // for testing from the console
}

// Hammerspoon 2 can't tell trackpad scrolls from wheel scrolls, so trackpad
// events (dozens a second) reach this tap too: don't ask WindowManager every time.
const CACHE_SECONDS = 0.1
let cachedOpen = false
let checkedAt = -Infinity

function missionControlOpenCached() {
  const now = hs.timer.secondsSinceEpoch()
  if (now - checkedAt >= CACHE_SECONDS) {
    cachedOpen = missionControlOpen()
    checkedAt = now
  }
  return cachedOpen
}

let lastSwitch = -Infinity

/**
 * @param {number} delta
 * @returns {"left" | "right" | null}
 */
function directionFor(delta) {
  const now = hs.timer.secondsSinceEpoch()
  if (delta === 0 || now - lastSwitch < M.cooldown) return null
  lastSwitch = now
  if (M.invert) delta = -delta
  return delta < 0 ? "right" : "left"
}

M.tap = hs.eventtap.addWatcher([hs.eventtap.eventTypes.scrollWheel], (event) => {
  if (!missionControlOpenCached()) return hs.eventtap.emit

  const dir = directionFor(event.scrollingDeltaY)
  // Without fn, macOS ignores a synthetic ctrl+arrow for switching desktops
  // (real arrow keys carry the fn flag)
  if (dir) hs.eventtap.keyStroke(["ctrl", "fn"], dir)
  return hs.eventtap.consume
})
M.tap?.start()

module.exports = M

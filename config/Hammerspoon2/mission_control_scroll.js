// mission_control_scroll.js
// In Mission Control, the mouse wheel switches desktops (like a 3-finger swipe).
// Everywhere else, scrolling is left alone.
//
// Console (init.js keeps this module as missionControlScroll):
//   missionControlScroll.invert = true    // flip the direction
//   missionControlScroll.tap?.stop()      // off until the next reload

const { missionControlOpen } = require("./lib/dock.js")

const M = {
  invert: false,  // flip to true if the scroll direction feels backwards
  cooldown: 0.35, // seconds to ignore the wheel after a switch (animation time)
  tap: /** @type {HSEventTap | null} */ (null),
  missionControlOpen, // exposed so you can test it
}

// Hammerspoon 2 can't tell trackpad scrolls from wheel scrolls (v1 read the
// scroll phase), so trackpad events reach this tap too, dozens per second.
// Ask the Dock at most once per CACHE_SECONDS instead of on every event.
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

// Wheel -> desktop switch ----------------------------------------------------
let lastSwitch = -Infinity // "never switched yet"

// Turn one wheel event into "left", "right", or null (do nothing).
// Rule: one switch, then ignore the wheel until the cooldown passes.
// Keep scrolling and it steps one desktop per cooldown.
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
  if (!missionControlOpenCached()) return hs.eventtap.emit // pass the scroll through untouched

  const dir = directionFor(event.scrollingDeltaY)
  if (dir) {
    // Real arrow keys carry the fn flag; without it macOS ignores a
    // synthetic ctrl+arrow for space switching.
    hs.eventtap.keyStroke(["ctrl", "fn"], dir)
  }
  return hs.eventtap.consume // swallow the scroll so Mission Control never sees it
})
M.tap?.start()

module.exports = M

// mission_control_spotlight.js
// Pressing the Spotlight shortcut inside Mission Control closes
// Mission Control first, then opens Spotlight.

const { missionControlOpen } = require("./lib/dock.js")

const SPOTLIGHT_MODS = ["cmd"]
const SPOTLIGHT_KEY = "space"
// Wait for mission_control_focus.js to focus the top window first (0.3 s after
// Mission Control closes), or that focus change would close Spotlight again
const spotlightDelay = 0.5

// event.flags also lists side-specific names ("leftCmd"); compare generic ones only
const GENERIC_MODS = ["cmd", "alt", "ctrl", "shift", "fn"]

/**
 * @param {string[]} flags
 * @param {string[]} wanted
 */
function modsAreExactly(flags, wanted) {
  const held = flags.filter((mod) => GENERIC_MODS.includes(mod))
  return held.length === wanted.length && wanted.every((mod) => held.includes(mod))
}

hs.eventtap.addWatcher([hs.eventtap.eventTypes.keyDown], (event) => {
  if (event.keyCode !== hs.keycodes.map[SPOTLIGHT_KEY]
      || !modsAreExactly(event.flags, SPOTLIGHT_MODS)) {
    return hs.eventtap.emit // not the Spotlight shortcut: pass through
  }
  // normal Cmd-Space: Spotlight handles it
  if (!missionControlOpen()) return hs.eventtap.emit

  hs.screen.closeMissionControl()
    .then(() => hs.timer.doAfter(spotlightDelay, () => {
      hs.eventtap.keyStroke(SPOTLIGHT_MODS, SPOTLIGHT_KEY)
    }))
    .catch((err) => console.error("mission_control_spotlight:", err))
  return hs.eventtap.consume // swallow the original press
})?.start()

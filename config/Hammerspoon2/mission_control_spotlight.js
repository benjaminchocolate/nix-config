// Pressing the Spotlight shortcut inside Mission Control closes
// Mission Control first, then opens Spotlight.

const { missionControlOpen } = require("./lib/mission_control.js")

const SPOTLIGHT_MODS = ["cmd"]
const SPOTLIGHT_KEY = "space"

// event.flags also lists side-specific names ("leftCmd"), so compare generic ones only
const GENERIC_MODS = ["cmd", "alt", "ctrl", "shift", "fn"]

/**
 * @param {string[]} flags
 * @param {string[]} wanted
 */
function modsAreExactly(flags, wanted) {
  const held = flags.filter((mod) => GENERIC_MODS.includes(mod))
  return held.length === wanted.length && wanted.every((mod) => held.includes(mod))
}

hs.eventtap
  .addWatcher([hs.eventtap.eventTypes.keyDown], (event) => {
    if (
      event.keyCode !== hs.keycodes.map[SPOTLIGHT_KEY] ||
      !modsAreExactly(event.flags, SPOTLIGHT_MODS) ||
      !missionControlOpen()
    ) {
      return hs.eventtap.emit
    }

    // Spotlight can't open over Mission Control; this resolves once it's gone
    hs.screen
      .closeMissionControl()
      .then(() => hs.eventtap.keyStroke(SPOTLIGHT_MODS, SPOTLIGHT_KEY))
      .catch((err) => console.error("mission_control_spotlight:", err))
    return hs.eventtap.consume
  })
  ?.start()

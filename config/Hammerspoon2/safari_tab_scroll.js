// Scroll Safari's tab bar sideways with a normal mouse wheel (no Shift needed).
// Trackpad scrolls over the tab bar get converted too: Hammerspoon 2 can't
// tell them from a wheel.
//
// Console:
//   safariTabScroll.debug()       // hover the tab bar within 3 s, prints what's under the cursor
//   safariTabScroll.tap?.stop()   // off until the next reload

const SAFARI = "com.apple.Safari"
const TOP_BAND = 150 // px from the top of the Safari window that can hold the tab bar

/** @param {Record<string, number>} pos */
function elementAt(pos) {
  return hs.ax.elementAtPoint(new HSPoint(pos.x, pos.y))
}

/** @param {Record<string, number>} pos */
function overSafariTabBar(pos) {
  // Cheap checks before asking accessibility
  if (hs.application.frontmost()?.bundleID !== SAFARI) return false
  const f = hs.window.focusedWindow()?.frame
  if (!f) return false
  if (pos.x < f.x || pos.x > f.x + f.w || pos.y < f.y || pos.y > f.y + TOP_BAND) {
    return false
  }

  // Safari's tab bar (from debug): AXRadioButton -> AXOpaqueProviderGroup -> AXWindow.
  // A radio button inside a web page has an AXWebArea in between, so reject that.
  let el = elementAt(pos)
  let sawTab = false
  for (let i = 0; i < 8 && el; i++) {
    if (el.role === "AXRadioButton") sawTab = true
    if (el.role === "AXWebArea") return false
    if (el.role === "AXWindow") return sawTab
    el = el.parent
  }
  return false
}

const tap = hs.eventtap.addWatcher([hs.eventtap.eventTypes.scrollWheel], (event) => {
  const dy = event.scrollingDeltaY
  const dx = event.scrollingDeltaX
  // dx !== 0 also lets the sideways scroll posted below pass instead of looping
  if (dy === 0 || dx !== 0) return hs.eventtap.emit

  const pos = event.location
  if (!overSafariTabBar(pos)) return hs.eventtap.emit

  // Flip to -dy if it feels backwards
  hs.eventtap.makeScrollWheelEvent(dy, 0, pos.x, pos.y)?.post()
  return hs.eventtap.consume
})
tap?.start()

// Prints the accessibility roles under the cursor, plus how far it is from the
// top of the Safari window (to tune TOP_BAND)
function debug() {
  console.log("Hover over Safari's tab bar...")
  hs.timer.doAfter(3, () => {
    const pos = hs.mouse.absolutePosition()
    let el = elementAt(pos)
    for (let i = 1; i <= 8 && el; i++) {
      console.log(i, el.role)
      el = el.parent
    }
    const frame = hs.application.matchingBundleID(SAFARI)?.focusedWindow?.frame
    if (frame) console.log("px from top of Safari window:", Math.floor(pos.y - frame.y))
  })
}

module.exports = { tap, debug }

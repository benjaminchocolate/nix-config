// safari_tab_scroll.js
// Scroll Safari's tab bar sideways with a normal mouse wheel (no Shift needed).
//
// Console (init.js keeps this module as safariTabScroll):
//   safariTabScroll.debug()       // hover the tab bar within 3 s, prints what's under the cursor
//   safariTabScroll.tap?.stop()   // turn it off until the next reload

const SAFARI = "com.apple.Safari"
const TOP_BAND = 150 // px from the top of the Safari window that can hold the tab bar

// Precondition: eventtaps and accessibility queries both need this permission.
if (!hs.permissions.checkAccessibility()) {
  hs.ui.alert("Safari tab scroll: give Hammerspoon 2 Accessibility access").show()
}

/** @param {Record<string, number>} pos */
function elementAt(pos) {
  return hs.ax.elementAtPoint(new HSPoint(pos.x, pos.y))
}

// Is the cursor over Safari's tab bar?
/** @param {Record<string, number>} pos */
function overSafariTabBar(pos) {
  // 1. Cheap checks first: Safari in front, cursor near the top of its window.
  if (hs.application.frontmost()?.bundleID !== SAFARI) return false

  const f = hs.window.focusedWindow()?.frame
  if (!f) return false
  if (pos.x < f.x || pos.x > f.x + f.w || pos.y < f.y || pos.y > f.y + TOP_BAND) {
    return false
  }

  // 2. Precise check: walk up from the element under the cursor.
  //    Safari's tab bar (from debug): AXRadioButton -> AXOpaqueProviderGroup -> AXWindow.
  //    A radio button inside a web page has an AXWebArea in between, so reject that.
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
  // v1 skipped trackpad scrolls here; Hammerspoon 2 can't tell them apart from a wheel.
  const dy = event.scrollingDeltaY // vertical, in lines
  const dx = event.scrollingDeltaX // horizontal
  // nothing to convert (also prevents loops: the sideways event has dx set)
  if (dy === 0 || dx !== 0) return hs.eventtap.emit

  const pos = event.location
  if (!overSafariTabBar(pos)) return hs.eventtap.emit

  // Post a sideways scroll in place of the vertical one. Flip to -dy if it feels backwards.
  hs.eventtap.makeScrollWheelEvent(dy, 0, pos.x, pos.y)?.post()
  return hs.eventtap.consume
})
tap?.start()

// Prints the accessibility roles under the cursor, plus how far it is from the
// top of the Safari window (to tune TOP_BAND).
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
    if (frame) {
      console.log("px from top of Safari window:", Math.floor(pos.y - frame.y))
    }
  })
}

module.exports = { tap, debug }

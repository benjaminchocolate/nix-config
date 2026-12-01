// Mouse side buttons -> back / forward.
// v1 posted trackpad swipe gestures, which Hammerspoon 2 can't create,
// so each app has to be driven some other way.

const BACK = 3
const FORWARD = 4

/**
 * @param {"back" | "forward"} direction
 * @param {HSApplication | null} app  the frontmost app
 * @returns {boolean} true to swallow the click
 */
function navigate(direction, app) {
  // TODO(Ben): e.g. hs.eventtap.keyStroke(["cmd"], "["), but that means
  // something else in some apps (Ghostty splits, Emacs)
  return false
}

hs.eventtap.addWatcher([hs.eventtap.eventTypes.otherMouseDown], (event) => {
  const button = event.buttonNumber
  if (button !== BACK && button !== FORWARD) return hs.eventtap.emit

  const direction = button === BACK ? "back" : "forward"
  return navigate(direction, hs.application.frontmost()) ? hs.eventtap.consume : hs.eventtap.emit
})?.start()

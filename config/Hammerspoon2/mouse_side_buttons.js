// mouse_side_buttons.js
// Mouse side buttons -> back / forward.
// v1 posted trackpad swipe gestures (beginSwipeLeft/Right), which Hammerspoon 2
// can't create, so each app has to be driven some other way.

const BACK = 3
const FORWARD = 4

/**
 * Make the frontmost app go back or forward.
 * @param {"back" | "forward"} direction
 * @param {HSApplication | null} app  the frontmost app
 * @returns {boolean} true if handled (the click is swallowed), false to let the click through
 */
function navigate(direction, app) {
  // TODO(Ben): pick what back/forward means, e.g. hs.eventtap.keyStroke(["cmd"], "[").
  // Watch out for apps where that shortcut means something else (Ghostty, Emacs).
  return false
}

hs.eventtap.addWatcher([hs.eventtap.eventTypes.otherMouseDown], (event) => {
  const button = event.buttonNumber
  if (button !== BACK && button !== FORWARD) return hs.eventtap.emit

  const direction = button === BACK ? "back" : "forward"
  return navigate(direction, hs.application.frontmost()) ? hs.eventtap.consume : hs.eventtap.emit
})?.start()

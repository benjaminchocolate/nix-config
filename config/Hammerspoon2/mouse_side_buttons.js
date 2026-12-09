// Mouse side buttons -> back / forward, as ⌘[ / ⌘].
// v1 posted trackpad swipe gestures, which Hammerspoon 2 can't create.

const BACK = 3
const FORWARD = 4

// Only apps where ⌘[ / ⌘] mean back / forward. Not every com.apple.* app:
// in Mail, Notes, Pages and Xcode they change quote level or indentation.
const NAV_APPS = [
  "com.apple.AppStore",
  "com.apple.finder",
  "com.apple.Safari",
  "com.apple.systempreferences", // System Settings
]

hs.eventtap
  .addWatcher([hs.eventtap.eventTypes.otherMouseDown], (event) => {
    const button = event.buttonNumber
    if (button !== BACK && button !== FORWARD) return hs.eventtap.emit

    const app = hs.application.frontmost()
    if (!app?.bundleID || !NAV_APPS.includes(app.bundleID)) return hs.eventtap.emit

    hs.eventtap.keyStroke(["cmd"], button === BACK ? "[" : "]")
    return hs.eventtap.consume
  })
  ?.start()

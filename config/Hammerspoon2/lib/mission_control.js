// Mission Control's accessibility UI belongs to WindowManager on macOS 27+,
// and to the Dock before that.
const OWNERS = ["com.apple.WindowManager", "com.apple.dock"]

// While it's open, the owner has one "mc.display" group per display
// (inside a single "mc" group in the Dock before macOS 27).
function missionControlOpen() {
  for (const bundleID of OWNERS) {
    const app = hs.application.matchingBundleID(bundleID)?.axElement()
    if (!app) continue
    const open = app.children().some((child) => {
      const id = child.attributeValue("AXIdentifier")
      return id === "mc.display" || id === "mc"
    })
    if (open) return true
  }
  return false
}

module.exports = { missionControlOpen }

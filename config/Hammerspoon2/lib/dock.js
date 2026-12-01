// lib/dock.js
// Mission Control is drawn by the Dock process, so its state is read from
// the Dock's accessibility tree.

const DOCK = "com.apple.dock"

function dockApp() {
  return hs.application.matchingBundleID(DOCK)
}

// While Mission Control is open, the Dock exposes an accessibility group
// whose identifier is "mc".
function missionControlOpen() {
  const dock = dockApp()?.axElement()
  if (!dock) return false
  return dock.children().some((child) => child.attributeValue("AXIdentifier") === "mc")
}

module.exports = { DOCK, dockApp, missionControlOpen }

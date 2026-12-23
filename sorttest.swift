import Cocoa
class Item: NSObject { @objc dynamic var name: String; init(_ n: String){name=n} }
class C: NSObject, NSTableViewDelegate, NSTableViewDataSource {
  @objc dynamic var descs: [NSSortDescriptor] = []
  let tracksController = NSArrayController(); var tracksTableView: NSTableView!
    func tableView(_ tableView: NSTableView, sortDescriptorsDidChange oldDescriptors: [NSSortDescriptor]) {
        // Third click on the same column (ascending, descending, then none) goes back to the playlist's own order.
        guard tableView == tracksTableView,
              let old = oldDescriptors.first, let new = tableView.sortDescriptors.first,
              old.key == new.key, !old.ascending, new.ascending else {
            return
        }
        // Deferred, since AppKit is still applying the new descriptors at this point.
        DispatchQueue.main.async {
            tableView.sortDescriptors = []
            self.tracksController.sortDescriptors = []
            self.tracksController.rearrangeObjects()
        }
    }
    

}
let app = NSApplication.shared; app.setActivationPolicy(.regular)
let c = C(); let ac = c.tracksController
ac.bind(.sortDescriptors, to: c, withKeyPath: "descs", options: nil)
ac.content = ["b","c","a"].map(Item.init)
let t = NSTableView(frame: NSRect(x:0,y:0,width:300,height:200)); c.tracksTableView = t
let col = NSTableColumn(identifier: .init("name")); col.title="Name"; col.width=250; t.addTableColumn(col)
t.autosaveName = "T"; t.autosaveTableColumns = true
t.dataSource = c; t.delegate = c
col.bind(.value, to: ac, withKeyPath: "arrangedObjects.name", options: nil)
let sv = NSScrollView(frame: NSRect(x:0,y:0,width:300,height:200)); sv.documentView = t
let w = NSWindow(contentRect: sv.frame, styleMask: [.titled], backing: .buffered, defer: false)
w.contentView = sv; w.makeKeyAndOrderFront(nil)
func spin(){ RunLoop.main.run(until: Date().addingTimeInterval(0.6)) }
func order()->String { (ac.arrangedObjects as! [Item]).map(\.name).joined() }
func click(){
  let h = t.headerView!, p = h.convert(NSPoint(x: 60, y: h.bounds.midY), to: nil)
  func e(_ ty: NSEvent.EventType)->NSEvent { NSEvent.mouseEvent(with: ty, location: p, modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: w.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1)! }
  app.postEvent(e(.leftMouseUp), atStart: false); h.mouseDown(with: e(.leftMouseDown)); spin()
}
spin(); var got=[order()]
for _ in 0..<6 { click(); got.append(order()) }
print(got, "table:", t.sortDescriptors.count, "saved:", UserDefaults.standard.dictionaryRepresentation().filter{$0.key.contains("Sort Ordering")})
let want = ["bca","abc","cba","bca","abc","cba","bca"]
print(got == want ? "PASS" : "FAIL"); exit(got == want ? 0 : 1)

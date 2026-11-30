// shift-select: in Terminal.app, Shift+left-mouse acts like fn+left-mouse,
// which bypasses mouse reporting so you get a native text selection.
// If this process isn't running, events pass through untouched.
import Cocoa

let mask = [CGEventType.leftMouseDown, .leftMouseDragged, .leftMouseUp]
    .reduce(CGEventMask(0)) { $0 | (1 << $1.rawValue) }

func callback(_: CGEventTapProxy, type: CGEventType, event: CGEvent, _: UnsafeMutableRawPointer?) -> Unmanaged<CGEvent>? {
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        CGEvent.tapEnable(tap: tap, enable: true)  // macOS disables taps on timeout / secure input
    } else if event.flags.contains(.maskShift),
              NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.Terminal" {
        event.flags.remove(.maskShift)
        event.flags.insert(.maskSecondaryFn)
    }
    return Unmanaged.passUnretained(event)
}

let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .defaultTap,
                            eventsOfInterest: mask, callback: callback, userInfo: nil)
    ?? { fputs("shift-select: no event tap; grant Accessibility to this binary\n", stderr); exit(1) }()
CFRunLoopAddSource(CFRunLoopGetMain(), CFMachPortCreateRunLoopSource(nil, tap, 0), .commonModes)
NSApplication.shared.run()  // AppKit run loop keeps frontmostApplication current

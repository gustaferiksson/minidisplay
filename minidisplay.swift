import CoreGraphics
import Foundation

func fail(_ message: String) -> Never {
  FileHandle.standardError.write(Data("minidisplay: \(message)\n".utf8))
  exit(1)
}

let resolution = UserDefaults.standard.string(forKey: "resolution") ?? "2560x1440"

guard let match = resolution.wholeMatch(of: #/([1-9]\d{2,3})x([1-9]\d{2,3})(@2x)?/#),
  let width = UInt32(match.1), let height = UInt32(match.2)
else { fail("invalid resolution \(resolution), expected for example 2560x1440 or 2560x1440@2x") }

let isRetina = match.3 != nil
let scale: UInt32 = isRetina ? 2 : 1
let millimetersPerPoint = 25.4 / 110

let descriptor = CGVirtualDisplayDescriptor()
descriptor.queue = .main
descriptor.name = "MiniDisplay"
descriptor.vendorID = 0x4D44
descriptor.productID = 1
descriptor.serialNumber = 1
descriptor.maxPixelsWide = width * scale
descriptor.maxPixelsHigh = height * scale
descriptor.sizeInMillimeters = CGSize(
  width: Double(width) * millimetersPerPoint, height: Double(height) * millimetersPerPoint)

let settings = CGVirtualDisplaySettings()
settings.hiDPI = isRetina ? 1 : 0
settings.modes = [CGVirtualDisplayMode(width: width, height: height, refreshRate: 60)]

guard let display = CGVirtualDisplay(descriptor: descriptor), display.apply(settings)
else { fail("macOS refused a \(resolution) display") }

// macOS can start a new Retina display in its 1x mode.
if isRetina {
  let options = [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary
  let modes = CGDisplayCopyAllDisplayModes(display.displayID, options) as? [CGDisplayMode] ?? []

  guard let mode = modes.first(where: { $0.width == Int(width) && $0.pixelWidth == Int(width * scale) }),
    CGDisplaySetDisplayMode(display.displayID, mode, nil) == .success
  else { fail("macOS has no Retina mode for \(resolution)") }
}

print("MiniDisplay is on at \(resolution)")
fflush(stdout)
dispatchMain()

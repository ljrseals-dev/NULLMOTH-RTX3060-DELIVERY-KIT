import Foundation
public struct BootArguments {
 public let raw: String
 public init(raw: String) { self.raw = raw }
 public func value(for key: String) -> String? {
  for token in raw.split(whereSeparator: \.isWhitespace).map(String.init) {
   if token == key { return "1" }; if token.hasPrefix(key + "=") { return String(token.dropFirst(key.count+1)) }
  }; return nil
 }
 public static func read() -> BootArguments {
  let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/sbin/nvram"); p.arguments = ["boot-args"]
  let out = Pipe(); p.standardOutput = out; p.standardError = Pipe()
  do { try p.run(); let d = out.fileHandleForReading.readDataToEndOfFile(); p.waitUntilExit(); guard p.terminationStatus == 0, let s = String(data:d,encoding:.utf8) else { return BootArguments(raw:"") }; let fields=s.split(maxSplits:1,whereSeparator: \.isWhitespace); return BootArguments(raw: fields.count > 1 ? String(fields[1]).trimmingCharacters(in:.whitespacesAndNewlines) : "") } catch { return BootArguments(raw:"") }
 }
 public var inspectedKeys: [String:String?] { let keys = ["nvfb10bit","nvfbbpc","nvfbformat","nvfbrange","nvfbvib","nvfbhdr"]; return Dictionary(uniqueKeysWithValues:keys.map{($0,value(for:$0))}) }
}

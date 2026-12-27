import Foundation
import Darwin
public enum ColorControl: String, CaseIterable, Codable, Hashable {
 case bpc = "debug.nvrmfb_color_bpc", format = "debug.nvrmfb_color_format", range = "debug.nvrmfb_color_range", vibrance = "debug.nvrmfb_color_vibrance"
 public func validate(_ value: Int) throws {
  let ok: Bool
  switch self { case .bpc: ok = [0,6,8,10,12].contains(value); case .format: ok = (0...3).contains(value); case .range: ok = (0...2).contains(value); case .vibrance: ok = (-100...100).contains(value) }
  guard ok else { throw DriverError.invalidValue(rawValue, value) }
 }
 public func userValue(_ raw: Int) -> Int { self == .vibrance ? raw + 100 : raw }
 public func driverValue(_ user: Int) -> Int { self == .vibrance ? user - 100 : user }
}
public enum DriverError: Error, CustomStringConvertible {
 case unavailable(String), unreadable(String, Int32), permissionDenied(String), invalidValue(String, Int), writeFailed(String, Int32), verificationFailed(String, Int, Int?)
 public var description: String {
  switch self {
  case .unavailable(let n): return "Control unavailable: \(n)"
  case .unreadable(let n,let e): return "Control exists but cannot be read: \(n) (errno \(e))"
  case .permissionDenied(let n): return "Permission denied writing \(n); run the CLI with administrator privileges."
  case .invalidValue(let n,let v): return "Invalid value \(v) for \(n)."
  case .writeFailed(let n,let e): return "Write failed for \(n) (errno \(e))."
  case .verificationFailed(let n,let expected,let actual): return "Read-after-write mismatch for \(n): expected \(expected), got \(actual.map(String.init) ?? "unreadable")."
  }
 }
}
public enum ControlAvailability: Codable { case available(Int), unavailable, unreadable(Int32) }
public struct DriverControl {
 public init() {}
 public func read(_ control: ColorControl) -> ControlAvailability {
  var size = MemoryLayout<Int32>.size; var value: Int32 = 0
  let rc = control.rawValue.withCString { sysctlbyname($0, &value, &size, nil, 0) }
  if rc == 0 { return .available(control.userValue(Int(value))) }
  let e = errno
  if e == ENOENT || e == ENOTDIR { return .unavailable }
  return .unreadable(e)
 }
 public func write(_ control: ColorControl, userValue: Int) throws {
  try control.validate(control.driverValue(userValue))
  guard geteuid() == 0 else { throw DriverError.permissionDenied(control.rawValue) }
  switch read(control) { case .unavailable: throw DriverError.unavailable(control.rawValue); case .unreadable(let e): throw DriverError.unreadable(control.rawValue,e); case .available: break }
  var value = Int32(control.driverValue(userValue))
  let rc = control.rawValue.withCString { sysctlbyname($0, nil, nil, &value, MemoryLayout<Int32>.size) }
  guard rc == 0 else { let e = errno; if e == EPERM || e == EACCES { throw DriverError.permissionDenied(control.rawValue) }; throw DriverError.writeFailed(control.rawValue,e) }
  let actual: Int?; if case .available(let v) = read(control) { actual = v } else { actual = nil }
  guard actual == userValue else { throw DriverError.verificationFailed(control.rawValue,userValue,actual) }
 }
 public func apply(_ values: [ColorControl:Int]) throws {
  for c in ColorControl.allCases { if let v = values[c] { try write(c,userValue:v) } }
 }
 public func reset() throws { try apply([.bpc:0,.format:3,.range:0,.vibrance:100]) }
}

import Foundation
public struct DiagnosticReport:Codable {
 public let driver:[String:String]; public let bootArguments:String; public let checkedAt:String; public let notes:[String]
 public init() {
  let d=DriverControl(); var v:[String:String]=[:]
  for c in ColorControl.allCases { switch d.read(c) { case .available(let n):v[c.rawValue]="available:\(n)"; case .unavailable:v[c.rawValue]="unavailable"; case .unreadable(let e):v[c.rawValue]="unreadable:errno=\(e)" } }
  driver=v; bootArguments=BootArguments.read().raw; checkedAt=ISO8601DateFormatter().string(from:Date()); notes=["Boot arguments are read-only observations.","Hardware operation is not inferred from sysctl presence."]
 }
 public func json()throws->String { let e=JSONEncoder(); e.outputFormatting=[.prettyPrinted,.sortedKeys]; return String(data:try e.encode(self),encoding:.utf8) ?? "{}" }
}

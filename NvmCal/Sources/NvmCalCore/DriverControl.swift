import Foundation
import Darwin

public enum ColorControl: String, CaseIterable, Codable, Hashable {
 case bpc = "debug.nvrmfb_color_bpc", format = "debug.nvrmfb_color_format", range = "debug.nvrmfb_color_range", vibrance = "debug.nvrmfb_color_vibrance"
 public func validate(_ value:Int)throws {
  let ok:Bool
  switch self { case .bpc:ok=[0,6,8,10,12].contains(value);case .format:ok=(0...3).contains(value);case .range:ok=(0...2).contains(value);case .vibrance:ok=(-100...100).contains(value) }
  guard ok else{throw DriverError.invalidValue(rawValue,value)}
 }
 public func userValue(_ raw:Int)->Int{self == .vibrance ? raw+100:raw}
 public func driverValue(_ user:Int)->Int{self == .vibrance ? user-100:user}
}
public enum DriverError:Error,CustomStringConvertible {
 case unavailable(String),unreadable(String,Int32),permissionDenied(String),invalidValue(String,Int),writeFailed(String,Int32),verificationFailed(String,Int,Int?)
 public var description:String {
  switch self {
  case .unavailable(let n):return "Control unavailable: \(n)"
  case .unreadable(let n,let e):return "Control exists but cannot be read: \(n) (errno \(e))"
  case .permissionDenied(let n):return "Permission denied writing \(n); run the CLI with administrator privileges."
  case .invalidValue(let n,let v):return "Invalid value \(v) for \(n)."
  case .writeFailed(let n,let e):return "Write failed for \(n) (errno \(e))."
  case .verificationFailed(let n,let expected,let actual):return "Read-after-write mismatch for \(n): expected \(expected), got \(actual.map(String.init) ?? "unreadable")."
  }
 }
}
public enum ControlAvailability:Codable { case available(Int),unavailable,unreadable(Int32) }
public struct SysctlFailure:Error { public let code:Int32; public init(_ code:Int32){self.code=code} }
public protocol SysctlClient {
 func read(_ name:String)->Result<Int32,SysctlFailure>
 func write(_ name:String,value:Int32)->Result<Void,SysctlFailure>
}
public struct DarwinSysctlClient:SysctlClient {
 public init(){}
 public func read(_ name:String)->Result<Int32,SysctlFailure>{
  var size=MemoryLayout<Int32>.size;var value:Int32=0
  let rc=name.withCString{sysctlbyname($0,&value,&size,nil,0)}
  return rc==0 ? .success(value):.failure(SysctlFailure(errno))
 }
 public func write(_ name:String,value:Int32)->Result<Void,SysctlFailure>{
  var v=value;let rc=name.withCString{sysctlbyname($0,nil,nil,&v,MemoryLayout<Int32>.size)}
  return rc==0 ? .success(()):.failure(SysctlFailure(errno))
 }
}
public struct DriverControl {
 private let client:any SysctlClient
 private let isRoot:Bool
 public init(client:any SysctlClient=DarwinSysctlClient(),isRoot:Bool=(geteuid()==0)){self.client=client;self.isRoot=isRoot}
 public func read(_ c:ColorControl)->ControlAvailability{
  switch client.read(c.rawValue){case .success(let raw):return .available(c.userValue(Int(raw)));case .failure(let f):let e=f.code;return (e==ENOENT || e==ENOTDIR) ? .unavailable:.unreadable(e)}
 }
 public func write(_ c:ColorControl,userValue:Int)throws{
  let raw=c.driverValue(userValue);try c.validate(raw)
  guard isRoot else{throw DriverError.permissionDenied(c.rawValue)}
  switch client.read(c.rawValue){case .success:break;case .failure(let f):let e=f.code;if e==ENOENT || e==ENOTDIR{throw DriverError.unavailable(c.rawValue)};throw DriverError.unreadable(c.rawValue,e)}
  switch client.write(c.rawValue,value:Int32(raw)){case .success:break;case .failure(let f):let e=f.code;if e==EPERM || e==EACCES{throw DriverError.permissionDenied(c.rawValue)};throw DriverError.writeFailed(c.rawValue,e)}
  let actual:Int?;if case .available(let v)=read(c){actual=v}else{actual=nil}
  guard actual==userValue else{throw DriverError.verificationFailed(c.rawValue,userValue,actual)}
 }
 public func apply(_ values:[ColorControl:Int])throws{for c in ColorControl.allCases{if let v=values[c]{try write(c,userValue:v)}}}
 public func reset()throws{try apply([.bpc:0,.format:3,.range:0,.vibrance:100])}
}

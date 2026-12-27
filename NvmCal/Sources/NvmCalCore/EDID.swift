import Foundation
import Darwin
public enum EDIDError:Error,CustomStringConvertible {
 case tooShort,badHeader,badLength(Int,Int),badChecksum(Int),invalidManufacturer,unsafeInstall,installFailed(String)
 public var description:String { switch self { case .tooShort:return "EDID must contain at least 128 bytes."; case .badHeader:return "Invalid EDID header."; case .badLength(let e,let a):return "EDID length mismatch: expected \(e), got \(a)."; case .badChecksum(let b):return "EDID block \(b) checksum invalid."; case .invalidManufacturer:return "Invalid PNP manufacturer identifier."; case .unsafeInstall:return "EDID installation requires root privileges."; case .installFailed(let s):return "EDID install failed: \(s)." } }
}
public struct EDID {
 public let data:Data; public let manufacturer:String; public let productID:UInt16
 public init(data:Data)throws {
  guard data.count >= 128 else { throw EDIDError.tooShort }; let h:[UInt8]=[0,255,255,255,255,255,255,0]; guard Array(data.prefix(8)) == h else { throw EDIDError.badHeader }
  let expected=(Int(data[126])+1)*128; guard data.count == expected else { throw EDIDError.badLength(expected,data.count) }
  for b in 0..<(expected/128) { let sum=data[(b*128)..<(b*128+128)].reduce(UInt8(0),&+); guard sum == 0 else { throw EDIDError.badChecksum(b) } }
  let w=(UInt16(data[8]) << 8) | UInt16(data[9]), codes=[(w >> 10)&31,(w >> 5)&31,w&31]
  guard codes.allSatisfy({(1...26).contains($0)}) else { throw EDIDError.invalidManufacturer }
  self.manufacturer=codes.map{String(UnicodeScalar(64+Int($0))!)}.joined(); self.productID=UInt16(data[10]) | (UInt16(data[11]) << 8); self.data=data
 }
 // Matches nvrmEdidOverrideName: raw bytes 8,9,11,10 in uppercase hex.
 public var filename:String { String(format:"%02X%02X-%02X%02X.bin",data[8],data[9],data[11],data[10]) }
 public func install(directory:URL=URL(fileURLWithPath:"/Library/NullMoth/edid-override",isDirectory:true))throws->URL {
  guard geteuid() == 0 else { throw EDIDError.unsafeInstall }; let fm=FileManager.default
  do {
   try fm.createDirectory(at:directory,withIntermediateDirectories:true,attributes:[.posixPermissions:0o755])
   let dst=directory.appendingPathComponent(filename), tmp=directory.appendingPathComponent(".\(filename).\(UUID().uuidString).tmp"), backup=directory.appendingPathComponent("\(filename).backup.\(Int(Date().timeIntervalSince1970))")
   if fm.fileExists(atPath:dst.path) { try fm.copyItem(at:dst,to:backup) }
   try data.write(to:tmp,options:.atomic)
   guard chown(tmp.path,0,0) == 0, chmod(tmp.path,0o644) == 0 else { try? fm.removeItem(at:tmp); throw EDIDError.installFailed("could not set root ownership and 0644 permissions") }
   if rename(tmp.path,dst.path) != 0 { try? fm.removeItem(at:tmp); if fm.fileExists(atPath:backup.path) { _ = rename(backup.path,dst.path) }; throw EDIDError.installFailed("atomic rename errno \(errno)") }
   return dst
  } catch let e as EDIDError { throw e } catch { throw EDIDError.installFailed(error.localizedDescription) }
 }
}

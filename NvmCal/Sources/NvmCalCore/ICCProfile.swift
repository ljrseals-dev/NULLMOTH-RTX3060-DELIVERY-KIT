import Foundation
import ColorSync
import CoreGraphics
public enum ICCError: Error, CustomStringConvertible {
 case tooShort, declaredLength, invalidMagic, invalidTagTable, invalidTag(String), overlappingTags, incompatibleProfile, lutRejected
 public var description: String {
  switch self { case .tooShort:return "ICC file is shorter than 132 bytes."; case .declaredLength:return "ICC declared length does not match file length."; case .invalidMagic:return "ICC acsp signature is missing."; case .invalidTagTable:return "ICC tag table is out of bounds."; case .invalidTag(let s):return "Invalid ICC tag: \(s)."; case .overlappingTags:return "ICC tag payloads overlap."; case .incompatibleProfile:return "Only RGB display-class matrix/shaper profiles with XYZ or Lab PCS are accepted."; case .lutRejected:return "LUT ICC refused by default; pass --allow-lut to override." }
 }
}
public struct ICCProfile {
 public let url: URL; public let name: String; public let isMatrixShaper: Bool; public let hasLUT: Bool; public let profileClass: String; public let colorSpace: String
 public init(url: URL) throws {
  let d = try Data(contentsOf:url,options:[.mappedIfSafe]); guard d.count >= 132 else { throw ICCError.tooShort }
  func u32(_ o:Int)->UInt32 { d[o..<(o+4)].reduce(UInt32(0)){($0 << 8) | UInt32($1)} }
  func sig(_ o:Int)->String { String(data:d[o..<(o+4)],encoding:.ascii) ?? "" }
  let length=Int(u32(0)); guard length == d.count else { throw ICCError.declaredLength }; guard sig(36) == "acsp" else { throw ICCError.invalidMagic }
  let klass=sig(12), space=sig(16), pcs=sig(20), count=Int(u32(128))
  guard count <= 4096, 132 + count*12 <= length else { throw ICCError.invalidTagTable }
  var tags=Set<String>(), ranges:[(Int,Int,String)]=[], tagTypes:[String:String]=[:], lut=false
  let lutTags:Set<String>=["A2B0","A2B1","A2B2","B2A0","B2A1","B2A2","gamt","pre0","pre1","pre2"]
  for i in 0..<count {
   let b=132+i*12, tag=sig(b), off=Int(u32(b+4)), size=Int(u32(b+8))
   guard tags.insert(tag).inserted, size >= 8, off % 4 == 0, off >= 132+count*12, off <= length, size <= length-off else { throw ICCError.invalidTag(tag) }
   ranges.append((off,off+size,tag)); tagTypes[tag]=sig(off); if lutTags.contains(tag) || ["mft1","mft2","mAB ","mBA "].contains(sig(off)) { lut=true }
  }
  let sorted=ranges.sorted{$0.0 < $1.0}
  if sorted.count > 1 { for i in 1..<sorted.count where sorted[i].0 < sorted[i-1].1 { let a=sorted[i-1],b=sorted[i]; if a.0 != b.0 || a.1 != b.1 { throw ICCError.overlappingTags } } }
  let matrix=["rXYZ","gXYZ","bXYZ"].allSatisfy{tagTypes[$0] == "XYZ "}, curves=["rTRC","gTRC","bTRC"].allSatisfy{["curv","para"].contains(tagTypes[$0] ?? "")}
  guard klass == "mntr", space == "RGB ", ["XYZ ","Lab "].contains(pcs) else { throw ICCError.incompatibleProfile }
  self.url=url; self.name=url.deletingPathExtension().lastPathComponent; self.hasLUT=lut; self.isMatrixShaper=matrix && curves && !lut; self.profileClass=klass; self.colorSpace=space
 }
 public func install(allowLUT:Bool=false) throws {
  if hasLUT && !allowLUT { throw ICCError.lutRejected }
  if !hasLUT && !isMatrixShaper { throw ICCError.incompatibleProfile }
  var error:Unmanaged<CFError>?
  guard let profile = ColorSyncProfileCreateWithURL(url as CFURL, &error) else {
   if let error { throw error.takeRetainedValue() }
   throw NSError(domain:"NvmCal.ColorSync",code:1,userInfo:[NSLocalizedDescriptionKey:"ColorSync could not load this profile."])
  }
  _ = profile.takeRetainedValue()
  let destination = URL(fileURLWithPath:NSHomeDirectory()).appendingPathComponent("Library/ColorSync/Profiles",isDirectory:true)
  let fm = FileManager.default
  try fm.createDirectory(at:destination,withIntermediateDirectories:true)
  let installed = destination.appendingPathComponent(url.lastPathComponent)
  guard !fm.fileExists(atPath:installed.path) else {
   throw NSError(domain:"NvmCal.ColorSync",code:2,userInfo:[NSLocalizedDescriptionKey:"A profile with this filename already exists at \(installed.path); back it up or rename it first."])
  }
  try fm.copyItem(at:url,to:installed)
 }
 public var activationInstruction:String { "Profile installed, not activated. Open System Settings → Displays → Color profile and select \(name)." }
}

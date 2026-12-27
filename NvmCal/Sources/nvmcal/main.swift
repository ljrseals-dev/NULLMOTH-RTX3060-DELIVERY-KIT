import Foundation
import NvmCalCore
func usage()->Never { print("""
nvmcal status [--json]
nvmcal set [--bpc 0|6|8|10|12] [--format rgb|yuv422|yuv444|auto] [--range auto|full|limited] [--vibrance 0...200]
nvmcal reset
nvmcal icc list
nvmcal icc install <profile.icc> [--allow-lut]
nvmcal icc activate <profile-name>
nvmcal edid check <file.bin>
nvmcal edid install <file.bin>
nvmcal verify [--json]
"""); exit(2) }
enum CLIError:Error { case invalid(String) }
let args=Array(CommandLine.arguments.dropFirst()); guard let cmd=args.first else { usage() }; let driver=DriverControl()
@MainActor func status(_ json:Bool) { if json,let s=try? DiagnosticReport().json(){print(s);return}; print("NullMoth runtime controls"); for c in ColorControl.allCases { switch driver.read(c) { case .available(let v):print("  \(c.rawValue)=\(v)"); case .unavailable:print("  \(c.rawValue)=UNAVAILABLE"); case .unreadable(let e):print("  \(c.rawValue)=UNREADABLE errno=\(e)") } }; print("Boot arguments (read-only): \(BootArguments.read().raw)") }
do {
 switch cmd {
 case "status":status(args.contains("--json"))
 case "verify":if args.contains("--json"){print(try DiagnosticReport().json())}else{status(false);print("Non-destructive checks only; hardware state is not established.")}
 case "set":
  var changes:[ColorControl:Int]=[:],i=1
  while i<args.count { guard i+1<args.count else{usage()};let k=args[i],v=args[i+1]
   switch k { case "--bpc":guard let n=Int(v)else{throw CLIError.invalid(v)};changes[.bpc]=n
   case "--format":guard let n=["rgb":0,"yuv422":1,"yuv444":2,"auto":3][v]else{throw CLIError.invalid("format \(v)")};changes[.format]=n
   case "--range":guard let n=["auto":0,"full":1,"limited":2][v]else{throw CLIError.invalid("range \(v)")};changes[.range]=n
   case "--vibrance":guard let n=Int(v)else{throw CLIError.invalid(v)};changes[.vibrance]=n
   default:usage() };i+=2
  }
  guard !changes.isEmpty else{usage()};try driver.apply(changes);status(false)
 case "reset":try driver.reset();status(false)
 case "icc":
  guard args.count>=2 else{usage()}
  switch args[1] {
  case "list":
   for dir in ["/Library/ColorSync/Profiles",NSHomeDirectory()+"/Library/ColorSync/Profiles"] { for u in (try? FileManager.default.contentsOfDirectory(at:URL(fileURLWithPath:dir),includingPropertiesForKeys:nil)) ?? [] where ["icc","icm"].contains(u.pathExtension.lowercased()) { if let p=try? ICCProfile(url:u){print("\(p.name) matrixShaper=\(p.isMatrixShaper) LUT=\(p.hasLUT) \(p.url.path)")} } }
  case "install":guard args.count>=3 else{usage()};let p=try ICCProfile(url:URL(fileURLWithPath:args[2]));try p.install(allowLUT:args.contains("--allow-lut"));print(p.activationInstruction);if p.hasLUT{print("WARNING: LUT install explicitly allowed; effective calibration is not established.")}
  case "activate":guard args.count==3 else{usage()};print("Manual activation required for \(args[2]): System Settings → Displays → Color profile. Display association is not claimed.")
  default:usage()
  }
 case "edid":
  guard args.count==3 else{usage()};let e=try EDID(data:Data(contentsOf:URL(fileURLWithPath:args[2])))
  switch args[1] { case "check":print("Valid EDID manufacturer=\(e.manufacturer) product=0x\(String(e.productID,radix:16)) target=\(e.filename)");case "install":print("Installed \(try e.install().path); active state requires re-probe and independent verification.");default:usage() }
 default:usage()
 }
} catch { fputs("nvmcal: \(error)\n",stderr);exit(1) }

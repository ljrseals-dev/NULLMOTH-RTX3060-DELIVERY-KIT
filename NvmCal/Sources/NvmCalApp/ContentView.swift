import SwiftUI
import UniformTypeIdentifiers
import NvmCalCore
struct ContentView:View {
 @State private var readings:[ColorControl:ControlAvailability]=[:]
 @State private var bpc:Int?;@State private var format:Int?;@State private var range:Int?;@State private var vibrance:Double=100
 @State private var dirty:Set<ColorControl>=[]
 @State private var output="Read-only status loaded. No settings applied."
 @State private var warn=false;@State private var pending=8;@State private var pickICC=false;@State private var pickEDID=false
 private let driver=DriverControl()
 var body:some View {
  Form {
   Section("Driver status"){ForEach(ColorControl.allCases,id:\.self){c in HStack{Text(c.rawValue);Spacer();Text(display(readings[c] ?? .unavailable)).font(.caption.monospaced())}};Button("Refresh"){refresh()}}
   Section("Output controls"){
    Picker("Bits per channel",selection:Binding(get:{bpc ?? -1},set:{v in if v==10 || v==12{pending=v;warn=true}else{bpc=v<0 ? nil:v;dirty.insert(.bpc)}})){Text("Unavailable").tag(-1);ForEach([0,6,8,10,12],id:\.self){Text($0==0 ? "Automatic":"\($0)-bit").tag($0)}}
    Picker("Format",selection:Binding(get:{format ?? -1},set:{format=$0<0 ? nil:$0;dirty.insert(.format)})){Text("Unavailable").tag(-1);Text("RGB").tag(0);Text("YCbCr 4:2:2").tag(1);Text("YCbCr 4:4:4").tag(2);Text("Automatic").tag(3)}
    Picker("Range",selection:Binding(get:{range ?? -1},set:{range=$0<0 ? nil:$0;dirty.insert(.range)})){Text("Unavailable").tag(-1);Text("Automatic").tag(0);Text("Full").tag(1);Text("Limited").tag(2)}
    Slider(value:$vibrance,in:0...200,step:1){Text("Vibrance \(Int(vibrance))")}.onChange(of:vibrance){dirty.insert(.vibrance)}
    HStack{Button("Apply changed settings"){apply()}.disabled(dirty.isEmpty);Button("Reset to automatic"){reset()}}
    Text("Only changed controls are written. No HDR or high bit depth is enabled automatically.").font(.caption).foregroundStyle(.secondary)
   }
   Section("ICC / EDID"){Button("Install ICC…"){pickICC=true};Button("Validate EDID…"){pickEDID=true}}
   Section("Recovery / diagnostics"){Button("Recovery instructions"){output=Recovery.instructions()};TextEditor(text:$output).font(.caption.monospaced()).frame(minHeight:120)}
  }.padding().onAppear{refresh()}
   .alert("Confirm high bit depth",isPresented:$warn){Button("Cancel",role:.cancel){};Button("Confirm"){bpc=pending;dirty.insert(.bpc)}}message:{Text("Changing to \(pending)-bit may blank the display. Ensure recovery access first.")}
   .fileImporter(isPresented:$pickICC,allowedContentTypes:[.init(filenameExtension:"icc")!,.init(filenameExtension:"icm")!]){r in do{let p=try ICCProfile(url:r.get());guard !p.hasLUT else{throw ICCError.lutRejected};try p.install();output=p.activationInstruction}catch{output="ICC error: \(error)"}}
   .fileImporter(isPresented:$pickEDID,allowedContentTypes:[.data]){r in do{let u=try r.get(),e=try EDID(data:Data(contentsOf:u));output="EDID valid: \(e.filename). For installation, run sudo nvmcal edid install \(u.path)."}catch{output="EDID error: \(error)"}}
 }
 private func display(_ s:ControlAvailability)->String{switch s{case .available(let n):return "Available: \(n)";case .unavailable:return "Unavailable";case .unreadable(let e):return "Present, unreadable errno=\(e)"}}
 private func refresh(){for c in ColorControl.allCases{readings[c]=driver.read(c)};if case .available(let v)=readings[.bpc]{bpc=v};if case .available(let v)=readings[.format]{format=v};if case .available(let v)=readings[.range]{range=v};if case .available(let v)=readings[.vibrance]{vibrance=Double(v)};dirty=[];output="Status refreshed; no settings applied."}
 private func apply(){var v:[ColorControl:Int]=[:];if dirty.contains(.bpc),let bpc{v[.bpc]=bpc};if dirty.contains(.format),let format{v[.format]=format};if dirty.contains(.range),let range{v[.range]=range};if dirty.contains(.vibrance){v[.vibrance]=Int(vibrance)};do{try driver.apply(v);refresh();output="Changed settings applied and read-after-write verified."}catch{output="Apply failed: \(error)"}}
 private func reset(){do{try driver.reset();refresh();output="Runtime controls reset to automatic. Boot arguments unchanged."}catch{output="Reset failed: \(error)"}}
}

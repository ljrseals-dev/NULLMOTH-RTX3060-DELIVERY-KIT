import XCTest
import Darwin
@testable import NvmCalCore

final class MockSysctl:SysctlClient {
 var values:[String:Int32]=[:]
 var missing:Set<String>=[]
 var readErrors:[String:Int32]=[:]
 var writeErrors:[String:Int32]=[:]
 func read(_ name:String)->Result<Int32,SysctlFailure>{
  if let e=readErrors[name]{return .failure(SysctlFailure(e))}
  if missing.contains(name){return .failure(SysctlFailure(ENOENT))}
  guard let v=values[name]else{return .failure(SysctlFailure(ENOENT))}
  return .success(v)
 }
 func write(_ name:String,value:Int32)->Result<Void,SysctlFailure>{
  if let e=writeErrors[name]{return .failure(SysctlFailure(e))}
  if missing.contains(name){return .failure(SysctlFailure(ENOENT))}
  values[name]=value;return .success(())
 }
}
final class DriverMockTests:XCTestCase {
 func testMissingControl(){let m=MockSysctl();m.missing.insert(ColorControl.bpc.rawValue);let d=DriverControl(client:m,isRoot:true);if case .unavailable=d.read(.bpc){}else{XCTFail("Expected unavailable")}}
 func testPermissionDenied(){let m=MockSysctl();m.values[ColorControl.bpc.rawValue]=8;let d=DriverControl(client:m,isRoot:false);XCTAssertThrowsError(try d.write(.bpc,userValue:10))}
 func testWriteAndReadback(){let m=MockSysctl();m.values[ColorControl.vibrance.rawValue]=0;let d=DriverControl(client:m,isRoot:true);XCTAssertNoThrow(try d.write(.vibrance,userValue:125));XCTAssertEqual(m.values[ColorControl.vibrance.rawValue],25)}
 func testPartialUpdate(){let m=MockSysctl();m.values[ColorControl.bpc.rawValue]=8;m.values[ColorControl.format.rawValue]=3;let d=DriverControl(client:m,isRoot:true);XCTAssertNoThrow(try d.apply([.bpc:10]));XCTAssertEqual(m.values[ColorControl.bpc.rawValue],10);XCTAssertEqual(m.values[ColorControl.format.rawValue],3)}
 func testInvalidValue(){let m=MockSysctl();m.values[ColorControl.bpc.rawValue]=8;let d=DriverControl(client:m,isRoot:true);XCTAssertThrowsError(try d.write(.bpc,userValue:9))}
 func testReadAfterWriteMismatch(){final class Broken:SysctlClient{func read(_ n:String)->Result<Int32,SysctlFailure>{.success(8)};func write(_ n:String,value:Int32)->Result<Void,SysctlFailure>{.success(())}};let d=DriverControl(client:Broken(),isRoot:true);XCTAssertThrowsError(try d.write(.bpc,userValue:10))}
}

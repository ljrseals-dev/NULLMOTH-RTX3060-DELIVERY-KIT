import XCTest
@testable import NvmCalCore
final class EDIDTests:XCTestCase {
 func fixture()->Data{var b=[UInt8](repeating:0,count:128);b[0...7]=[0,255,255,255,255,255,255,0];b[8]=0x4c;b[9]=0x2d;b[10]=0x34;b[11]=0x12;b[126]=0;b[127]=UInt8(truncatingIfNeeded: -b[0..<127].reduce(0,+));return Data(b)}
 func testValid()throws{let e=try EDID(data:fixture());XCTAssertEqual(e.filename,"4C2D-1234.bin")}
 func testHeader() {var d=fixture();d[0]=1;XCTAssertThrowsError(try EDID(data:d))}
 func testChecksum(){var d=fixture();d[20]^=1;XCTAssertThrowsError(try EDID(data:d))}
 func testLength(){XCTAssertThrowsError(try EDID(data:fixture()+Data([0])))}
}

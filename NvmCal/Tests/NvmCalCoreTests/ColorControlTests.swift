import XCTest
@testable import NvmCalCore
final class ColorControlTests:XCTestCase {
 func testVibrance(){XCTAssertEqual(ColorControl.vibrance.driverValue(100),0);XCTAssertEqual(ColorControl.vibrance.userValue(-100),0);XCTAssertEqual(ColorControl.vibrance.driverValue(200),100)}
 func testBPC(){XCTAssertNoThrow(try ColorControl.bpc.validate(0));XCTAssertNoThrow(try ColorControl.bpc.validate(12));XCTAssertThrowsError(try ColorControl.bpc.validate(9))}
 func testBootArgs(){let a=BootArguments(raw:"nvfb10bit=1 nvfbbpc=10 nvfbvib=100");XCTAssertEqual(a.value(for:"nvfb10bit"),"1");XCTAssertEqual(a.value(for:"nvfbbpc"),"10")}
}

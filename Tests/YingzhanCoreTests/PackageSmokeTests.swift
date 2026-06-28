import XCTest
@testable import YingzhanCore

final class PackageSmokeTests: XCTestCase {
    func testMediaCategoryHasChineseHomeLabel() {
        XCTAssertEqual(MediaCategory.home.displayName, "首页")
    }
}

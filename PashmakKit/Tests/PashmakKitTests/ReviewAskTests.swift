import XCTest
@testable import PashmakKit

final class ReviewAskTests: XCTestCase {
    func testAsksOnlyAtTheEndOfAUnitAndOncePerVersion() {
        XCTAssertTrue(ReviewAsk.shouldAsk(unitDone: true, askedVersion: nil, version: "1.2.1"))
        XCTAssertTrue(ReviewAsk.shouldAsk(unitDone: true, askedVersion: "1.2.0", version: "1.2.1"))
        XCTAssertFalse(ReviewAsk.shouldAsk(unitDone: true, askedVersion: "1.2.1", version: "1.2.1"))
        XCTAssertFalse(ReviewAsk.shouldAsk(unitDone: false, askedVersion: nil, version: "1.2.1"))
        XCTAssertFalse(ReviewAsk.shouldAsk(unitDone: true, askedVersion: nil, version: ""))
    }
}

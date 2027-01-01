import XCTest
@testable import DSHPet

final class SpriteRenderCadenceTests: XCTestCase {
    func testOnlyAChangeOfSpriteActionRestartsPlayback() {
        for skin in FloatingPetSkin.allCases.filter(\.isSprite) + [.custom("sample")] {
            XCTAssertEqual(
                XiaoyuAnimation.animation(for: "waiting", skin: skin),
                XiaoyuAnimation.animation(for: "jumping", skin: skin)
            )
            let authorization = XiaoyuAnimation.animation(for: "authorizing", skin: skin)
            let question = XiaoyuAnimation.animation(for: "questioning", skin: skin)
            XCTAssertEqual(authorization == question, skin != .xiaoyu)
            XCTAssertNotEqual(authorization, XiaoyuAnimation.animation(for: "waiting", skin: skin))
            XCTAssertNotEqual(
                XiaoyuAnimation.animation(for: "disconnected", skin: skin),
                XiaoyuAnimation.animation(for: "idle", skin: skin)
            )
        }
    }

    func testCelebrationPlaysTwoFullCyclesThenHoldsForAnyAtlasLength() {
        for count in 1...8 {
            let frameDuration = 0.12
            for step in 0..<(count * 2) {
                let elapsed = (Double(step) + 0.5) * frameDuration
                XCTAssertEqual(XiaoyuAnimation.done.frameIndex(elapsed: elapsed, frameCount: count), step % count)
            }
            for elapsed in [Double(count * 2) * frameDuration + 0.001, 2.49, 20] {
                XCTAssertEqual(XiaoyuAnimation.done.frameIndex(elapsed: elapsed, frameCount: count), count - 1)
            }
            XCTAssertEqual(
                XiaoyuAnimation.done.frameIndex(elapsed: 0, frameCount: count, reduceMotion: true), count - 1
            )
        }
        XCTAssertEqual(XiaoyuAnimation.waiting.frameIndex(elapsed: 0.5, reduceMotion: true), 0)
    }

    func testSpriteAnimationsRedrawAtTheirShortestFrame() {
        XCTAssertEqual(XiaoyuAnimation.renderInterval, 1.0 / 30.0, accuracy: 0.0001)
        XCTAssertEqual(XiaoyuAnimation.idle.minimumFrameInterval, 0.12, accuracy: 0.0001)
        XCTAssertEqual(XiaoyuAnimation.waiting.minimumFrameInterval, 0.20, accuracy: 0.0001)
        XCTAssertEqual(XiaoyuAnimation.done.minimumFrameInterval, 0.12, accuracy: 0.0001)
        XCTAssertEqual(XiaoyuAnimation.wave.minimumFrameInterval, 0.14, accuracy: 0.0001)
        XCTAssertEqual(XiaoyuAnimation.disconnected.minimumFrameInterval, 1.0, accuracy: 0.0001)
        XCTAssertEqual(XiaoyuDragDirection.frameDuration, 0.08, accuracy: 0.0001)
        XCTAssertEqual(CodexSpriteAtlas.jingyuniangQIdleFrameDurations.min(), 0.08)
    }
}

import AppKit
import XCTest
@testable import DSHPet

@MainActor
final class ComposerPanelSizeTests: XCTestCase {
    func testExpandedComposerReservesRoomForAStatusRow() {
        let withoutStatus = DSHPetComposerView.expandedComposerHeight(
            inputHeight: DSHPetComposerView.composerInputMinimumHeight,
            showsStatusLine: false
        )
        let withStatus = DSHPetComposerView.expandedComposerHeight(
            inputHeight: DSHPetComposerView.composerInputMinimumHeight,
            showsStatusLine: true
        )
        XCTAssertGreaterThanOrEqual(withStatus - withoutStatus, 24)
    }

    func testComposerPanelSizesFollowBarPhase() {
        let composerSize = NSSize(width: 340, height: 106)
        let resting = AppDelegate.composerPanelSize(
            for: .resting, expandedComposerSize: composerSize
        )
        let hovering = AppDelegate.composerPanelSize(
            for: .hovering, expandedComposerSize: composerSize
        )

        XCTAssertEqual(resting.width, DSHPetComposerView.restingPanelWidth)
        XCTAssertEqual(resting.height, DSHPetComposerView.restingPanelHeight)
        XCTAssertEqual(hovering.width, DSHPetComposerView.expandedBarPanelWidth)
        XCTAssertEqual(hovering.height, DSHPetComposerView.expandedBarPanelHeight)
        XCTAssertEqual(
            AppDelegate.composerPanelSize(
                for: .composer, expandedComposerSize: composerSize
            ),
            composerSize
        )
    }

    func testRestingAndHoveringStayTogetherAndClearOfPetAtScreenEdges() {
        let visible = NSRect(x: -1440, y: 24, width: 1440, height: 850)
        let input = NSSize(width: 340, height: 138)
        for size in [CGFloat(60), 120, 200] {
            let canvas = NSSize(width: max(240, 2 * size), height: size + 59)
            let origin = AppDelegate.defaultPetOrigin(size: canvas, visible: visible, idleWidth: size * 0.95)
            for y in [origin.y, visible.minY, visible.maxY - canvas.height] {
                let pet = NSRect(x: origin.x, y: y, width: canvas.width, height: canvas.height)
                let frames = [DSHPetBarPhase.resting, .hovering, .composer].map { phase in
                    AppDelegate.controlFrame(
                        size: AppDelegate.composerPanelSize(for: phase, expandedComposerSize: input),
                        pet: pet, visible: visible
                    )
                }
                for frame in frames {
                    XCTAssertTrue(visible.contains(frame))
                    XCTAssertFalse(frame.intersects(pet))
                }
                XCTAssertEqual(frames[0].midX, frames[1].midX)
                XCTAssertEqual(frames[0].midY, frames[1].midY)
                if y == origin.y { XCTAssertLessThan(frames[1].maxY, pet.minY) }
                if y == visible.minY { XCTAssertGreaterThan(frames[1].minY, pet.maxY) }
            }
        }
    }

    func testTaskPanelUsesAvailableSideWhenVerticalSpaceIsLimited() {
        let screen = NSRect(x: 0, y: 0, width: 1024, height: 640)
        for x in [CGFloat(20), 740] {
            let occupied = NSRect(x: x, y: 150, width: 240, height: 250)
            let panel = AppDelegate.placePanel(size: NSSize(width: 340, height: 340),
                                               around: occupied, centerX: occupied.midX, visible: screen, gap: 6)
            XCTAssertTrue(screen.contains(panel))
            XCTAssertFalse(panel.intersects(occupied))
        }
    }

    func testSpriteCanvasFitsBothGlowAndBubbleAtTheSameGap() {
        for size in [CGFloat(60), 120, 200] {
            let bottom = DSHPetView.bubbleBottom(for: .jingyuniang, size: size)
            XCTAssertEqual(bottom - size, 10)
            for style in [DSHPetBubblePresentation.Style.single, .aggregate] {
                let bubble = DSHPetBubblePresentation(style: style, title: "等待", detail: nil,
                    pageNumber: nil, stackDepth: 0, interactive: false, taskID: nil)
                let top = bottom + (style == .single ? 44 : 49)
                for glow in [true, false] {
                    let height = DSHPetView.panelHeight(for: .jingyuniang, size: size,
                                                        glowEnabled: glow, bubble: bubble)
                    XCTAssertEqual(height, max(top, size * (glow ? 1.55 : 1.10)))
                }
            }
        }
    }
}

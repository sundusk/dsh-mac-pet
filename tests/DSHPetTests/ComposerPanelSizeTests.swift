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

    func testBarExpandsDownFromTheFeetEvenAtScreenEdges() {
        let visible = NSRect(x: -1440, y: 24, width: 1440, height: 850)
        for size in [CGFloat(60), 120, 200] {
            let canvas = NSSize(width: max(240, 2 * size), height: size + 59)
            let origin = AppDelegate.defaultPetOrigin(size: canvas, visible: visible, idleWidth: size * 0.95)
            for point in [origin, NSPoint(x: visible.minX - canvas.width / 2, y: visible.minY),
                          NSPoint(x: visible.maxX - canvas.width / 2, y: visible.minY)] {
                let initial = NSRect(origin: point, size: canvas)
                let resting = AppDelegate.barLayout(
                    size: AppDelegate.composerPanelSize(for: .resting, expandedComposerSize: .zero),
                    pet: initial, visible: visible, skin: .xiaoyu, petSize: size
                )
                if point == origin { XCTAssertEqual(resting.petOffset, .zero) }
                let pet = initial.offsetBy(dx: resting.petOffset.width, dy: resting.petOffset.height)
                let hovering = AppDelegate.barLayout(
                    size: AppDelegate.composerPanelSize(for: .hovering, expandedComposerSize: .zero),
                    pet: pet, visible: visible, skin: .xiaoyu, petSize: size
                )
                XCTAssertEqual(hovering.petOffset, .zero)
                let feet = pet.minY + (6 * size / 208).rounded()
                XCTAssertEqual(resting.bar.midX, pet.midX)
                XCTAssertEqual(hovering.bar.midX, pet.midX)
                XCTAssertEqual(resting.bar.midY + DSHPetComposerView.restingBarHeight / 2, feet)
                XCTAssertEqual(hovering.bar.midY + DSHPetComposerView.taskBarHeight / 2, feet)
                XCTAssertTrue(visible.contains(resting.bar))
                XCTAssertTrue(visible.contains(hovering.bar.insetBy(
                    dx: (hovering.bar.width - DSHPetComposerView.taskBarWidth) / 2, dy: 0
                )))
                let input = AppDelegate.placePanel(size: NSSize(width: 340, height: 138),
                    around: pet, centerX: pet.midX, visible: visible, gap: 4)
                XCTAssertTrue(visible.contains(input))
                XCTAssertFalse(input.intersects(pet))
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

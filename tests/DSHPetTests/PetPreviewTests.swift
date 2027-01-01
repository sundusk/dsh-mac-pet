import SwiftUI
import XCTest
@testable import DSHPet

@MainActor
final class PetPreviewTests: XCTestCase {
    func testResizingKeepsPreviewCenteredAndClearOfControls() throws {
        let suite = "DSHPetTests.PetPreview.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let settings = PetSettings(defaults: defaults)
        // Render an asset-free pet; SwiftPM test bundles do not contain the sprite atlases.
        settings.skin = .classic
        settings.glowEnabled = false
        settings.showStatusBubble = true
        settings.disconnectedColor = .blue
        for mood in ["idle", "waiting", "disconnected"] {
            var centers: [CGFloat] = []
            for size: CGFloat in [60, 128, 192, 200] {
                settings.ballSize = size
                let renderer = ImageRenderer(content: PetPreview(settings: settings, mood: mood)
                    .frame(width: 272, height: 218))
                renderer.scale = 1
                let image = try XCTUnwrap(renderer.cgImage)
                let bands = try coloredBands(in: image)
                let bounds = try XCTUnwrap(bands.max { $0.height < $1.height })
                XCTAssertEqual(bands.count > 1, mood == "waiting", "Unexpected bubble visibility for \(mood)")
                centers.append(bounds.midY)
                XCTAssertEqual(bounds.width, bounds.height, accuracy: 2,
                               "The round pet must fit without its bottom being clipped at size \(size)")
                XCTAssertEqual(bounds.midX, 136, accuracy: 6)
            }
            XCTAssertLessThan(try XCTUnwrap(centers.max()) - XCTUnwrap(centers.min()), 6,
                              "Changing size must not move the preview's center")
        }
    }

    // The bubble now has a colored outline too. Separate it from the larger
    // ball at the transparent gap so both can be measured in the same render.
    private func coloredBands(in image: CGImage) throws -> [CGRect] {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let context = try XCTUnwrap(CGContext(data: &pixels, width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        var bands: [CGRect] = []
        var band = CGRect.null
        for y in 0..<height {
            var minX = width, maxX = -1
            for x in 0..<width {
                let index = (y * width + x) * 4
                let channels = pixels[index...index + 2]
                if pixels[index + 3] > 80 && Int(channels.max()!) - Int(channels.min()!) > 20 {
                    minX = min(minX, x); maxX = max(maxX, x)
                }
            }
            if maxX >= minX {
                band = band.union(CGRect(x: minX, y: y, width: maxX - minX + 1, height: 1))
            } else if !band.isNull {
                bands.append(band)
                band = .null
            }
        }
        if !band.isNull { bands.append(band) }
        return bands
    }
}

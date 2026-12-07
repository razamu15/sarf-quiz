// A view drawn offscreen, for the few tests that check what a view draws.

import SwiftUI
import Testing

/// A view drawn in Paper at 3x and read back one pixel at a time.
///
/// CHOICE: what a view draws (a shadow, a mark, a height) is tested on its pixels,
/// not left to the gallery's screenshots.
///
///     let label = try RenderedView(SectionLabel("Tense", mark: .tick))
///     #expect(label.contains(Midad.correct))
///
/// Used by: every test that checks what a view draws. The design system's:
/// AnswerDiffTests, AnswerOptionButtonTests, AnswerSheetTests, AxisGroupTests,
/// ChartScopeTests, ChipGroupTests, ChipTests, DisclosureCardTests, DrillCardTests, FloatingStartRowTests,
/// ListGroupTests, ListRowTests, ParadigmGridTests, PillTests, PromptCardTests, QuizBarTests,
/// QuoteTests, RunningTextTests, ScreenTitleTests, SectionLabelTests,
/// SegmentedRowTests, SetupAsksBlockTests, SheetSurfaceTests, TickBoxTests
/// and TypedAnswerFieldTests. The screens': PracticeQuizTypeRowTests,
/// PracticeStartRowSectionTests and QuizPromptSectionTests. And
/// `swatch(_:)`, which draws one colour to compare a pixel with.
@MainActor
struct RenderedView {
    /// One pixel, each channel 0 to 255, premultiplied by its alpha.
    struct Pixel: Equatable {
        let red: Int
        let green: Int
        let blue: Int
        let alpha: Int
    }

    /// The view's size in points.
    let size: CGSize
    private let scale: CGFloat = 3
    private let pixelWidth: Int
    private let pixelHeight: Int
    /// Red, green, blue and alpha for each pixel, row by row from the top.
    private let bytes: [UInt8]

    init(_ view: some View) throws {
        let renderer = ImageRenderer(content: view.environment(\.colorScheme, .light))
        renderer.scale = scale
        let image = try #require(renderer.cgImage, "the view drew nothing")
        pixelWidth = image.width
        pixelHeight = image.height
        size = CGSize(width: CGFloat(image.width) / scale, height: CGFloat(image.height) / scale)

        var bytes = [UInt8](repeating: 0, count: image.width * image.height * 4)
        let context = CGContext(
            data: &bytes, width: image.width, height: image.height, bitsPerComponent: 8,
            bytesPerRow: image.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )!
        context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        self.bytes = bytes
    }

    /// The pixel at a point, measured from the top left.
    func pixel(at point: CGPoint) -> Pixel {
        let column = min(Int(point.x * scale), pixelWidth - 1)
        let row = min(Int(point.y * scale), pixelHeight - 1)
        return pixel(column: column, row: row)
    }

    /// Whether some solid pixel is the colour, as Paper draws it, give or take a
    /// few levels per channel.
    func contains(_ color: Color, tolerance: Int = 6) -> Bool {
        var environment = EnvironmentValues()
        environment.colorScheme = .light
        let resolved = color.resolve(in: environment)
        let target = [resolved.red, resolved.green, resolved.blue].map { Int(($0 * 255).rounded()) }
        for row in 0..<pixelHeight {
            for column in 0..<pixelWidth {
                let pixel = pixel(column: column, row: row)
                // An edge pixel is part see-through, and darker for it.
                guard pixel.alpha == 255 else { continue }
                if abs(pixel.red - target[0]) <= tolerance,
                   abs(pixel.green - target[1]) <= tolerance,
                   abs(pixel.blue - target[2]) <= tolerance {
                    return true
                }
            }
        }
        return false
    }

    private func pixel(column: Int, row: Int) -> Pixel {
        let i = (row * pixelWidth + column) * 4
        return Pixel(red: Int(bytes[i]), green: Int(bytes[i + 1]), blue: Int(bytes[i + 2]), alpha: Int(bytes[i + 3]))
    }
}

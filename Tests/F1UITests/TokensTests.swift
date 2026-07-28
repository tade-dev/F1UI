import XCTest
import SwiftUI
@testable import F1UI

final class TokensTests: XCTestCase {
    func testAbyssColorHexValue() {
        // Abyss = #0A0A0E
        let expected = Color(red: 10.0 / 255.0, green: 10.0 / 255.0, blue: 14.0 / 255.0)
        XCTAssertEqual(F1Tokens.Colors.abyss, expected)
    }

    func testNeonCyanColorHexValue() {
        // Neon Cyan = #00FFEF
        let expected = Color(red: 0.0, green: 1.0, blue: 239.0 / 255.0)
        XCTAssertEqual(F1Tokens.Colors.neonCyan, expected)
    }

    func testSpacingScaleMonotonic() {
        let scale = [
            F1Tokens.Spacing.xxs,
            F1Tokens.Spacing.xs,
            F1Tokens.Spacing.s,
            F1Tokens.Spacing.m,
            F1Tokens.Spacing.l,
            F1Tokens.Spacing.xl,
            F1Tokens.Spacing.xxl
        ]
        for i in 1..<scale.count {
            XCTAssertLessThan(scale[i - 1], scale[i], "Spacing scale must be strictly increasing")
        }
    }

    func testRadiiScaleMonotonic() {
        let scale = [F1Tokens.Radii.s, F1Tokens.Radii.m, F1Tokens.Radii.l, F1Tokens.Radii.xl]
        for i in 1..<scale.count {
            XCTAssertLessThan(scale[i - 1], scale[i])
        }
    }

    func testDurationsAreOrdered() {
        XCTAssertLessThan(F1Tokens.Durations.quick, F1Tokens.Durations.standard)
        XCTAssertLessThan(F1Tokens.Durations.standard, F1Tokens.Durations.slow)
        XCTAssertGreaterThan(F1Tokens.Durations.quick, 0)
    }

    func testHexInitializerParsesWithHash() {
        XCTAssertEqual(Color(hex: "#0A0A0E"), F1Tokens.Colors.abyss)
    }

    func testHexInitializerParsesWithoutHash() {
        XCTAssertEqual(Color(hex: "00FFEF"), F1Tokens.Colors.neonCyan)
    }

    func testHexInitializerRejectsMalformed() {
        XCTAssertNil(Color(hex: "XYZ"))
        XCTAssertNil(Color(hex: "12345"))
        XCTAssertNil(Color(hex: "GGGGGG"))
        XCTAssertNil(Color(hex: ""))
    }
}

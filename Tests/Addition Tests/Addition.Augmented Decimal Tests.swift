import Addition
import Testing

@Suite struct `Addition.Augmented Decimal Tests` {
    @Test func `Both forms give the exact tail for every pair of two digit decimals with a finite sum`() {
        var inexact = 0
        for lhs in Decimal.finite {
            for rhs in Decimal.finite where (lhs + rhs).isFinite {
                let sum = lhs.value + rhs.value
                let general = Addition.augmented(lhs, rhs)
                let sorted = Addition.augmented(large: lhs, small: rhs)
                if general.head.value + general.tail.value != sum { inexact += 1 }
                if sorted.head.value + sorted.tail.value != sum { inexact += 1 }
            }
        }
        #expect(inexact == 0)
    }
}

private struct Decimal {
    var value: Double

    init(rounding exact: Double) {
        var unit = 1.0
        while exact.magnitude >= 100 * unit && exact.isFinite { unit *= 10 }
        let rounded = (exact / unit).rounded(.toNearestOrEven) * unit
        value = rounded.magnitude > 9900 ? (rounded < 0 ? -.infinity : .infinity) : rounded
    }
}

extension Decimal {
    static let finite: [Self] = (-9900...9900).filter { Self(rounding: Double($0)).value == Double($0) }.map { Self(rounding: Double($0)) }
}

extension Decimal: FloatingPoint {
    static var radix: Int { 10 }
    static var nan: Self { Self(rounding: .nan) }
    static var signalingNaN: Self { nan }
    static var infinity: Self { Self(rounding: .infinity) }
    static var greatestFiniteMagnitude: Self { Self(rounding: 9900) }
    static var pi: Self { Self(rounding: 3) }
    static var leastNormalMagnitude: Self { Self(rounding: 10) }
    static var leastNonzeroMagnitude: Self { Self(rounding: 1) }

    init(sign: FloatingPointSign, exponent: Int, significand: Self) {
        var scaled = sign == .minus ? -significand.value : significand.value
        for _ in 0..<Swift.max(exponent, 0) { scaled *= 10 }
        self.init(rounding: scaled)
    }
    init(signOf sign: Self, magnitudeOf magnitude: Self) { self.init(rounding: Double(signOf: sign.value, magnitudeOf: magnitude.value)) }
    init<Source: BinaryInteger>(_ source: Source) { self.init(rounding: Double(source)) }
    init?<Source: BinaryInteger>(exactly source: Source) {
        self.init(rounding: Double(source))
        guard value == Double(source) else { return nil }
    }
    init(integerLiteral literal: Int) { self.init(rounding: Double(literal)) }

    var magnitude: Self { Self(rounding: value.magnitude) }
    var sign: FloatingPointSign { value.sign }
    var exponent: Int { value.magnitude >= 1000 ? 2 : value.magnitude >= 100 ? 1 : 0 }
    var significand: Self { self }
    var ulp: Self { Self(rounding: value.magnitude >= 1000 ? 100 : value.magnitude >= 100 ? 10 : 1) }
    var nextUp: Self { self + ulp }
    var isNormal: Bool { value.isFinite && value.magnitude >= 10 }
    var isFinite: Bool { value.isFinite }
    var isZero: Bool { value.isZero }
    var isSubnormal: Bool { !value.isZero && value.magnitude < 10 }
    var isInfinite: Bool { value.isInfinite }
    var isNaN: Bool { value.isNaN }
    var isSignalingNaN: Bool { false }
    var isCanonical: Bool { true }

    static func + (lhs: Self, rhs: Self) -> Self { Self(rounding: lhs.value + rhs.value) }
    static func - (lhs: Self, rhs: Self) -> Self { Self(rounding: lhs.value - rhs.value) }
    static func * (lhs: Self, rhs: Self) -> Self { Self(rounding: lhs.value * rhs.value) }
    static func / (lhs: Self, rhs: Self) -> Self { Self(rounding: lhs.value / rhs.value) }
    static func += (lhs: inout Self, rhs: Self) { lhs = lhs + rhs }
    static func -= (lhs: inout Self, rhs: Self) { lhs = lhs - rhs }
    static func *= (lhs: inout Self, rhs: Self) { lhs = lhs * rhs }
    static func /= (lhs: inout Self, rhs: Self) { lhs = lhs / rhs }

    mutating func formRemainder(dividingBy other: Self) { value.formRemainder(dividingBy: other.value) }
    mutating func formTruncatingRemainder(dividingBy other: Self) { value.formTruncatingRemainder(dividingBy: other.value) }
    mutating func formSquareRoot() { self = Self(rounding: value.squareRoot()) }
    mutating func addProduct(_ lhs: Self, _ rhs: Self) { self = Self(rounding: value + lhs.value * rhs.value) }
    mutating func round(_ rule: FloatingPointRoundingRule) { value.round(rule) }

    func isEqual(to other: Self) -> Bool { value == other.value }
    func isLess(than other: Self) -> Bool { value < other.value }
    func isLessThanOrEqualTo(_ other: Self) -> Bool { value <= other.value }
    func isTotallyOrdered(belowOrEqualTo other: Self) -> Bool { value.isTotallyOrdered(belowOrEqualTo: other.value) }
    func distance(to other: Self) -> Self { other - self }
    func advanced(by amount: Self) -> Self { self + amount }
}

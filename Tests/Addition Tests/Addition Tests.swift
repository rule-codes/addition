import Addition
import Polarity
import Testing

enum `Addition Tests` {}

extension `Addition Tests` {
    @Suite
    struct `Addition kernels implement checked exact and saturating arithmetic` {

        @Test
        func `Reporting returns the wrapped sum and flags overflow exactly when the sum is out of range`() {
            forEveryPair(of: UInt8.self) { lhs, rhs, oracle in
                let reported = Addition.reporting(lhs, rhs)
                #expect(reported.value == lhs &+ rhs)
                #expect(reported.overflow == !UInt8.range.contains(oracle))
            }
            forEveryPair(of: Int8.self) { lhs, rhs, oracle in
                let reported = Addition.reporting(lhs, rhs)
                #expect(reported.value == lhs &+ rhs)
                #expect(reported.overflow == !Int8.range.contains(oracle))
            }
        }

        @Test
        func `Exact throws exactly when the sum is out of range and otherwise returns the sum`() {
            forEveryPair(of: UInt8.self) { lhs, rhs, oracle in
                do throws(Addition.Error) {
                    let exact = try Addition.exact(lhs, rhs)
                    #expect(UInt8.range.contains(oracle))
                    #expect(Int(exact) == oracle)
                } catch {
                    #expect(!UInt8.range.contains(oracle))
                    #expect(error == .overflow)
                }
            }
            forEveryPair(of: Int8.self) { lhs, rhs, oracle in
                do throws(Addition.Error) {
                    let exact = try Addition.exact(lhs, rhs)
                    #expect(Int8.range.contains(oracle))
                    #expect(Int(exact) == oracle)
                } catch {
                    #expect(!Int8.range.contains(oracle))
                    #expect(error == .overflow)
                }
            }
        }

        @Test
        func `Saturating returns the true sum when it fits, else the maximum, or the minimum for a signed value and a negative right operand`() {
            forEveryPair(of: UInt8.self) { lhs, rhs, oracle in
                let expected = UInt8.range.contains(oracle) ? UInt8(oracle) : UInt8.max
                #expect(Addition.saturating(lhs, rhs) == expected)
            }
            forEveryPair(of: Int8.self) { lhs, rhs, oracle in
                let expected: Int8 =
                    Int8.range.contains(oracle) ? Int8(oracle) : (rhs < 0 ? Int8.min : Int8.max)
                #expect(Addition.saturating(lhs, rhs) == expected)
            }
        }

        @Test
        func `Signed addition never produces a negative zero`() {
            for lhs in UInt8.min...UInt8.max {
                for rhs in UInt8.min...UInt8.max {
                    for lhsPolarity in polarities {
                        for rhsPolarity in polarities {
                            let result = Addition.Signed.saturating(
                                lhsMagnitude: lhs,
                                lhsPolarity: lhsPolarity,
                                rhsMagnitude: rhs,
                                rhsPolarity: rhsPolarity
                            )
                            if result.magnitude == 0 { #expect(result.polarity == .positive) }
                        }
                    }
                }
            }
            let bothNegativeZero = Addition.Signed.saturating(
                lhsMagnitude: UInt8.zero,
                lhsPolarity: .negative,
                rhsMagnitude: UInt8.zero,
                rhsPolarity: .negative
            )
            #expect(bothNegativeZero.polarity == .positive)
        }

        @Test
        func `Signed addition of opposite polarities never overflows and takes the polarity of the larger magnitude`() throws {
            for lhs in UInt8.min...UInt8.max {
                for rhs in UInt8.min...UInt8.max {
                    for lhsPolarity in polarities {
                        let rhsPolarity: Polarity = lhsPolarity == .positive ? .negative : .positive
                        let result = try Addition.Signed.exact(
                            lhsMagnitude: lhs,
                            lhsPolarity: lhsPolarity,
                            rhsMagnitude: rhs,
                            rhsPolarity: rhsPolarity
                        )
                        #expect(result.magnitude == (lhs > rhs ? lhs - rhs : rhs - lhs))
                        if lhs != rhs {
                            #expect(result.polarity == (lhs > rhs ? lhsPolarity : rhsPolarity))
                        }
                    }
                }
            }
        }

        @Test
        func `Signed addition of equal polarities overflows when the magnitudes sum past the maximum, and saturating clamps keeping the polarity`() {
            for lhs in UInt8.min...UInt8.max {
                for rhs in UInt8.min...UInt8.max {
                    for polarity in polarities {
                        let overflows = Int(lhs) + Int(rhs) > Int(UInt8.max)
                        let saturated = Addition.Signed.saturating(
                            lhsMagnitude: lhs,
                            lhsPolarity: polarity,
                            rhsMagnitude: rhs,
                            rhsPolarity: polarity
                        )
                        #expect(saturated.magnitude == (overflows ? UInt8.max : lhs + rhs))
                        if saturated.magnitude != 0 { #expect(saturated.polarity == polarity) }
                        do throws(Addition.Error) {
                            let exact = try Addition.Signed.exact(
                                lhsMagnitude: lhs,
                                lhsPolarity: polarity,
                                rhsMagnitude: rhs,
                                rhsPolarity: polarity
                            )
                            #expect(!overflows)
                            #expect(exact.magnitude == saturated.magnitude)
                        } catch {
                            #expect(overflows)
                            #expect(error == .overflow)
                        }
                    }
                }
            }
        }

        @Test
        func `signed magnitude handles zero cancellation and full-width bounds`() throws {
            let signedZero = try Addition.Signed.exact(
                lhsMagnitude: UInt.zero,
                lhsPolarity: .negative,
                rhsMagnitude: UInt.zero,
                rhsPolarity: .negative
            )
            let cancellation = try Addition.Signed.exact(
                lhsMagnitude: UInt.max,
                lhsPolarity: .negative,
                rhsMagnitude: UInt.max,
                rhsPolarity: .positive
            )
            let negativeMaximum = try Addition.Signed.exact(
                lhsMagnitude: UInt.max,
                lhsPolarity: .negative,
                rhsMagnitude: UInt.zero,
                rhsPolarity: .positive
            )

            #expect(signedZero.polarity == .positive)
            #expect(signedZero.magnitude == 0)
            #expect(cancellation.polarity == .positive)
            #expect(cancellation.magnitude == 0)
            #expect(negativeMaximum.polarity == .negative)
            #expect(negativeMaximum.magnitude == .max)
            #expect(throws: Addition.Error.overflow) {
                try Addition.Signed.exact(
                    lhsMagnitude: UInt.max,
                    lhsPolarity: .positive,
                    rhsMagnitude: 1,
                    rhsPolarity: .positive
                )
            }

            let positiveSaturation = Addition.Signed.saturating(
                lhsMagnitude: UInt.max,
                lhsPolarity: .positive,
                rhsMagnitude: 1,
                rhsPolarity: .positive
            )
            let negativeSaturation = Addition.Signed.saturating(
                lhsMagnitude: UInt.max,
                lhsPolarity: .negative,
                rhsMagnitude: 1,
                rhsPolarity: .negative
            )
            #expect(positiveSaturation.polarity == .positive)
            #expect(positiveSaturation.magnitude == .max)
            #expect(negativeSaturation.polarity == .negative)
            #expect(negativeSaturation.magnitude == .max)
        }

        @Test
        func `signed integer saturation selects the correct extreme`() {
            #expect(Addition.saturating(Int8.max, 1) == Int8.max)
            #expect(Addition.saturating(Int8.min, -1) == Int8.min)
            #expect(Addition.saturating(Int8.min, Int8.max) == -1)
            #expect(Addition.saturating(UInt8.max, 1) == UInt8.max)
        }
    }
}

private let polarities: [Polarity] = [.positive, .negative]

extension FixedWidthInteger {
    fileprivate static var range: ClosedRange<Int> { Int(min)...Int(max) }
}

private func forEveryPair<Value: FixedWidthInteger>(
    of _: Value.Type,
    _ body: (Value, Value, Int) -> Void
) {
    for lhs in Value.min...Value.max {
        for rhs in Value.min...Value.max {
            body(lhs, rhs, Int(lhs) + Int(rhs))
        }
    }
}

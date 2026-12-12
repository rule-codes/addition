#if (os(macOS) || os(Linux)) && !DEBUG
    import Addition
    import Benchmark
    import Testing

    extension Allocations {
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let larger: Swift.UInt = 7
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let smaller: Swift.UInt = 3

        @Test
        func `Addition.Signed.exact(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)`() {
            Self.record("Addition.Signed.exact(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)", expected: 0) {
                do throws(Addition.Error) {
                    Benchmark.consume(
                        try Addition.Signed.exact(
                            lhsMagnitude: Self.larger,
                            lhsPolarity: .positive,
                            rhsMagnitude: Self.smaller,
                            rhsPolarity: .negative
                        )
                    )
                } catch {}
            }
        }

        @Test
        func `Addition.Signed.saturating(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)`() {
            Self.record("Addition.Signed.saturating(lhsMagnitude:lhsPolarity:rhsMagnitude:rhsPolarity:)", expected: 0) {
                Benchmark.consume(
                    Addition.Signed.saturating(
                        lhsMagnitude: Self.larger,
                        lhsPolarity: .positive,
                        rhsMagnitude: Self.smaller,
                        rhsPolarity: .negative
                    )
                )
            }
        }
    }
#endif

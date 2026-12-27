#if (os(macOS) || os(Linux)) && !DEBUG
    import Addition
    import Benchmark
    import Testing

    extension Allocations {
        static let larger: Swift.UInt = 7
        static let smaller: Swift.UInt = 3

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

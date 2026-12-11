import Addition
import Testing

private let samples: [Float] = {
    var values: [Float] = [0, -0]
    for exponent in -10...10 {
        for significand: Float in [1, 1.5, 1.25, 1.000_001, 1.999_999, 1.333_333] {
            let value = Float(sign: .plus, exponent: exponent, significand: significand)
            values += [value, -value]
        }
    }
    return values
}()

extension `Addition Tests` {
    @Suite
    struct `Addition laws` {

        @Test
        func `Head plus tail is the exact sum while the head is finite`() {
            for lhs in samples {
                for rhs in samples {
                    let result = Addition.augmented(lhs, rhs)
                    #expect(result.head.isFinite)
                    #expect(Double(result.head) + Double(result.tail) == Double(lhs) + Double(rhs))
                    #expect(result.head == lhs + rhs)
                }
            }
        }

        @Test
        func `Exact cancellation gives zero head and zero tail`() {
            for value in samples {
                let result = Addition.augmented(value, -value)
                #expect(result.head == 0)
                #expect(result.tail == 0)
            }
        }

        @Test
        func `The large and small form gives the general result in either order`() {
            for lhs in samples {
                for rhs in samples {
                    let general = Addition.augmented(lhs, rhs)
                    let forward = Addition.augmented(large: lhs, small: rhs)
                    let swapped = Addition.augmented(large: rhs, small: lhs)
                    #expect(forward.head == general.head && forward.tail == general.tail)
                    #expect(swapped.head == general.head && swapped.tail == general.tail)
                }
            }
        }

        @Test
        func `Successor is addition of one`() {
            for value in Int8.min...Int8.max {
                let addition = Addition.reporting(value, 1)
                let successor = Addition.Successor.reporting(value)
                #expect(successor.value == addition.value && successor.overflow == addition.overflow)
                #expect(Addition.Successor.saturating(value) == Addition.saturating(value, 1))
                #expect(Result { () throws(Addition.Error) in try Addition.Successor.exact(value) } == Result { () throws(Addition.Error) in try Addition.exact(value, 1) })
            }
            #expect(throws: Addition.Error.overflow) { try Addition.Successor.exact(UInt8.max) }
        }

        @Test
        func `Advancement is addition of the count`() {
            for rawValue in UInt8.min...UInt8.max {
                for rawCount in UInt8.min...UInt8.max {
                    let value = Int8(bitPattern: rawValue)
                    let count = Int8(bitPattern: rawCount)
                    let addition = Addition.reporting(value, count)
                    let advancement = Addition.Advancement.reporting(value, by: count)
                    #expect(advancement.value == addition.value && advancement.overflow == addition.overflow)
                    #expect(Addition.Advancement.saturating(value, by: count) == Addition.saturating(value, count))
                    #expect(Result { () throws(Addition.Error) in try Addition.Advancement.exact(value, by: count) } == Result { () throws(Addition.Error) in try Addition.exact(value, count) })
                }
            }
        }
    }
}

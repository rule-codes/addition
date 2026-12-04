import Addition
import Testing

enum `Addition.Successor Tests` {}

extension `Addition.Successor Tests` {
    @Suite
    struct `Successor checks and saturates movement to the next value` {

        @Test
        func `Successor reports and throws at the greatest value`() {
            let report = Addition.Successor.reporting(UInt.max)
            #expect(report.value == 0)
            #expect(report.overflow)
            #expect(throws: Addition.Error.overflow) {
                try Addition.Successor.exact(UInt.max)
            }
        }

        @Test
        func `Exact and saturating successor operations select the next value`() throws {
            #expect(try Addition.Successor.exact(UInt(41)) == 42)
            #expect(Addition.Successor.saturating(UInt.max) == UInt.max)
        }
    }
}

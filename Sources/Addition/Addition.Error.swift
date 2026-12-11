import Polarity

extension Addition {
    @frozen public enum Error: Swift::Error, Hashable, Sendable {
        case overflow
    }
}

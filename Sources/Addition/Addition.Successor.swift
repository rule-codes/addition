extension Addition {
    public enum Successor {}
}

extension Addition.Successor {

    @inlinable
    public static func reporting<Value: FixedWidthInteger>(
        _ value: Value
    ) -> (value: Value, overflow: Bool) {
        Addition.reporting(value, 1)
    }

    @inlinable
    public static func exact<Value: FixedWidthInteger>(
        _ value: Value
    ) throws(Addition.Error) -> Value {
        try Addition.exact(value, 1)
    }

    @inlinable
    public static func saturating<Value: FixedWidthInteger>(_ value: Value) -> Value {
        Addition.saturating(value, 1)
    }
}

@available(*, deprecated, renamed: "Addition.Successor")
public typealias Successor = Addition.Successor

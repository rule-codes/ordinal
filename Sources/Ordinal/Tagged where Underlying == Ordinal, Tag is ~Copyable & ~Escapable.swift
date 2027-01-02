public import Tagged

extension Tagged where Underlying == Ordinal, Tag: ~Copyable & ~Escapable {

    @_disfavoredOverload
    @inlinable
    public init(_ uint: UInt) {
        self.init(Ordinal(uint))
    }

    @_disfavoredOverload
    @inlinable
    public init(_ int: Int) throws(Ordinal.Error) {
        self.init(try Ordinal(int))
    }

    @inlinable
    public var position: Ordinal { underlying }

    @inlinable
    public static var zero: Self { .init(_unchecked: .zero) }
}

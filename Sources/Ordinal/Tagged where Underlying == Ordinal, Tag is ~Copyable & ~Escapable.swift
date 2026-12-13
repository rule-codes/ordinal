public import Tagged

extension Tagged where Underlying == Ordinal, Tag: ~Copyable & ~Escapable {

    @inlinable
    public var position: Ordinal { underlying }

    @inlinable
    public static var zero: Self { .init(_unchecked: .zero) }
}

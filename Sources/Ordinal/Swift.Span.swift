public import Cardinal
public import Tagged

extension Swift.Span where Element: ~Copyable {

    @unsafe
    @_lifetime(borrow start)
    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public init(
        _unsafeStart start: UnsafePointer<Element>,
        count: Tagged<Element, Ordinal>.Count
    ) {
        guard let length = Int(exactly: count.underlying) else {
            preconditionFailure("Span count is not representable as Int")
        }
        self = unsafe Swift.Span(
            _unsafeStart: start,
            count: length
        )
    }
}

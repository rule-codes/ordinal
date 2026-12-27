public import Cardinal
public import Tagged

extension Swift.Span where Element: ~Copyable {

    @unsafe
    @_lifetime(borrow start)
    @inlinable
    public init(
        _unsafeStart start: UnsafePointer<Element>,
        count: Tagged<Element, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        self = unsafe Swift.Span(
            _unsafeStart: start,
            count: length
        )
    }
}

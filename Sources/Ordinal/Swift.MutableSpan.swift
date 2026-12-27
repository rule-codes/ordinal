public import Cardinal
public import Tagged

extension Swift.MutableSpan where Element: ~Copyable {

    @unsafe
    @_lifetime(borrow start)
    @inlinable
    public init(
        _unsafeStart start: UnsafeMutablePointer<Element>,
        count: Tagged<Element, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        self = unsafe Swift.MutableSpan(
            _unsafeStart: start,
            count: length
        )
    }
}

public import Cardinal
public import Tagged

extension Swift.UnsafeBufferPointer where Element: ~Copyable {

    @inlinable
    @unsafe
    public init(
        start: UnsafePointer<Element>?,
        count: Tagged<Element, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        unsafe self.init(start: start, count: length)
    }
}

extension Swift.UnsafeBufferPointer {

    @inlinable
    @unsafe
    public subscript(
        _ index: Tagged<Element, Ordinal>
    ) -> Element {
        guard let position = Int(exactly: index.underlying) else {
            preconditionFailure("Buffer position is not representable as Int")
        }
        return unsafe self[position]
    }
}

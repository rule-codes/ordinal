public import Cardinal
public import Tagged

extension Swift.UnsafeBufferPointer where Element: ~Copyable {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public init(
        start: UnsafePointer<Element>?,
        count: Tagged<Element, Ordinal>.Count
    ) {
        guard let length = Int(exactly: count.underlying) else {
            preconditionFailure("Buffer count is not representable as Int")
        }
        unsafe self.init(start: start, count: length)
    }
}

extension Swift.UnsafeBufferPointer {

    @inlinable
    public subscript(
        _ index: Tagged<Element, Ordinal>
    ) -> Element {
        guard let position = Int(exactly: index.underlying) else {
            preconditionFailure("Buffer position is not representable as Int")
        }
        return unsafe self[position]
    }
}

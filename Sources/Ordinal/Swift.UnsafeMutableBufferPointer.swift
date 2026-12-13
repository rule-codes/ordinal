public import Cardinal
public import Tagged

extension Swift.UnsafeMutableBufferPointer where Element: ~Copyable {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public init(
        start: UnsafeMutablePointer<Element>?,
        count: Tagged<Element, Ordinal>.Count
    ) {
        guard let length = Int(exactly: count.underlying) else {
            preconditionFailure("Buffer count is not representable as Int")
        }
        unsafe self.init(start: start, count: length)
    }
}

extension Swift.UnsafeMutableBufferPointer {

    @inlinable
    public subscript(
        _ index: Tagged<Element, Ordinal>
    ) -> Element {
        get {
            guard let position = Int(exactly: index.underlying) else {
                preconditionFailure("Buffer position is not representable as Int")
            }
            return unsafe self[position]
        }
        nonmutating set {
            guard let position = Int(exactly: index.underlying) else {
                preconditionFailure("Buffer position is not representable as Int")
            }
            unsafe self[position] = newValue
        }
    }
}

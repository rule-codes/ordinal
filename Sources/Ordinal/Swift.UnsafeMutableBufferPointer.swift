public import Cardinal
public import Tagged

extension Swift.UnsafeMutableBufferPointer where Element: ~Copyable {

    @inlinable
    @unsafe
    public init(
        start: UnsafeMutablePointer<Element>?,
        count: Tagged<Element, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        unsafe self.init(start: start, count: length)
    }
}

extension Swift.UnsafeMutableBufferPointer {

    @inlinable
    @unsafe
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

public import Difference
public import Tagged

extension Swift.UnsafePointer where Pointee: ~Copyable {

    @_transparent
    @unsafe
    @usableFromInline
    internal func pointer(at position: some Ordinal.`Protocol`) -> Self {
        guard let distance = Int(exactly: position.ordinal) else {
            preconditionFailure("Pointer position is not representable as Int")
        }
        return unsafe self.advanced(by: distance)
    }
}

extension Swift.UnsafePointer {

    @inlinable
    @unsafe
    public subscript(_ position: some Ordinal.`Protocol`) -> Pointee {
        unsafe pointer(at: position).pointee
    }
}

@_transparent
@unsafe
public func + <Pointee: ~Copyable>(
    lhs: UnsafePointer<Pointee>,
    rhs: Tagged<Pointee, Ordinal>.Offset
) -> UnsafePointer<Pointee> {
    guard let offset = Int(exactly: rhs.difference) else {
        preconditionFailure("Pointer offset is not representable as Int")
    }
    return unsafe lhs.advanced(by: offset)
}

@_transparent
@unsafe
public func + <Pointee: ~Copyable>(
    lhs: Tagged<Pointee, Ordinal>.Offset,
    rhs: UnsafePointer<Pointee>
) -> UnsafePointer<Pointee> {
    unsafe rhs + lhs
}

@_transparent
@unsafe
public func - <Pointee: ~Copyable>(
    lhs: UnsafePointer<Pointee>,
    rhs: Tagged<Pointee, Ordinal>.Offset
) -> UnsafePointer<Pointee> {
    guard let offset = Int(exactly: -rhs.difference) else {
        preconditionFailure("Pointer offset is not representable as Int")
    }
    return unsafe lhs.advanced(by: offset)
}

@_transparent
@unsafe
public func - <Pointee: ~Copyable>(
    lhs: UnsafePointer<Pointee>,
    rhs: UnsafePointer<Pointee>
) -> Tagged<Pointee, Ordinal>.Offset {
    Tagged<Pointee, Ordinal>.Offset(
        _unchecked: Difference(exactly: unsafe rhs.distance(to: lhs))
    )
}

extension Swift.UnsafePointer where Pointee: ~Copyable {

    @inlinable @inline(always)
    @unsafe
    public subscript(index: Tagged<Pointee, Ordinal>) -> Pointee {
        @_transparent
        unsafeAddress {
            unsafe pointer(at: index)
        }
    }
}

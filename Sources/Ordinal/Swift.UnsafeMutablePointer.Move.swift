public import Cardinal
public import Difference
public import Property
public import Tagged

extension Swift.UnsafeMutablePointer where Pointee: ~Copyable {

    public enum Move {}
}

extension Swift.UnsafeMutablePointer where Pointee: ~Copyable {

    @inlinable
    public var move: Property::Property<Move, Self> {
        unsafe Property::Property(self)
    }
}

extension Swift.UnsafeMutablePointer where Pointee: ~Copyable {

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

extension Swift.UnsafeMutablePointer {

    @inlinable
    @unsafe
    public subscript(_ position: some Ordinal.`Protocol`) -> Pointee {
        get { unsafe pointer(at: position).pointee }
        nonmutating set { unsafe pointer(at: position).pointee = newValue }
    }
}

@_transparent
@unsafe
public func + <Pointee: ~Copyable>(
    lhs: UnsafeMutablePointer<Pointee>,
    rhs: Tagged<Pointee, Ordinal>.Offset
) -> UnsafeMutablePointer<Pointee> {
    guard let offset = Int(exactly: rhs.difference) else {
        preconditionFailure("Pointer offset is not representable as Int")
    }
    return unsafe lhs.advanced(by: offset)
}

@_transparent
@unsafe
public func + <Pointee: ~Copyable>(
    lhs: Tagged<Pointee, Ordinal>.Offset,
    rhs: UnsafeMutablePointer<Pointee>
) -> UnsafeMutablePointer<Pointee> {
    unsafe rhs + lhs
}

@_transparent
@unsafe
public func - <Pointee: ~Copyable>(
    lhs: UnsafeMutablePointer<Pointee>,
    rhs: Tagged<Pointee, Ordinal>.Offset
) -> UnsafeMutablePointer<Pointee> {
    guard let offset = Int(exactly: -rhs.difference) else {
        preconditionFailure("Pointer offset is not representable as Int")
    }
    return unsafe lhs.advanced(by: offset)
}

@_transparent
@unsafe
public func - <Pointee: ~Copyable>(
    lhs: UnsafeMutablePointer<Pointee>,
    rhs: UnsafeMutablePointer<Pointee>
) -> Tagged<Pointee, Ordinal>.Offset {
    Tagged<Pointee, Ordinal>.Offset(
        _unchecked: Difference(exactly: unsafe rhs.distance(to: lhs))
    )
}

extension Swift.UnsafeMutablePointer where Pointee: ~Copyable {

    @inlinable @inline(always)
    @unsafe
    public subscript(index: Tagged<Pointee, Ordinal>) -> Pointee {
        @_transparent
        unsafeAddress {
            unsafe UnsafePointer(pointer(at: index))
        }
        @_transparent
        nonmutating unsafeMutableAddress {
            unsafe pointer(at: index)
        }
    }

    @inlinable
    @unsafe
    public func swap(
        _ i: Tagged<Pointee, Ordinal>,
        _ j: Tagged<Pointee, Ordinal>
    ) {
        let ptrI = unsafe pointer(at: i)
        let ptrJ = unsafe pointer(at: j)
        guard unsafe ptrI != ptrJ else { return }
        let temporary = unsafe ptrI.move()
        unsafe ptrI.initialize(to: ptrJ.move())
        unsafe ptrJ.initialize(to: temporary)
    }
}

extension Swift.UnsafeMutablePointer {

    @inlinable
    @unsafe
    public static func allocate(
        capacity: Tagged<Pointee, Ordinal>.Count
    ) throws(Ordinal.Error) -> UnsafeMutablePointer {
        guard let length = Int(exactly: capacity.underlying) else { throw .overflow }
        guard !length.multipliedReportingOverflow(by: MemoryLayout<Pointee>.stride).overflow else { throw .overflow }
        return Self.allocate(capacity: length)
    }

    @inlinable
    @unsafe
    public func initialize(
        repeating repeatedValue: Pointee,
        count: Tagged<Pointee, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        unsafe self.initialize(
            repeating: repeatedValue,
            count: length
        )
    }

    @inlinable
    @unsafe
    public func initialize(
        from source: UnsafePointer<Pointee>,
        count: Tagged<Pointee, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        unsafe self.initialize(
            from: source,
            count: length
        )
    }

    @inlinable
    @unsafe
    public func update(
        repeating repeatedValue: Pointee,
        count: Tagged<Pointee, Ordinal>.Count
    ) throws(Ordinal.Error) {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        unsafe self.update(
            repeating: repeatedValue,
            count: length
        )
    }
}

extension Swift.UnsafeMutablePointer where Pointee: ~Copyable {

    @inlinable
    @discardableResult
    @unsafe
    public func deinitialize(
        count: Tagged<Pointee, Ordinal>.Count
    ) throws(Ordinal.Error) -> UnsafeMutableRawPointer {
        guard let length = Int(exactly: count.underlying) else { throw .overflow }
        return unsafe self.deinitialize(count: length)
    }
}

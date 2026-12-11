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

extension Swift.UnsafeMutablePointer {

    @inlinable
    public subscript(_ position: some Ordinal.`Protocol`) -> Pointee {
        get {
            guard let index = Int(exactly: position.ordinal) else {
                preconditionFailure("Pointer position is not representable as Int")
            }
            return unsafe self[index]
        }
        nonmutating set {
            guard let index = Int(exactly: position.ordinal) else {
                preconditionFailure("Pointer position is not representable as Int")
            }
            unsafe self[index] = newValue
        }
    }
}

@_transparent
// swift-linter:disable:next unsafe pointer in public signature
// REASON: the declaration extends a pointer type; no span form states it.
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
// swift-linter:disable:next unsafe pointer in public signature
// REASON: the declaration extends a pointer type; no span form states it.
public func + <Pointee: ~Copyable>(
    lhs: Tagged<Pointee, Ordinal>.Offset,
    rhs: UnsafeMutablePointer<Pointee>
) -> UnsafeMutablePointer<Pointee> {
    unsafe rhs + lhs
}

@_transparent
// swift-linter:disable:next unsafe pointer in public signature
// REASON: the declaration extends a pointer type; no span form states it.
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
// swift-linter:disable:next unsafe pointer in public signature
// REASON: the declaration extends a pointer type; no span form states it.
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
    public subscript(index: Tagged<Pointee, Ordinal>) -> Pointee {
        @_transparent
        unsafeAddress {
            unsafe UnsafePointer(self + Tagged<Pointee, Ordinal>.Offset(fromZero: index))
        }
        @_transparent
        nonmutating unsafeMutableAddress {
            unsafe self + Tagged<Pointee, Ordinal>.Offset(fromZero: index)
        }
    }

    @inlinable
    public func swap(
        _ i: Tagged<Pointee, Ordinal>,
        _ j: Tagged<Pointee, Ordinal>
    ) {
        let ptrI = unsafe self + Tagged<Pointee, Ordinal>.Offset(fromZero: i)
        let ptrJ = unsafe self + Tagged<Pointee, Ordinal>.Offset(fromZero: j)
        guard unsafe ptrI != ptrJ else { return }
        let temporary = unsafe ptrI.move()
        unsafe ptrI.initialize(to: ptrJ.move())
        unsafe ptrJ.initialize(to: temporary)
    }
}

extension Swift.UnsafeMutablePointer {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public static func allocate(
        capacity: Tagged<Pointee, Ordinal>.Count
    ) -> UnsafeMutablePointer {
        Self.allocate(capacity: Int(capacity.underlying.rawValue))
    }

    @inlinable
    public func initialize(
        repeating repeatedValue: Pointee,
        count: Tagged<Pointee, Ordinal>.Count
    ) {
        unsafe self.initialize(
            repeating: repeatedValue,
            count: Int(count.underlying.rawValue)
        )
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public func initialize(
        from source: UnsafePointer<Pointee>,
        count: Tagged<Pointee, Ordinal>.Count
    ) {
        unsafe self.initialize(
            from: source,
            count: Int(count.underlying.rawValue)
        )
    }

    @inlinable
    public func update(
        repeating repeatedValue: Pointee,
        count: Tagged<Pointee, Ordinal>.Count
    ) {
        unsafe self.update(
            repeating: repeatedValue,
            count: Int(count.underlying.rawValue)
        )
    }
}

extension Swift.UnsafeMutablePointer where Pointee: ~Copyable {

    @inlinable
    @discardableResult
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public func deinitialize(
        count: Tagged<Pointee, Ordinal>.Count
    ) -> UnsafeMutableRawPointer {
        unsafe self.deinitialize(count: Int(count.underlying.rawValue))
    }
}

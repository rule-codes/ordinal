public import Cardinal
public import Property
public import Tagged

extension Property::Property {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public func initialize<Pointee: ~Copyable>(
        from source: UnsafeMutablePointer<Pointee>,
        count: Tagged<Pointee, Ordinal>.Count
    ) where Tag == UnsafeMutablePointer<Pointee>.Move, Base == UnsafeMutablePointer<Pointee> {
        guard let length = Int(exactly: count.underlying) else {
            preconditionFailure("Move count is not representable as Int")
        }
        unsafe base.moveInitialize(
            from: source,
            count: length
        )
    }

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration extends a pointer type; no span form states it.
    public func update<Pointee>(
        from source: UnsafeMutablePointer<Pointee>,
        count: Tagged<Pointee, Ordinal>.Count
    ) where Tag == UnsafeMutablePointer<Pointee>.Move, Base == UnsafeMutablePointer<Pointee> {
        guard let length = Int(exactly: count.underlying) else {
            preconditionFailure("Move count is not representable as Int")
        }
        unsafe base.moveUpdate(from: source, count: length)
    }
}

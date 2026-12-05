public import Subtraction
public import Property

extension Ordinal.`Protocol` {
    @inlinable
    public var predecessor: Property<Subtraction.Predecessor, Self> {
        Property(self)
    }
}

extension Property where Tag == Subtraction.Predecessor, Base: Ordinal.`Protocol` {

    @inlinable
    public func saturating() -> Base {
        Base(Ordinal(Subtraction.Predecessor.saturating(base.ordinal.rawValue)))
    }

    @inlinable
    public func exact() throws(Ordinal.Error) -> Base {
        do {
            return Base(Ordinal(try Subtraction.Predecessor.exact(base.ordinal.rawValue)))
        } catch {
            throw .underflow
        }
    }
}

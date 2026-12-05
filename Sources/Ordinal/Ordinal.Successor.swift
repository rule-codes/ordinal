public import Property
public import Addition

extension Ordinal.`Protocol` {
    @inlinable
    public var successor: Property<Addition.Successor, Self> {
        Property(self)
    }
}

extension Property where Tag == Addition.Successor, Base: Ordinal.`Protocol` {

    @inlinable
    public func saturating() -> Base {
        Base(Ordinal(Addition.Successor.saturating(base.ordinal.rawValue)))
    }

    @inlinable
    public func exact() throws(Ordinal.Error) -> Base {
        do {
            return Base(Ordinal(try Addition.Successor.exact(base.ordinal.rawValue)))
        } catch {
            throw .overflow
        }
    }
}

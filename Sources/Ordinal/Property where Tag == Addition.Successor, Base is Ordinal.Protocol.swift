public import Addition
public import Property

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

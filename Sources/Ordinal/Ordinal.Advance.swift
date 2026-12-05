public import Addition
public import Cardinal
public import Property

extension Ordinal.`Protocol` {

    @inlinable
    public var advance: Property<Addition.Advancement, Self> {
        Property(self)
    }
}

extension Property where Tag == Addition.Advancement, Base: Ordinal.`Protocol` {

    @inlinable
    public func saturating(by count: Base.Count) -> Base {
        Base(
            Ordinal(
                Addition.Advancement.saturating(
                    base.ordinal.rawValue,
                    by: count.cardinal.rawValue
                )
            )
        )
    }

    @inlinable
    public func exact(by count: Base.Count) throws(Ordinal.Error) -> Base {
        do {
            return Base(
                Ordinal(
                    try Addition.Advancement.exact(
                        base.ordinal.rawValue,
                        by: count.cardinal.rawValue
                    )
                )
            )
        } catch {
            throw .overflow
        }
    }

    @inlinable
    public func clamped(
        by count: Base.Count,
        to bound: Base
    ) -> Base {
        let result = Addition.Advancement.reporting(
            base.ordinal.rawValue,
            by: count.cardinal.rawValue
        )
        if result.overflow || result.value > bound.ordinal.rawValue {
            return bound
        }
        return Base(Ordinal(result.value))
    }
}

public import Cardinal
public import Subtraction

extension Swift.Range where Bound: Ordinal.`Protocol` {

    @inlinable
    public var isEmpty: Bool { lowerBound.ordinal >= upperBound.ordinal }
}

extension Swift.Range where Bound: Ordinal.`Protocol` {

    @inlinable
    public var count: Bound.Count {
        Bound.Count(
            Cardinal(Subtraction.saturating(upperBound.ordinal.rawValue, lowerBound.ordinal.rawValue))
        )
    }
}

extension Swift.Range where Bound: Ordinal.`Protocol` {

    @inlinable
    public init(start: Bound, count: Bound.Count) throws(Ordinal.Error) {
        let end = try start + count
        unsafe self.init(uncheckedBounds: (lower: start, upper: end))
    }

    @inlinable
    public init(start: Bound, clamping count: Bound.Count) {
        unsafe self.init(uncheckedBounds: (lower: start, upper: start.advance.saturating(by: count)))
    }
}

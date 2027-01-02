public import Addition
public import Cardinal
public import Carrier
public import Difference
public import Magnitude
public import Subtraction

public struct Ordinal {

    public let rawValue: UInt
}

extension Ordinal: Swift.Sendable {}

extension Ordinal {

    @inlinable
    public init(_ value: UInt) {
        self.rawValue = value
    }

    @inlinable
    public static var zero: Self { Ordinal(UInt.zero) }

    @inlinable
    public static var max: Self { Ordinal(UInt.max) }
}

extension Ordinal {

    @inlinable
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue == rhs.rawValue
    }

    @inlinable
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    @inlinable
    public static func <= (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue <= rhs.rawValue
    }

    @inlinable
    public static func > (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue > rhs.rawValue
    }

    @inlinable
    public static func >= (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue >= rhs.rawValue
    }
}

extension Ordinal {

    @inlinable
    public init(_ count: Cardinal) {
        self.init(count.rawValue)
    }
}

extension Ordinal {

    @inlinable
    public init?(exactly value: Int) {
        guard value >= 0 else { return nil }
        self.init(UInt(value))
    }

    @inlinable
    public init(_ value: Int) throws(Self.Error) {
        guard value >= 0 else {
            throw .negativeSource(value)
        }
        self.init(UInt(value))
    }
}

extension Ordinal {
    public typealias Advance = Addition.Advancement
}

#if SYNCHRONIZATION_AVAILABLE
    import Synchronization
#endif

extension Ordinal: Swift.CustomStringConvertible {

    public var description: String { rawValue.description }
}

#if SYNCHRONIZATION_AVAILABLE
    import Synchronization
#endif

extension Ordinal: Swift.ExpressibleByIntegerLiteral {

    @_disfavoredOverload
    @inlinable
    public init(integerLiteral value: UInt) {
        self.init(value)
    }
}

#if SYNCHRONIZATION_AVAILABLE
    import Synchronization
#endif

extension Ordinal: Swift.Hashable, Swift.Comparable {

    @inlinable
    public borrowing func hash(into hasher: inout Hasher) {
        hasher.combine(rawValue)
    }
}

extension Ordinal {

    @inlinable
    public init(_ difference: Difference) throws(Ordinal.Error) {
        guard difference >= .zero else { throw .underflow }
        self.init(difference.magnitude.value.rawValue)
    }
}

@inlinable
public func + <O, D>(lhs: O, rhs: D) throws(Ordinal.Error) -> O
where
    O: Ordinal.`Protocol`,
    D: Carrier.`Protocol`,
    D.Underlying == Difference,
    O.Domain == D.Domain
{
    if rhs.difference < .zero {
        do {
            return O(
                Ordinal(
                    try Subtraction.Retreat.exact(
                        lhs.ordinal.rawValue,
                        by: rhs.difference.magnitude.value.rawValue
                    )
                )
            )
        } catch {
            throw .underflow
        }
    }
    if rhs.difference == .zero {
        return lhs
    }
    do {
        return O(
            Ordinal(
                try Addition.Advancement.exact(
                    lhs.ordinal.rawValue,
                    by: rhs.difference.magnitude.value.rawValue
                )
            )
        )
    } catch {
        throw .overflow
    }
}

@inlinable
public func + <D, O>(lhs: D, rhs: O) throws(Ordinal.Error) -> O
where
    D: Carrier.`Protocol`,
    D.Underlying == Difference,
    O: Ordinal.`Protocol`,
    D.Domain == O.Domain
{
    try rhs + lhs
}

@inlinable
public func - <O, D>(lhs: O, rhs: D) throws(Ordinal.Error) -> O
where
    O: Ordinal.`Protocol`,
    D: Carrier.`Protocol`,
    D.Underlying == Difference,
    O.Domain == D.Domain
{
    try lhs + (-rhs)
}

@inlinable
public func - <L, R>(lhs: L, rhs: R) -> L.Offset
where
    L: Ordinal.`Protocol`,
    R: Ordinal.`Protocol`,
    L.Domain == R.Domain
{
    if lhs.ordinal.rawValue >= rhs.ordinal.rawValue {
        let magnitude = Subtraction.reporting(lhs.ordinal.rawValue, rhs.ordinal.rawValue).value
        return L.Offset(
            .positive(Difference.Magnitude(Cardinal(magnitude)))
        )
    }
    let magnitude = Subtraction.reporting(rhs.ordinal.rawValue, lhs.ordinal.rawValue).value
    return L.Offset(
        .negative(Difference.Magnitude(Cardinal(magnitude)))
    )
}

@inlinable
public func += <O, D>(lhs: inout O, rhs: D) throws(Ordinal.Error)
where
    O: Ordinal.`Protocol`,
    D: Carrier.`Protocol`,
    D.Underlying == Difference,
    O.Domain == D.Domain
{
    lhs = try lhs + rhs
}

@inlinable
public func -= <O, D>(lhs: inout O, rhs: D) throws(Ordinal.Error)
where
    O: Ordinal.`Protocol`,
    D: Carrier.`Protocol`,
    D.Underlying == Difference,
    O.Domain == D.Domain
{
    lhs = try lhs - rhs
}

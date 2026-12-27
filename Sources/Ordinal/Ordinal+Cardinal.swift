public import Cardinal
public import Carrier

@inlinable
@_disfavoredOverload
public func < <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: O,
    rhs: C
) -> Bool where O.Domain == C.Domain {
    lhs.ordinal.rawValue < rhs.cardinal.rawValue
}

@inlinable
@_disfavoredOverload
public func <= <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: O,
    rhs: C
) -> Bool where O.Domain == C.Domain {
    lhs.ordinal.rawValue <= rhs.cardinal.rawValue
}

@inlinable
@_disfavoredOverload
public func > <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: O,
    rhs: C
) -> Bool where O.Domain == C.Domain {
    lhs.ordinal.rawValue > rhs.cardinal.rawValue
}

@inlinable
@_disfavoredOverload
public func >= <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: O,
    rhs: C
) -> Bool where O.Domain == C.Domain {
    lhs.ordinal.rawValue >= rhs.cardinal.rawValue
}

@inlinable
@_disfavoredOverload
public func < <C: Carrier.`Protocol`<Cardinal>, O: Ordinal.`Protocol`>(
    lhs: C,
    rhs: O
) -> Bool where C.Domain == O.Domain {
    lhs.cardinal.rawValue < rhs.ordinal.rawValue
}

@inlinable
@_disfavoredOverload
public func <= <C: Carrier.`Protocol`<Cardinal>, O: Ordinal.`Protocol`>(
    lhs: C,
    rhs: O
) -> Bool where C.Domain == O.Domain {
    lhs.cardinal.rawValue <= rhs.ordinal.rawValue
}

@inlinable
@_disfavoredOverload
public func > <C: Carrier.`Protocol`<Cardinal>, O: Ordinal.`Protocol`>(
    lhs: C,
    rhs: O
) -> Bool where C.Domain == O.Domain {
    lhs.cardinal.rawValue > rhs.ordinal.rawValue
}

@inlinable
@_disfavoredOverload
public func >= <C: Carrier.`Protocol`<Cardinal>, O: Ordinal.`Protocol`>(
    lhs: C,
    rhs: O
) -> Bool where C.Domain == O.Domain {
    lhs.cardinal.rawValue >= rhs.ordinal.rawValue
}

@inlinable
@_disfavoredOverload
public func + <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: O,
    rhs: C
) throws(Ordinal.Error) -> O where O.Domain == C.Domain {
    try lhs.advance.exact(by: O.Count(rhs.cardinal))
}

@inlinable
@_disfavoredOverload
public func + <C: Carrier.`Protocol`<Cardinal>, O: Ordinal.`Protocol`>(
    lhs: C,
    rhs: O
) throws(Ordinal.Error) -> O where C.Domain == O.Domain {
    try rhs + lhs
}

@inlinable
@_disfavoredOverload
public func += <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: inout O,
    rhs: C
) throws(Ordinal.Error) where O.Domain == C.Domain {
    lhs = try lhs + rhs
}

@inlinable
@_disfavoredOverload
public func % <O: Ordinal.`Protocol`, C: Carrier.`Protocol`<Cardinal>>(
    lhs: O,
    rhs: C
) throws(Ordinal.Error) -> O where O.Domain == C.Domain {
    let divisor = rhs.cardinal.rawValue
    guard divisor > 0 else { throw .zeroDivisor }
    return O(Ordinal(lhs.ordinal.rawValue % divisor))
}

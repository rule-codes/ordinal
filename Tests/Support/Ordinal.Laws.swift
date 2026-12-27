public import Ordinal

#if SYNCHRONIZATION_AVAILABLE
    public import Synchronization
#endif

extension Ordinal {
    public enum Laws {}
}

extension Ordinal.Laws {
    @inlinable
    public static func advance<O: Ordinal.`Protocol`>(
        _ position: O,
        byThrowingOrStoppingAtTheLargestPosition count: O.Count
    ) -> Bool {
        let sum = position.ordinal.rawValue.addingReportingOverflow(count.cardinal.rawValue)
        let exact = Result { () throws(Ordinal.Error) in try position.advance.exact(by: count).ordinal }
        let saturating = position.advance.saturating(by: count).ordinal
        if sum.overflow {
            return exact == .failure(.overflow) && saturating == Ordinal(UInt.max)
        }
        return exact == .success(Ordinal(sum.partialValue)) && saturating == Ordinal(sum.partialValue)
    }

    @inlinable
    public static func advance<O: Ordinal.`Protocol`>(_ position: O, by count: O.Count, stopsAt bound: O) -> Bool {
        let sum = position.ordinal.rawValue.addingReportingOverflow(count.cardinal.rawValue)
        let result = position.advance.clamped(by: count, to: bound).ordinal
        if sum.overflow || sum.partialValue > bound.ordinal.rawValue {
            return result == bound.ordinal
        }
        return result == Ordinal(sum.partialValue)
    }

    @inlinable
    public static func retreat<O: Ordinal.`Protocol`>(_ position: O, by count: O.Count, stopsAt bound: O) -> Bool {
        let difference = position.ordinal.rawValue.subtractingReportingOverflow(count.cardinal.rawValue)
        let result = position.retreat.clamped(by: count, to: bound).ordinal
        if bound.ordinal >= position.ordinal || difference.overflow
            || difference.partialValue < bound.ordinal.rawValue
        {
            return result == bound.ordinal
        }
        return result == Ordinal(difference.partialValue)
    }

    @inlinable
    public static func successor<O: Ordinal.`Protocol`>(throwsAndStaysAtTheLargestPosition position: O) -> Bool {
        let exact = Result { () throws(Ordinal.Error) in try position.successor.exact().ordinal }
        let saturating = position.successor.saturating().ordinal
        guard position.ordinal.rawValue < UInt.max else {
            return exact == .failure(.overflow) && saturating == position.ordinal
        }
        let next = Ordinal(position.ordinal.rawValue + 1)
        return exact == .success(next) && saturating == next
    }

    @inlinable
    public static func predecessor<O: Ordinal.`Protocol`>(throwsAndStaysAtZero position: O) -> Bool {
        let exact = Result { () throws(Ordinal.Error) in try position.predecessor.exact().ordinal }
        let saturating = position.predecessor.saturating().ordinal
        guard position.ordinal.rawValue > 0 else {
            return exact == .failure(.underflow) && saturating == position.ordinal
        }
        let previous = Ordinal(position.ordinal.rawValue - 1)
        return exact == .success(previous) && saturating == previous
    }

    @inlinable
    public static func distance<O: Ordinal.`Protocol`>(from start: O, forwardThrowsOnlyWhenBehind target: O) -> Bool {
        let distance = Result { () throws(Ordinal.Error) in try start.distance.forward(to: target).cardinal }
        guard target.ordinal >= start.ordinal else {
            return distance == .failure(.notForward)
        }
        return distance == .success(Cardinal(target.ordinal.rawValue - start.ordinal.rawValue))
    }

    @inlinable
    public static func subtraction<O: Ordinal.`Protocol`>(givesTheSignedOffsetFrom start: O, to end: O) -> Bool {
        let offset: O.Offset = end - start
        let expected: Difference =
            end.ordinal >= start.ordinal
            ? .positive(Difference.Magnitude(Cardinal(end.ordinal.rawValue - start.ordinal.rawValue)))
            : .negative(Difference.Magnitude(Cardinal(start.ordinal.rawValue - end.ordinal.rawValue)))
        let back = Result { () throws(Ordinal.Error) in try (start + offset).ordinal }
        return offset.difference == expected && back == .success(end.ordinal)
    }

    @inlinable
    public static func addition<O: Ordinal.`Protocol`>(
        throwsOutsideTheRangeWhenAdding offset: O.Offset,
        to position: O
    ) -> Bool {
        let result = Result { () throws(Ordinal.Error) in try (position + offset).ordinal }
        let raw = position.ordinal.rawValue
        let magnitude = offset.difference.magnitude.value.rawValue
        if offset.difference < .zero {
            return raw < magnitude ? result == .failure(.underflow) : result == .success(Ordinal(raw - magnitude))
        }
        let sum = raw.addingReportingOverflow(magnitude)
        return sum.overflow ? result == .failure(.overflow) : result == .success(Ordinal(sum.partialValue))
    }

    @inlinable
    public static func range<O: Ordinal.`Protocol` & Comparable>(
        countsTheDistanceBetweenItsBounds range: Swift.Range<O>
    ) -> Bool {
        let distance = Cardinal(range.upperBound.ordinal.rawValue - range.lowerBound.ordinal.rawValue)
        let rebuilt = Result { () throws(Ordinal.Error) in
            try Swift.Range(start: range.lowerBound, count: range.count)
        }
        return range.count.cardinal == distance && rebuilt == .success(range)
            && Swift.Range(start: range.lowerBound, clamping: range.count) == range
    }
}

#if SYNCHRONIZATION_AVAILABLE
    extension Ordinal.Laws {
        @inlinable
        public static func atomic<O, C>(_ position: O, advancesWithin capacity: C) -> Bool
        where
            O: Ordinal.`Protocol` & AtomicRepresentable,
            O.AtomicRepresentation == UInt.AtomicRepresentation,
            C: Carrier.`Protocol`<Cardinal>,
            O.Domain == C.Domain
        {
            let atomic = Atomic(position)
            let returned = Result { () throws(Ordinal.Error) in try atomic.advance(within: capacity).ordinal }
            let stored = atomic.load(ordering: .relaxed).ordinal
            let size = capacity.cardinal.rawValue
            guard size > 0 else { return returned == .failure(.zeroDivisor) && stored == position.ordinal }
            let place = position.ordinal.rawValue % size
            let next = place == size - 1 ? UInt.zero : place + 1
            return returned == .success(position.ordinal) && stored == Ordinal(next)
        }
    }
#endif

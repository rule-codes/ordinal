#if SYNCHRONIZATION_AVAILABLE
    public import Cardinal
#endif

#if SYNCHRONIZATION_AVAILABLE
    public import Carrier
#endif

#if SYNCHRONIZATION_AVAILABLE
    public import Synchronization
#endif

#if SYNCHRONIZATION_AVAILABLE
    extension Atomic
    where
        Value: Ordinal.`Protocol` & AtomicRepresentable,
        Value.AtomicRepresentation == UInt.AtomicRepresentation
    {

        @inlinable
        public func advance<C: Carrier.`Protocol`<Cardinal>>(
            within capacity: C
        ) throws(Ordinal.Error) -> Value
        where Value.Domain == C.Domain {
            let size = capacity.cardinal.rawValue
            guard size > 0 else { throw .zeroDivisor }
            var current = load(ordering: .relaxed)
            var exchanged = false
            while !exchanged {
                let place = current.ordinal.rawValue % size
                (exchanged, current) = compareExchange(
                    expected: current,
                    desired: Value(Ordinal(place == size - 1 ? 0 : place + 1)),
                    successOrdering: .relaxed,
                    failureOrdering: .relaxed
                )
            }
            return current
        }
    }
#endif

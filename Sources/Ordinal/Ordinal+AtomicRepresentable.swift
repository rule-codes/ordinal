#if SYNCHRONIZATION_AVAILABLE
    public import Synchronization
#endif

extension Ordinal {

    @inlinable
    public init(_ value: UInt8) {
        self.init(UInt(value))
    }

    @inlinable
    public init(_ value: UInt16) {
        self.init(UInt(value))
    }

    @inlinable
    public init(_ value: UInt32) {
        self.init(UInt(value))
    }

    @inlinable
    public init<T: UnsignedInteger>(_ value: T) throws(Ordinal.Error) {
        guard let position = UInt(exactly: value) else { throw .overflow }
        self.init(position)
    }
}

#if SYNCHRONIZATION_AVAILABLE
    extension Ordinal: AtomicRepresentable {

        public typealias AtomicRepresentation = UInt.AtomicRepresentation

        @inlinable
        public static func encodeAtomicRepresentation(
            _ value: consuming Ordinal
        ) -> AtomicRepresentation {
            UInt.encodeAtomicRepresentation(value.rawValue)
        }

        @inlinable
        public static func decodeAtomicRepresentation(
            _ representation: consuming AtomicRepresentation
        ) -> Ordinal {
            Ordinal(UInt.decodeAtomicRepresentation(representation))
        }
    }
#endif

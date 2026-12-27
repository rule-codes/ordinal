extension Swift.UInt32 {

    @inlinable
    public init(_ position: some Ordinal.`Protocol`) throws(Ordinal.Error) {
        guard let value = UInt32(exactly: position.ordinal.rawValue) else { throw .overflow }
        self = value
    }
}

extension Swift.UnsafeMutableRawPointer {

    @inlinable
    public func advanced(by offset: some Ordinal.`Protocol`) throws(Ordinal.Error) -> Self {
        guard let distance = Int(exactly: offset.ordinal) else { throw .overflow }
        return unsafe self.advanced(by: distance)
    }

    @inlinable
    @unsafe
    public func load<T>(fromByteOffset offset: some Ordinal.`Protocol`, as type: T.Type) throws(Ordinal.Error) -> T {
        guard let distance = Int(exactly: offset.ordinal) else { throw .overflow }
        return unsafe self.load(fromByteOffset: distance, as: type)
    }

    @inlinable
    @unsafe
    public func storeBytes<T>(
        of value: T,
        toByteOffset offset: some Ordinal.`Protocol`,
        as type: T.Type
    ) throws(Ordinal.Error) {
        guard let distance = Int(exactly: offset.ordinal) else { throw .overflow }
        unsafe self.storeBytes(of: value, toByteOffset: distance, as: type)
    }
}

extension Swift.UnsafeRawPointer {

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
}

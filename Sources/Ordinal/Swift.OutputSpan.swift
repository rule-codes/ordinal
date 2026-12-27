extension Swift.OutputSpan where Element: ~Copyable {

    @inlinable
    @_lifetime(self: copy self)
    public mutating func swapAt(
        _ i: some Ordinal.`Protocol`,
        _ j: some Ordinal.`Protocol`
    ) throws(Ordinal.Error) {
        guard let first = Int(exactly: i.ordinal), first < count else {
            throw .outOfBounds(i.ordinal)
        }
        guard let second = Int(exactly: j.ordinal), second < count else {
            throw .outOfBounds(j.ordinal)
        }
        swapAt(first, second)
    }
}

extension Swift.MutableCollection where Self.Index == Int {

    @inlinable
    public mutating func swapAt(_ i: some Ordinal.`Protocol`, _ j: some Ordinal.`Protocol`) throws(Ordinal.Error) {
        guard let first = Int(exactly: i.ordinal), first >= startIndex, first < endIndex else {
            throw .outOfBounds(i.ordinal)
        }
        guard let second = Int(exactly: j.ordinal), second >= startIndex, second < endIndex else {
            throw .outOfBounds(j.ordinal)
        }
        self.swapAt(first, second)
    }
}

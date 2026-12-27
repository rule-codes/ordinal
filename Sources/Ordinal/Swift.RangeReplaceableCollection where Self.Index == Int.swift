extension Swift.RangeReplaceableCollection where Self.Index == Int {

    @inlinable
    public mutating func insert(_ newElement: __owned Element, at i: some Ordinal.`Protocol`) throws(Ordinal.Error) {
        guard let index = Int(exactly: i.ordinal), index >= startIndex, index <= endIndex else {
            throw .outOfBounds(i.ordinal)
        }
        self.insert(newElement, at: index)
    }

    @discardableResult
    @inlinable
    public mutating func remove(at i: some Ordinal.`Protocol`) throws(Ordinal.Error) -> Element {
        guard let index = Int(exactly: i.ordinal), index >= startIndex, index < endIndex else {
            throw .outOfBounds(i.ordinal)
        }
        return self.remove(at: index)
    }
}

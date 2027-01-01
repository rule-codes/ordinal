import Ordinal
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

enum `Storage direction Tests` {}

extension `Storage direction Tests` {
    @Suite(.serialized, .hang)
    struct `Ordinal storage positions cannot reverse direction` {
        @Test
        func `plain pointer positions cannot read backwards`() async {
            await #expect(processExitsWith: .failure) {
                let values = [10, 20]
                values.withUnsafeBufferPointer { buffer in
                    let second = unsafe buffer.baseAddress!.advanced(by: 1)
                    precondition(unsafe second[Ordinal(UInt.max)] == 10)
                }
            }
        }

        @Test
        func `other domain pointer positions retain exact conversion`() async {
            await #expect(processExitsWith: .failure) {
                let values = [10, 20]
                values.withUnsafeBufferPointer { buffer in
                    let second = unsafe buffer.baseAddress!.advanced(by: 1)
                    let position = Tagged<OtherDomain, Ordinal>(Ordinal(UInt.max))
                    precondition(unsafe second[position] == 10)
                }
            }
        }

        @Test
        func `mutable pointer positions cannot read backwards`() async {
            await #expect(processExitsWith: .failure) {
                var values = [10, 20]
                values.withUnsafeMutableBufferPointer { buffer in
                    let second = unsafe buffer.baseAddress!.advanced(by: 1)
                    precondition(unsafe second[Ordinal(UInt.max)] == 10)
                }
            }
        }

        @Test
        func `mutable pointer positions cannot write backwards`() async {
            await #expect(processExitsWith: .failure) {
                var values = [10, 20]
                values.withUnsafeMutableBufferPointer { buffer in
                    let second = unsafe buffer.baseAddress!.advanced(by: 1)
                    unsafe second[Ordinal(UInt.max)] = 99
                }
            }
        }

        @Test
        func `raw pointers refuse a byte offset that is not an Int`() {
            let values: [UInt8] = [10, 20]
            values.withUnsafeBytes { buffer in
                let second = unsafe buffer.baseAddress!.advanced(by: 1)
                unsafe #expect(throws: Ordinal.Error.overflow) { try unsafe second.advanced(by: Ordinal(UInt.max)) }
                #expect(throws: Ordinal.Error.overflow) {
                    try unsafe second.load(fromByteOffset: Ordinal(UInt.max), as: UInt8.self)
                }
            }
        }

        @Test
        func `mutable raw pointers refuse a byte offset that is not an Int`() {
            var values: [UInt8] = [10, 20]
            values.withUnsafeMutableBytes { buffer in
                let second = unsafe buffer.baseAddress!.advanced(by: 1)
                unsafe #expect(throws: Ordinal.Error.overflow) { try unsafe second.advanced(by: Ordinal(UInt.max)) }
                #expect(throws: Ordinal.Error.overflow) {
                    try unsafe second.load(fromByteOffset: Ordinal(UInt.max), as: UInt8.self)
                }
                #expect(throws: Ordinal.Error.overflow) {
                    try unsafe second.storeBytes(of: UInt8(99), toByteOffset: Ordinal(UInt.max), as: UInt8.self)
                }
            }
            #expect(values == [10, 20])
        }

        @Test(arguments: [2 as UInt, UInt(Int.max) + 1, UInt.max])
        func `collections refuse a position outside their indices and stay as they were`(raw: UInt) {
            let outside = Ordinal(raw)
            var values = SignedIndices()
            #expect(throws: Ordinal.Error.outOfBounds(outside)) { try values.swapAt(outside, Ordinal.zero) }
            #expect(throws: Ordinal.Error.outOfBounds(outside)) { try values.swapAt(Ordinal.zero, outside) }
            #expect(throws: Ordinal.Error.outOfBounds(outside)) { try values.remove(at: outside) }
            #expect(throws: Ordinal.Error.outOfBounds(outside)) { try values.insert(99, at: outside) }
            #expect(values.values == [10, 20])
        }

        @Test
        func `a slice refuses a position before its first index and at its end`() throws(Ordinal.Error) {
            var slice = [10, 20, 30, 40][1..<3]
            #expect(throws: Ordinal.Error.outOfBounds(.zero)) { try slice.swapAt(Ordinal.zero, Ordinal(1)) }
            #expect(throws: Ordinal.Error.outOfBounds(.zero)) { try slice.swapAt(Ordinal(1), Ordinal.zero) }
            #expect(throws: Ordinal.Error.outOfBounds(3)) { try slice.swapAt(Ordinal(3), Ordinal(1)) }
            #expect(throws: Ordinal.Error.outOfBounds(3)) { try slice.swapAt(Ordinal(1), Ordinal(3)) }
            #expect(throws: Ordinal.Error.outOfBounds(.zero)) { try slice.remove(at: Ordinal.zero) }
            #expect(throws: Ordinal.Error.outOfBounds(3)) { try slice.remove(at: Ordinal(3)) }
            #expect(throws: Ordinal.Error.outOfBounds(.zero)) { try slice.insert(99, at: Ordinal.zero) }
            #expect(throws: Ordinal.Error.outOfBounds(4)) { try slice.insert(99, at: Ordinal(4)) }
            #expect(Array(slice) == [20, 30])
            try slice.insert(99, at: Ordinal(3))
            try slice.insert(98, at: Ordinal(1))
            #expect(Array(slice) == [98, 20, 30, 99])
            try slice.swapAt(Ordinal(4), Ordinal(1))
            #expect(Array(slice) == [99, 20, 30, 98])
            let first = try slice.remove(at: Ordinal(1))
            #expect(first == 99)
        }
    }
}

private struct OtherDomain: ~Copyable, ~Escapable {}

private struct SignedIndices: MutableCollection, RangeReplaceableCollection {
    var values = [10, 20]
    var startIndex: Int { -1 }
    var endIndex: Int { startIndex + values.count }
    func index(after i: Int) -> Int { i + 1 }
    subscript(i: Int) -> Int {
        get { values[i + 1] }
        set { values[i + 1] = newValue }
    }
    mutating func replaceSubrange<C: Swift.Collection>(
        _ subrange: Range<Int>,
        with newElements: C
    ) where C.Element == Int {
        values.replaceSubrange(
            (subrange.lowerBound + 1)..<(subrange.upperBound + 1),
            with: newElements
        )
    }
}

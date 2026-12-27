import Cardinal
import Difference
import Ordinal
import Tagged
import Testing

@Suite struct `Swift.UnsafeMutablePointer.Move Tests` {
    @Test
    func `Offset arithmetic moves a mutable pointer and measures the distance`() {
        var values: [Int] = [10, 20, 30]
        values.withUnsafeMutableBufferPointer { buffer in
            let start = buffer.baseAddress!
            let offset = Tagged<Int, Ordinal>.Offset(_unchecked: Difference(2))
            let end = unsafe offset + start
            let distance: Tagged<Int, Ordinal>.Offset = unsafe end - start

            #expect(unsafe end.pointee == 30)
            #expect(distance == offset)
            #expect(unsafe (end - offset).pointee == 10)
        }
    }

    @Test
    func `The index subscript writes through a mutable pointer`() {
        var values: [Int] = [10, 20, 30]
        values.withUnsafeMutableBufferPointer { buffer in
            let start = buffer.baseAddress!
            unsafe start[Tagged<Int, Ordinal>(Ordinal(1))] = 25
        }
        #expect(values == [10, 25, 30])
    }

    @Test
    func `Typed counts allocate, initialize and update storage`() throws(Ordinal.Error) {
        let count = Tagged<Int, Ordinal>.Count(Cardinal(2))
        let source = try unsafe UnsafeMutablePointer<Int>.allocate(capacity: count)
        let target = try unsafe UnsafeMutablePointer<Int>.allocate(capacity: count)
        try unsafe source.initialize(repeating: 4, count: count)
        try unsafe target.initialize(from: source, count: count)
        #expect(unsafe target[Ordinal(1)] == 4)

        try unsafe target.update(repeating: 9, count: count)
        #expect(unsafe target[Ordinal(0)] == 9)
        #expect(unsafe target[Ordinal(1)] == 9)

        try unsafe source.deinitialize(count: count)
        try unsafe target.deinitialize(count: count)
        unsafe source.deallocate()
        unsafe target.deallocate()
    }
}

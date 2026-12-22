import Difference
import Ordinal
import Tagged
import Testing

@Suite struct `Swift.UnsafePointer Tests` {
    @Test
    func `An offset added before a pointer moves it forward`() {
        let values: [Int] = [10, 20, 30]
        values.withUnsafeBufferPointer { buffer in
            let start = buffer.baseAddress!
            let end = unsafe Tagged<Int, Ordinal>.Offset(_unchecked: Difference(2)) + start
            #expect(unsafe end.pointee == 30)
        }
    }

    @Test
    func `The index subscript reads the element at a tagged position`() {
        let values: [Int] = [10, 20, 30]
        values.withUnsafeBufferPointer { buffer in
            let start = buffer.baseAddress!
            #expect(unsafe start[Tagged<Int, Ordinal>(Ordinal(1))] == 20)
        }
    }
}

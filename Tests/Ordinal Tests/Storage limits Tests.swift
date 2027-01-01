import Cardinal
import Difference
import Ordinal
import Standard_Library_Extensions_Test_Support
import Tagged
import Testing

enum `Storage limits Tests` {}

extension `Storage limits Tests` {
    @Suite struct `Storage adapters refuse a count that is not an Int` {
        @Test(arguments: [UInt(Int.max) + 1, UInt.max])
        func `an array of too many elements is nil and asks for no element`(raw: UInt) {
            var asked = 0
            let array: [Int]? = Array(count: Tagged<Int, Cardinal>(Cardinal(raw))) { _ in
                asked += 1
                return asked
            }
            #expect(array == nil)
            #expect(asked == 0)
        }

        @Test(arguments: [UInt(Int.max) + 1, UInt.max])
        func `pointers, buffers and spans throw and leave the storage as it was`(raw: UInt) {
            let count = Tagged<Int, Cardinal>(Cardinal(raw))
            let source = UnsafeMutablePointer<Int>.allocate(capacity: 1)
            let target = UnsafeMutablePointer<Int>.allocate(capacity: 1)
            unsafe source.initialize(to: 10)
            unsafe target.initialize(to: 20)
            #expect(throws: Ordinal.Error.overflow) {
                _ = try unsafe UnsafeBufferPointer(start: UnsafePointer(source), count: count)
            }
            #expect(throws: Ordinal.Error.overflow) {
                _ = try unsafe UnsafeMutableBufferPointer(start: source, count: count)
            }
            #expect(throws: Ordinal.Error.overflow) {
                _ = try unsafe Span(_unsafeStart: UnsafePointer(source), count: count)
            }
            #expect(throws: Ordinal.Error.overflow) { _ = try unsafe MutableSpan(_unsafeStart: source, count: count) }
            #expect(throws: Ordinal.Error.overflow) { try unsafe target.move.initialize(from: source, count: count) }
            #expect(throws: Ordinal.Error.overflow) { try unsafe target.move.update(from: source, count: count) }
            #expect(throws: Ordinal.Error.overflow) { try unsafe target.initialize(repeating: 30, count: count) }
            #expect(throws: Ordinal.Error.overflow) { try unsafe target.initialize(from: source, count: count) }
            #expect(throws: Ordinal.Error.overflow) { try unsafe target.update(repeating: 30, count: count) }
            unsafe #expect(throws: Ordinal.Error.overflow) { try unsafe target.deinitialize(count: count) }
            #expect(unsafe source.pointee == 10)
            #expect(unsafe target.pointee == 20)
            unsafe source.deallocate()
            unsafe target.deallocate()
        }

        @Test(arguments: [UInt(Int.max) / 8 + 1, UInt(Int.max), UInt(Int.max) + 1, UInt.max])
        func `an allocation whose size in bytes is not an Int throws`(raw: UInt) {
            #expect(throws: Ordinal.Error.overflow) {
                _ = try unsafe UnsafeMutablePointer<UInt64>.allocate(capacity: Tagged<UInt64, Cardinal>(Cardinal(raw)))
            }
        }

        @Test(arguments: [2 as UInt, UInt(Int.max) + 1, UInt.max])
        func `an output span refuses a position past its last element`(raw: UInt) {
            let outside = Ordinal(raw)
            var values = [10, 20]
            values.withUnsafeMutableBufferPointer { buffer in
                var output = unsafe OutputSpan(buffer: buffer, initializedCount: 2)
                let first = Result { () throws(Ordinal.Error) in try output.swapAt(outside, Ordinal.zero) }
                let second = Result { () throws(Ordinal.Error) in try output.swapAt(Ordinal.zero, outside) }
                #expect(throws: Ordinal.Error.outOfBounds(outside)) { try first.get() }
                #expect(throws: Ordinal.Error.outOfBounds(outside)) { try second.get() }
                _ = unsafe output.finalize(for: buffer)
            }
            #expect(values == [10, 20])
        }
    }

    @Suite(.serialized, .hang)
    struct `Unchecked positions stop before they reach storage` {
        @Test(
            arguments: ["array", "contiguous-get", "contiguous-set", "inline-get", "inline-set"],
            [2 as UInt, UInt(Int.max) + 1]
        )
        func `arrays stop at the position of their count`(operation: String, raw: UInt) async {
            await #expect(processExitsWith: .failure) { [operation = operation as String, raw = raw as UInt] in
                let position = Ordinal(raw)
                var contiguous: ContiguousArray = [10, 20]
                var inline: InlineArray<2, Int> = [10, 20]
                switch operation {
                case "array": _ = [10, 20][unchecked: position]
                case "contiguous-get": _ = contiguous[unchecked: position]
                case "contiguous-set": contiguous[unchecked: position] = 30
                case "inline-get": _ = inline[unchecked: position]
                case "inline-set": inline[unchecked: position] = 30
                default: break
                }
            }
        }

        @Test(arguments: ["buffer", "mutable-buffer-get", "mutable-buffer-set"])
        func `buffers stop at the first position that is not an Int`(operation: String) async {
            await #expect(processExitsWith: .failure) { [operation = operation as String] in
                let index = Tagged<Int, Ordinal>(Ordinal(UInt(Int.max) + 1))
                var values = [10, 20]
                values.withUnsafeMutableBufferPointer { buffer in
                    switch operation {
                    case "buffer": precondition(unsafe UnsafeBufferPointer(buffer)[index] == 10)
                    case "mutable-buffer-get": precondition(unsafe buffer[index] == 10)
                    case "mutable-buffer-set": unsafe buffer[index] = 30
                    default: break
                    }
                }
            }
        }

        @Test(arguments: ["plus", "minus", "mutable-plus", "mutable-minus"])
        func `pointers stop at the first offset that is not an Int`(operation: String) async {
            await #expect(processExitsWith: .failure) { [operation = operation as String] in
                let large = Difference.Magnitude(Cardinal(UInt(Int.max) + 1))
                let offset = Tagged<Int, Ordinal>.Offset(_unchecked: .positive(large))
                let beyond = Difference.Magnitude(Cardinal(UInt(Int.max) + 2))
                let opposite = Tagged<Int, Ordinal>.Offset(_unchecked: .positive(beyond))
                var values = [10, 20]
                values.withUnsafeMutableBufferPointer { buffer in
                    let start = buffer.baseAddress!
                    switch operation {
                    case "plus": precondition(unsafe (UnsafePointer(start) + offset) != UnsafePointer(start))
                    case "minus": precondition(unsafe (UnsafePointer(start) - opposite) != UnsafePointer(start))
                    case "mutable-plus": precondition(unsafe (start + offset) != start)
                    case "mutable-minus": precondition(unsafe (start - opposite) != start)
                    default: break
                    }
                }
            }
        }
    }
}

import Cardinal
import Carrier
import Difference
import Ordinal
import Ordinal_Test_Support
import Standard_Library_Extensions_Test_Support
import Synchronization
import Tagged
import Testing

private enum Seats {}

private struct Seat: Ordinal.`Protocol` {
    typealias Domain = Seats
    typealias Count = Tagged<Seats, Cardinal>

    let ordinal: Ordinal

    init(_ ordinal: Ordinal) {
        self.ordinal = ordinal
    }
}

private let positions: [UInt] = [0, 1, 5, UInt(Int.max), UInt.max - 1, UInt.max]
private let counts: [UInt] = [0, 1, 3, UInt(Int.max), UInt.max]
private let differences: [Difference] = [
    .zero, .positive(Difference.Magnitude(Cardinal(2 as UInt))), .negative(Difference.Magnitude(Cardinal(2 as UInt))),
    .positive(Difference.Magnitude(Cardinal.max)), .negative(Difference.Magnitude(Cardinal.max)),
]

private func verify<O: Ordinal.`Protocol`>(_ conformer: O.Type) {
    for raw in positions {
        let position = O(Ordinal(raw))
        #expect(Ordinal.Laws.successor(throwsAndStaysAtTheLargestPosition: position))
        #expect(Ordinal.Laws.predecessor(throwsAndStaysAtZero: position))
        for amount in counts {
            let count = O.Count(Cardinal(amount))
            #expect(Ordinal.Laws.advance(position, byThrowingOrStoppingAtTheLargestPosition: count))
            for bound in positions {
                #expect(Ordinal.Laws.advance(position, by: count, stopsAt: O(Ordinal(bound))))
                #expect(Ordinal.Laws.retreat(position, by: count, stopsAt: O(Ordinal(bound))))
            }
        }
        for other in positions {
            #expect(Ordinal.Laws.distance(from: position, forwardThrowsOnlyWhenBehind: O(Ordinal(other))))
            #expect(Ordinal.Laws.subtraction(givesTheSignedOffsetFrom: position, to: O(Ordinal(other))))
        }
        for difference in differences {
            #expect(Ordinal.Laws.addition(throwsOutsideTheRangeWhenAdding: O.Offset(difference), to: position))
        }
    }
}

@Test
func `every ordinal conformer keeps the position laws`() {
    verify(Ordinal.self)
    verify(Tagged<Seats, Ordinal>.self)
    verify(Seat.self)
}

@Test
func `every range of positions counts the distance between its bounds`() {
    for lower in positions {
        for upper in positions where lower <= upper {
            #expect(Ordinal.Laws.range(countsTheDistanceBetweenItsBounds: Ordinal(lower)..<Ordinal(upper)))
            #expect(
                Ordinal.Laws.range(
                    countsTheDistanceBetweenItsBounds:
                        Tagged<Seats, Ordinal>(Ordinal(lower))..<Tagged<Seats, Ordinal>(Ordinal(upper))
                )
            )
        }
    }
}

@Test
func `an atomic position advances within its capacity, wraps to zero and refuses no capacity`() {
    for (raw, capacity) in [
        (UInt(0), UInt(1)), (0, 3), (1, 3), (2, 3), (7, 3), (UInt.max - 1, UInt.max), (UInt.max, 1), (UInt.max, 2),
        (UInt.max, UInt.max), (0, 0), (5, 0),
    ] {
        #expect(Ordinal.Laws.atomic(Ordinal(raw), advancesWithin: Cardinal(capacity)))
        #expect(
            Ordinal.Laws.atomic(
                Tagged<Seats, Ordinal>(Ordinal(raw)),
                advancesWithin: Tagged<Seats, Cardinal>(Cardinal(capacity))
            )
        )
    }
}

@Test(.hang)
func `tasks that advance one atomic position each get a position of their own`() async throws {
    let cursor = Cursor()
    let taken = try await withThrowingTaskGroup(of: [Ordinal].self) { group in
        for _ in 0..<4 {
            group.addTask { try (0..<1_000).map { _ in try cursor.position.advance(within: Cardinal(4_000)) } }
        }
        return try await group.reduce(into: []) { $0 += $1 }
    }
    #expect(taken.count == 4_000)
    #expect(Set(taken).count == 4_000)
    #expect(cursor.position.load(ordering: .relaxed) == .zero)
}

@Test(.hang)
func `unchecked distance traps when the target is behind`() async {
    await #expect(processExitsWith: .failure) {
        _ = Ordinal(5 as UInt).distance.unchecked(to: Ordinal(4 as UInt))
    }
}

private final class Cursor: Sendable {
    let position = Atomic<Ordinal>(.zero)
}

private struct Mark: Ordinal.`Protocol`, Comparable {
    typealias Domain = Never
    typealias Count = Cardinal

    let ordinal: Ordinal

    init(_ ordinal: Ordinal) {
        self.ordinal = ordinal
    }

    static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.ordinal > rhs.ordinal
    }
}

private struct Length: Carrier.`Protocol` {
    typealias Domain = Never
    typealias Underlying = Cardinal

    let underlying: Cardinal

    init(_ underlying: consuming Cardinal) {
        self.underlying = underlying
    }
}

@Test
func `adding a count throws only past the largest position`() throws(Ordinal.Error) {
    let last = Ordinal(UInt.max)
    let step = Length(.one)
    let reached = try Ordinal(UInt.max - 1) + step
    #expect(reached == last)
    #expect(throws: Ordinal.Error.overflow) { try last + step }
    #expect(throws: Ordinal.Error.overflow) { try step + last }
    #expect(throws: Ordinal.Error.overflow) { try last + Cardinal.one }

    var position = Ordinal(UInt.max - 1)
    try position += Cardinal.one
    #expect(position == last)
    #expect(throws: Ordinal.Error.overflow) { try position += Cardinal.one }
    #expect(throws: Ordinal.Error.overflow) { try position += step }
    #expect(position == last)
}

@Test
func `the remainder by a count throws only for a count of zero`() throws(Ordinal.Error) {
    let remainder = try Ordinal(5 as UInt) % Cardinal(3)
    #expect(remainder == Ordinal(2 as UInt))
    #expect(throws: Ordinal.Error.zeroDivisor) { try Ordinal(5 as UInt) % Cardinal.zero }
}

@Test
func `a range that would end past the largest position throws, or stops there when clamped`() {
    let last = Ordinal(UInt.max)
    #expect(throws: Ordinal.Error.overflow) { try Swift.Range(start: last, count: Cardinal.one) }
    let clamped = Swift.Range(start: Ordinal(UInt.max - 2), clamping: Cardinal(5))
    #expect(clamped == Ordinal(UInt.max - 2)..<last)
    #expect(clamped.count == Cardinal(2))
}

@Test
func `a range whose bounds run backwards holds no position`() {
    let range = Mark(Ordinal(5 as UInt))..<Mark(Ordinal(3 as UInt))
    #expect(range.isEmpty)
    #expect(range.count == .zero)
}

@Test
func `an unsigned integer becomes a position only when it is a UInt`() throws(Ordinal.Error) {
    #expect(Ordinal(UInt8.max) == Ordinal(255 as UInt))
    #expect(Ordinal(UInt16.max) == Ordinal(65_535 as UInt))
    #expect(Ordinal(UInt32.max) == Ordinal(4_294_967_295 as UInt))
    let position = try Ordinal(7 as UInt128)
    #expect(position == Ordinal(7 as UInt))
    let last = try Ordinal(UInt128(UInt.max))
    #expect(last == Ordinal(UInt.max))
    #expect(throws: Ordinal.Error.overflow) { try Ordinal(UInt128(UInt.max) + 1) }
}

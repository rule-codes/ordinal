import Cardinal
import Difference
import Ordinal
import Ordinal_Test_Support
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
func `an atomic position advances within its capacity and wraps to zero`() {
    for (raw, capacity) in [(UInt(0), UInt(1)), (0, 3), (1, 3), (2, 3), (UInt.max - 1, UInt.max)] {
        #expect(Ordinal.Laws.atomic(Ordinal(raw), advancesWithin: Cardinal(capacity)))
        #expect(
            Ordinal.Laws.atomic(
                Tagged<Seats, Ordinal>(Ordinal(raw)),
                advancesWithin: Tagged<Seats, Cardinal>(Cardinal(capacity))
            )
        )
    }
}

@Test(.timeLimit(.minutes(1)))
func `adding a count traps on overflow`() async {
    await #expect(processExitsWith: .failure) {
        _ = Ordinal(UInt.max) + Cardinal.one
    }
}

@Test(.timeLimit(.minutes(1)))
func `unchecked distance traps when the target is behind`() async {
    await #expect(processExitsWith: .failure) {
        _ = Ordinal(5 as UInt).distance.unchecked(to: Ordinal(4 as UInt))
    }
}

@Test(.timeLimit(.minutes(1)))
func `remainder by a zero count traps`() async {
    await #expect(processExitsWith: .failure) {
        _ = Ordinal(5 as UInt) % Cardinal.zero
    }
}

@Test(.timeLimit(.minutes(1)))
func `a range from a start and count traps when its end would overflow`() async {
    await #expect(processExitsWith: .failure) {
        _ = Swift.Range(start: Ordinal(UInt.max), count: Cardinal.one)
    }
}

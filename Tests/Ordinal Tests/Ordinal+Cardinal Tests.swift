import Cardinal
import Carrier
import Ordinal
import Testing

@Suite struct `Ordinal+Cardinal Tests` {
    private struct Length: Carrier.`Protocol` {
        typealias Domain = Never
        typealias Underlying = Cardinal

        let underlying: Cardinal

        init(_ underlying: consuming Cardinal) {
            self.underlying = underlying
        }
    }

    @Test
    func `A position compares against a count by their raw values`() {
        let position = Ordinal(2)
        #expect(position < Cardinal(3))
        #expect(!(position < Cardinal(2)))
        #expect(position <= Cardinal(2))
        #expect(!(position <= Cardinal.one))
        #expect(position > Cardinal.one)
        #expect(!(position > Cardinal(2)))
        #expect(position >= Cardinal(2))
        #expect(!(position >= Cardinal(3)))
    }

    @Test
    func `A count compares against a position by their raw values`() {
        let position = Ordinal(2)
        #expect(Cardinal.one < position)
        #expect(!(Cardinal(2) < position))
        #expect(Cardinal(2) <= position)
        #expect(!(Cardinal(3) <= position))
        #expect(Cardinal(3) > position)
        #expect(!(Cardinal(2) > position))
        #expect(Cardinal(2) >= position)
        #expect(!(Cardinal.one >= position))
    }

    @Test
    func `A count added before a position advances it`() throws(Ordinal.Error) {
        let advanced = try Cardinal(3) + Ordinal(2)
        #expect(advanced == Ordinal(5))
    }

    @Test
    func `A position advances in place by any carrier of a count`() throws(Ordinal.Error) {
        var position = Ordinal(2)
        try position += Length(Cardinal(4))
        #expect(position == Ordinal(6))
    }
}

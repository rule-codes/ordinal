import Cardinal
import Ordinal
import Testing

@Suite struct `Ordinal.Protocol Tests` {
    @Test
    func `A position advances in place by its count`() {
        var position = Ordinal(2)
        position += Cardinal(3)
        #expect(position == Ordinal(5))
    }
}

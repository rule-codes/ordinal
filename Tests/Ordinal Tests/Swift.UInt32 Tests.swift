import Ordinal
import Testing

@Suite struct `Swift.UInt32 Tests` {
    @Test
    func `A position converts to a UInt32 of the same value`() {
        #expect(UInt32(Ordinal(7)) == 7)
    }
}

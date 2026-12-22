import Ordinal
import Testing

@Suite struct `Swift.UInt64 Tests` {
    @Test
    func `A position converts to a UInt64 of the same value`() {
        #expect(UInt64(Ordinal(7)) == 7)
    }
}

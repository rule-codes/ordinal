import Ordinal
import Testing

@Suite struct `Swift.UInt32 Tests` {
    @Test
    func `A position converts to a UInt32 of the same value`() throws(Ordinal.Error) {
        let value = try UInt32(Ordinal(7))
        #expect(value == 7)
    }

    @Test
    func `A position above the largest UInt32 is refused`() {
        #expect(throws: Never.self) { try UInt32(Ordinal(UInt(UInt32.max))) }
        #expect(throws: Ordinal.Error.overflow) { try UInt32(Ordinal(UInt(UInt32.max) + 1)) }
    }
}

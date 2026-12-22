import Ordinal
import Testing

@Suite struct `Swift.Int Tests` {
    private func pattern<O: Ordinal.`Protocol`>(of position: O) -> Int {
        Int(bitPattern: position)
    }

    @Test
    func `A generic position keeps its bit pattern as an Int`() {
        #expect(pattern(of: Ordinal(7)) == 7)
        #expect(pattern(of: Ordinal(UInt.max)) == -1)
    }
}

extension Ordinal {

    public enum Error: Swift.Error, Hashable {

        case overflow

        case underflow

        case negativeSource(Int)

        case notForward

        case outOfBounds(Ordinal)

        case zeroDivisor
    }
}

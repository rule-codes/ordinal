public import Cardinal
public import Difference
public import Magnitude
public import Tagged

extension Tagged where Underlying == Difference, Tag: ~Copyable & ~Escapable {

    @inlinable
    public init<O: Ordinal.`Protocol`>(_ ordinal: O) where O.Domain == Tag {
        self.init(_unchecked: .positive(Difference.Magnitude(Cardinal(ordinal.ordinal.rawValue))))
    }

    @inlinable
    public init<O: Ordinal.`Protocol`>(fromZero ordinal: O) where O.Domain == Tag {
        self.init(ordinal)
    }
}

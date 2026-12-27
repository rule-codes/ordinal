# ordinal

Use this package when you need a zero-based position that can't be negative and must not be mixed up with a count or an offset.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ordinal", branch: "main")`
- `.product(name: "Ordinal", package: "ordinal")`
- `.product(name: "Ordinal Test Support", package: "ordinal")`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Ordinal` (library)
- `Ordinal Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Ordinal

- `Ordinal` (struct)
- `Ordinal.Advance` (typealias)
- `Ordinal.AtomicRepresentation` (typealias)
- `Ordinal.Count` (typealias)
- `Ordinal.Distance` (enum)
- `Ordinal.Domain` (typealias)
- `Ordinal.Error` (enum)
- `Ordinal.Offset` (typealias)
- `Ordinal.Protocol` (typealias)
- `Ordinal.Underlying` (typealias)
- `Tagged.Count` (typealias)
- `Tagged.Domain` (typealias)
- `Tagged.Offset` (typealias)
- `UnsafeMutablePointer.Move` (enum)

### Ordinal_Test_Support

- `Ordinal.Laws` (enum)

## Laws

- `Ordinal.Laws.addition(throwsOutsideTheRangeWhenAdding:to:)`
- `Ordinal.Laws.advance(_:by:stopsAt:)`
- `Ordinal.Laws.advance(_:byThrowingOrStoppingAtTheLargestPosition:)`
- `Ordinal.Laws.atomic(_:advancesWithin:)`
- `Ordinal.Laws.distance(from:forwardThrowsOnlyWhenBehind:)`
- `Ordinal.Laws.predecessor(throwsAndStaysAtZero:)`
- `Ordinal.Laws.range(countsTheDistanceBetweenItsBounds:)`
- `Ordinal.Laws.retreat(_:by:stopsAt:)`
- `Ordinal.Laws.subtraction(givesTheSignedOffsetFrom:to:)`
- `Ordinal.Laws.successor(throwsAndStaysAtTheLargestPosition:)`

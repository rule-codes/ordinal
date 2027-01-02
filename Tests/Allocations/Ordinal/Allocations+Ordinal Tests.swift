#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Ordinal
    import Synchronization
    import Testing

    extension Allocations {
        typealias Position = Tagged<Int, Ordinal>

        static let ordinalOne = Ordinal(1 as UInt)
        static let ordinalThree = Ordinal(3 as UInt)
        static let ordinalCardinal = Cardinal(2)
        static let ordinalNeverCount = Tagged<Never, Cardinal>(2)
        static let ordinalDifference = Difference(exactly: 1)
        static let ordinalPositionOne = Position(Ordinal(1 as UInt))
        static let ordinalPositionThree = Position(Ordinal(3 as UInt))
        static let ordinalCount = Position.Count(Cardinal(2))
        static let ordinalOffset = Position.Offset(exactly: 1)
        static let ordinalArray = [10, 20, 30, 40]
        static let ordinalContiguous: ContiguousArray<Int> = [10, 20, 30, 40]
        static let ordinalInline: InlineArray<4, Int> = [10, 20, 30, 40]
        static let ordinalAtomic = Atomic<Ordinal>(Ordinal(0 as UInt))

        static func ordinalBitPattern(_ position: some Ordinal.`Protocol`) -> Int {
            Int(bitPattern: position)
        }

        static func ordinalPointee(_ pointer: UnsafePointer<Int>, _ position: some Ordinal.`Protocol`) -> Int {
            pointer[position]
        }

        static func ordinalPointee(_ pointer: UnsafeMutablePointer<Int>, _ position: some Ordinal.`Protocol`) -> Int {
            pointer[position]
        }

        static func withOrdinalBuffer(_ body: (UnsafeMutablePointer<Int>) -> Void) {
            let pointer = UnsafeMutablePointer<Int>.allocate(capacity: 4)
            pointer.initialize(repeating: 0, count: 4)
            body(pointer)
            pointer.deinitialize(count: 4)
            pointer.deallocate()
        }

        @Test
        func `Ordinal.init(_:)`() {
            Self.record("Ordinal.init(_:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(Ordinal(5 as UInt))
                    Benchmark.consume(try Ordinal(5 as UInt32))
                    Benchmark.consume(Ordinal(Self.ordinalCardinal))
                    Benchmark.consume(Ordinal(Self.ordinalThree) as Ordinal)
                    Benchmark.consume(try Ordinal(Self.ordinalArray.count))
                    Benchmark.consume(try Ordinal(Self.ordinalDifference))
                } catch {}
            }
        }

        @Test
        func `Ordinal.decodeAtomicRepresentation(_:)`() {
            let representation = Ordinal.encodeAtomicRepresentation(Self.ordinalThree)
            Self.record("Ordinal.decodeAtomicRepresentation(_:)", expected: 0) {
                Benchmark.consume(Ordinal.decodeAtomicRepresentation(representation))
            }
        }

        @Test
        func `Atomic.advance(within:)`() {
            Self.record("Atomic.advance(within:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalAtomic.advance(within: Self.ordinalCardinal))
                } catch {}
            }
        }

        @Test
        func `Ordinal.Protocol.+(_:_:)`() {
            Self.record("Ordinal.`Protocol`.+(_:_:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalOne + Self.ordinalCardinal)
                    Benchmark.consume(try Self.ordinalPositionOne + Self.ordinalCount)
                } catch {}
            }
        }

        @Test
        func `Ordinal.Protocol.+=(_:_:)`() {
            Self.record("Ordinal.`Protocol`.+=(_:_:)", expected: 0) {
                do throws(Ordinal.Error) {
                    var position = Self.ordinalPositionOne
                    try position += Self.ordinalCount
                    Benchmark.consume(position)
                } catch {}
            }
        }

        @Test
        func `+(_:_:)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                Self.record("+(_:_:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try Self.ordinalOne + Self.ordinalNeverCount)
                        Benchmark.consume(try Self.ordinalNeverCount + Self.ordinalOne)
                        Benchmark.consume(try Self.ordinalOne + Self.ordinalDifference)
                        Benchmark.consume(try Self.ordinalDifference + Self.ordinalOne)
                        Benchmark.consume(pointer + Self.ordinalOffset)
                        Benchmark.consume(Self.ordinalOffset + pointer)
                        Benchmark.consume(constant + Self.ordinalOffset)
                        Benchmark.consume(Self.ordinalOffset + constant)
                    } catch {}
                }
            }
        }

        @Test
        func `-(_:_:)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                let end = pointer + Self.ordinalOffset
                let constantEnd = constant + Self.ordinalOffset
                Self.record("-(_:_:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try Self.ordinalThree - Self.ordinalDifference)
                    } catch {}
                    Benchmark.consume(Self.ordinalThree - Self.ordinalOne)
                    Benchmark.consume(end - Self.ordinalOffset)
                    Benchmark.consume(end - pointer)
                    Benchmark.consume(constantEnd - Self.ordinalOffset)
                    Benchmark.consume(constantEnd - constant)
                }
            }
        }

        @Test
        func `a position plus a signed offset`() {
            Self.record(
                "+(_:_:) where D.Underlying == Difference, D: Carrier.`Protocol`, O.Domain == D.Domain, O: Ordinal.`Protocol`",
                expected: 0
            ) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalPositionThree + Self.ordinalOffset)
                } catch {}
            }
        }

        @Test
        func `a signed offset plus a position`() {
            Self.record(
                "+(_:_:) where D.Domain == O.Domain, D.Underlying == Difference, D: Carrier.`Protocol`, O: Ordinal.`Protocol`",
                expected: 0
            ) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalOffset + Self.ordinalPositionThree)
                } catch {}
            }
        }

        @Test
        func `a position minus a signed offset`() {
            Self.record(
                "-(_:_:) where D.Underlying == Difference, D: Carrier.`Protocol`, O.Domain == D.Domain, O: Ordinal.`Protocol`",
                expected: 0
            ) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalPositionThree - Self.ordinalOffset)
                } catch {}
            }
        }

        @Test
        func `+=(_:_:)`() {
            Self.record("+=(_:_:)", expected: 0) {
                do throws(Ordinal.Error) {
                    var position = Self.ordinalOne
                    try position += Self.ordinalNeverCount
                    try position += Self.ordinalDifference
                    Benchmark.consume(position)
                } catch {}
            }
        }

        @Test
        func `-=(_:_:)`() {
            Self.record("-=(_:_:)", expected: 0) {
                var position = Self.ordinalThree
                do throws(Ordinal.Error) {
                    try position -= Self.ordinalDifference
                } catch {}
                Benchmark.consume(position)
            }
        }

        @Test
        func `Tagged.init(_:)`() {
            Self.record("Tagged.init(_:)", expected: 0) {
                Benchmark.consume(Position.Offset(Self.ordinalPositionThree))
                Benchmark.consume(Position.Count(Self.ordinalPositionThree))
                Benchmark.consume(Position(Self.ordinalThree))
                Benchmark.consume(Position(Self.ordinalThree.rawValue))
                do throws(Ordinal.Error) { Benchmark.consume(try Position(Self.ordinalArray.count)) } catch {}
            }
        }

        @Test
        func `Tagged.init(fromZero:)`() {
            Self.record("Tagged.init(fromZero:)", expected: 0) {
                Benchmark.consume(Position.Offset(fromZero: Self.ordinalPositionThree))
            }
        }

        @Test
        func `Tagged.ordinal`() {
            Self.record("Tagged.ordinal", expected: 0) {
                Benchmark.consume(Self.ordinalPositionThree.ordinal)
            }
        }

        @Test
        func `Tagged.position`() {
            Self.record("Tagged.position", expected: 0) {
                Benchmark.consume(Self.ordinalPositionThree.position)
            }
        }

        @Test
        func `Tagged.zero`() {
            Self.record("Tagged.zero", expected: 0) {
                Benchmark.consume(Position.zero)
            }
        }

        @Test
        func `Property.saturating(by:)`() {
            Self.record("Property.saturating(by:)", expected: 0) {
                Benchmark.consume(Self.ordinalPositionOne.advance.saturating(by: Self.ordinalCount))
                Benchmark.consume(Self.ordinalPositionThree.retreat.saturating(by: Self.ordinalCount))
            }
        }

        @Test
        func `Property.exact(by:)`() {
            Self.record("Property.exact(by:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalPositionOne.advance.exact(by: Self.ordinalCount))
                    Benchmark.consume(try Self.ordinalPositionThree.retreat.exact(by: Self.ordinalCount))
                } catch {}
            }
        }

        @Test
        func `Property.clamped(by:to:)`() {
            Self.record("Property.clamped(by:to:)", expected: 0) {
                Benchmark.consume(Self.ordinalPositionOne.advance.clamped(by: Self.ordinalCount, to: Self.ordinalPositionThree))
                Benchmark.consume(Self.ordinalPositionThree.retreat.clamped(by: Self.ordinalCount, to: Self.ordinalPositionOne))
            }
        }

        @Test
        func `Property.forward(to:)`() {
            Self.record("Property.forward(to:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalPositionOne.distance.forward(to: Self.ordinalPositionThree))
                } catch {}
            }
        }

        @Test
        func `Property.unchecked(to:)`() {
            Self.record("Property.unchecked(to:)", expected: 0) {
                Benchmark.consume(Self.ordinalPositionOne.distance.unchecked(to: Self.ordinalPositionThree))
            }
        }

        @Test
        func `Property.saturating()`() {
            Self.record("Property.saturating()", expected: 0) {
                Benchmark.consume(Self.ordinalPositionOne.successor.saturating())
                Benchmark.consume(Self.ordinalPositionOne.predecessor.saturating())
            }
        }

        @Test
        func `Property.exact()`() {
            Self.record("Property.exact()", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalPositionOne.successor.exact())
                    Benchmark.consume(try Self.ordinalPositionOne.predecessor.exact())
                } catch {}
            }
        }

        @Test
        func `Swift.Int.init(exactly:)`() {
            Self.record("Swift.Int.init(exactly:)", expected: 0) {
                Benchmark.consume(Int(exactly: Self.ordinalThree))
                Benchmark.consume(Int(exactly: Self.ordinalPositionThree))
            }
        }

        @Test
        func `Swift.Int.init(bitPattern:)`() {
            Self.record("Swift.Int.init(bitPattern:)", expected: 0) {
                Benchmark.consume(Int(bitPattern: Self.ordinalThree))
                Benchmark.consume(Int(bitPattern: Self.ordinalPositionThree))
                Benchmark.consume(Self.ordinalBitPattern(Self.ordinalThree))
            }
        }

        @Test
        func `Swift.UInt32.init(_:)`() {
            Self.record("Swift.UInt32.init(_:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try UInt32(Self.ordinalPositionThree))
                } catch {}
            }
        }

        @Test
        func `Swift.UInt64.init(_:)`() {
            Self.record("Swift.UInt64.init(_:)", expected: 0) {
                Benchmark.consume(UInt64(Self.ordinalPositionThree))
            }
        }

        @Test
        func `Swift.Array.init(count:_:)`() {
            Self.record("Swift.Array.init(count:_:)", expected: 1) {
                Benchmark.consume([Int](count: Self.ordinalCount) { position in Int(bitPattern: position) })
            }
        }

        @Test
        func `Swift.Array.subscript(unchecked:)`() {
            Self.record("Swift.Array.subscript(unchecked:)", expected: 0) {
                Benchmark.consume(Self.ordinalArray[unchecked: Self.ordinalPositionThree])
            }
        }

        @Test
        func `Swift.ContiguousArray.subscript(unchecked:)`() {
            var array = Self.ordinalContiguous
            Self.record("Swift.ContiguousArray.subscript(unchecked:)", expected: 0) {
                array[unchecked: Self.ordinalPositionOne] = array[unchecked: Self.ordinalPositionThree]
                Benchmark.consume(array[unchecked: Self.ordinalPositionOne])
            }
        }

        @Test
        func `Swift.InlineArray.subscript(unchecked:)`() {
            var array = Self.ordinalInline
            Self.record("Swift.InlineArray.subscript(unchecked:)", expected: 0) {
                array[unchecked: Self.ordinalPositionOne] = array[unchecked: Self.ordinalPositionThree]
                Benchmark.consume(array[unchecked: Self.ordinalPositionOne])
            }
        }

        @Test
        func `Swift.MutableCollection.swapAt(_:_:)`() {
            var array = Self.ordinalArray
            array.reserveCapacity(8)
            Self.record("Swift.MutableCollection.swapAt(_:_:)", expected: 0) {
                do throws(Ordinal.Error) {
                    try array.swapAt(Self.ordinalPositionOne, Self.ordinalPositionThree)
                    Benchmark.consume(array.count)
                } catch {}
            }
        }

        @Test
        func `Swift.RangeReplaceableCollection.insert(_:at:)`() {
            var array = Self.ordinalArray
            array.reserveCapacity(8)
            Self.record("Swift.RangeReplaceableCollection.insert(_:at:)", expected: 0) {
                do throws(Ordinal.Error) {
                    try array.insert(50, at: Self.ordinalPositionOne)
                    array.removeLast()
                    Benchmark.consume(array.count)
                } catch {}
            }
        }

        @Test
        func `Swift.RangeReplaceableCollection.remove(at:)`() {
            var array = Self.ordinalArray
            array.reserveCapacity(8)
            Self.record("Swift.RangeReplaceableCollection.remove(at:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try array.remove(at: Self.ordinalPositionOne))
                    array.append(20)
                } catch {}
            }
        }

        @Test
        func `Swift.Range.init(start:count:)`() {
            Self.record("Swift.Range.init(start:count:)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Range(start: Self.ordinalPositionOne, count: Self.ordinalCount))
                } catch {}
            }
        }

        @Test
        func `Swift.Range.init(start:clamping:)`() {
            Self.record("Swift.Range.init(start:clamping:)", expected: 0) {
                Benchmark.consume(Range(start: Self.ordinalPositionOne, clamping: Self.ordinalCount))
            }
        }

        @Test
        func `Swift.OutputSpan.swapAt(_:_:)`() {
            Self.withOrdinalBuffer { pointer in
                let buffer = UnsafeMutableBufferPointer(start: pointer, count: 4)
                Self.record("Swift.OutputSpan.swapAt(_:_:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        var span = OutputSpan(buffer: buffer, initializedCount: 4)
                        try span.swapAt(Self.ordinalPositionOne, Self.ordinalPositionThree)
                        Benchmark.consume(span.finalize(for: buffer))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.Span.init(_unsafeStart:count:)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                Self.record("Swift.Span.init(_unsafeStart:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        let span = try Span(_unsafeStart: constant, count: Self.ordinalCount)
                        Benchmark.consume(span.count)
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.MutableSpan.init(_unsafeStart:count:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.MutableSpan.init(_unsafeStart:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        let span = try MutableSpan(_unsafeStart: pointer, count: Self.ordinalCount)
                        Benchmark.consume(span.count)
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeBufferPointer.init(start:count:)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                Self.record("Swift.UnsafeBufferPointer.init(start:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try UnsafeBufferPointer(start: constant, count: Self.ordinalCount))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeBufferPointer.subscript(_:)`() {
            Self.withOrdinalBuffer { pointer in
                let buffer = UnsafeBufferPointer(start: UnsafePointer(pointer), count: 4)
                Self.record("Swift.UnsafeBufferPointer.subscript(_:)", expected: 0) {
                    Benchmark.consume(buffer[Self.ordinalPositionThree])
                }
            }
        }

        @Test
        func `Swift.UnsafeMutableBufferPointer.init(start:count:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutableBufferPointer.init(start:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try UnsafeMutableBufferPointer(start: pointer, count: Self.ordinalCount))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutableBufferPointer.subscript(_:)`() {
            Self.withOrdinalBuffer { pointer in
                let buffer = UnsafeMutableBufferPointer(start: pointer, count: 4)
                Self.record("Swift.UnsafeMutableBufferPointer.subscript(_:)", expected: 0) {
                    buffer[Self.ordinalPositionOne] = buffer[Self.ordinalPositionThree]
                    Benchmark.consume(buffer[Self.ordinalPositionOne])
                }
            }
        }

        @Test
        func `Swift.UnsafePointer.subscript(_:)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                Self.record("Swift.UnsafePointer.subscript(_:)", expected: 0) {
                    Benchmark.consume(constant[Self.ordinalPositionThree])
                    Benchmark.consume(constant[Self.ordinalThree])
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.subscript(_:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.subscript(_:)", expected: 0) {
                    pointer[Self.ordinalPositionOne] = pointer[Self.ordinalPositionThree]
                    pointer[Self.ordinalOne] = pointer[Self.ordinalThree]
                    Benchmark.consume(pointer[Self.ordinalPositionOne])
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.swap(_:_:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.swap(_:_:)", expected: 0) {
                    pointer.swap(Self.ordinalPositionOne, Self.ordinalPositionThree)
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.move`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.move", expected: 0) {
                    Benchmark.consume(pointer.move)
                }
            }
        }

        @Test
        func `Property::Property.initialize(from:count:)`() {
            Self.withOrdinalBuffer { pointer in
                let target = pointer + Position.Offset(exactly: 2)
                Self.record("Property::Property.initialize(from:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        try target.move.initialize(from: pointer, count: Self.ordinalCount)
                    } catch {}
                }
            }
        }

        @Test
        func `Property::Property.update(from:count:)`() {
            Self.withOrdinalBuffer { pointer in
                let target = pointer + Position.Offset(exactly: 2)
                Self.record("Property::Property.update(from:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        try target.move.update(from: pointer, count: Self.ordinalCount)
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.allocate(capacity:)`() {
            Self.record("Swift.UnsafeMutablePointer.allocate(capacity:)", expected: 1) {
                do throws(Ordinal.Error) {
                    let pointer = try UnsafeMutablePointer<Int>.allocate(capacity: Self.ordinalCount)
                    Benchmark.consume(pointer)
                    pointer.deallocate()
                } catch {}
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.initialize(repeating:count:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.initialize(repeating:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        try pointer.initialize(repeating: 7, count: Self.ordinalCount)
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.initialize(from:count:)`() {
            Self.withOrdinalBuffer { pointer in
                let source = UnsafePointer(pointer + Position.Offset(exactly: 2))
                Self.record("Swift.UnsafeMutablePointer.initialize(from:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        try pointer.initialize(from: source, count: Self.ordinalCount)
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.update(repeating:count:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.update(repeating:count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        try pointer.update(repeating: 7, count: Self.ordinalCount)
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.deinitialize(count:)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.deinitialize(count:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try pointer.deinitialize(count: Self.ordinalCount))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeRawPointer.advanced(by:)`() {
            Self.withOrdinalBuffer { pointer in
                let raw = UnsafeRawPointer(pointer)
                Self.record("Swift.UnsafeRawPointer.advanced(by:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try raw.advanced(by: Self.ordinalPositionThree))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeRawPointer.load(fromByteOffset:as:)`() {
            Self.withOrdinalBuffer { pointer in
                let raw = UnsafeRawPointer(pointer)
                Self.record("Swift.UnsafeRawPointer.load(fromByteOffset:as:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try raw.load(fromByteOffset: Self.ordinalPositionThree, as: UInt8.self))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutableRawPointer.advanced(by:)`() {
            Self.withOrdinalBuffer { pointer in
                let raw = UnsafeMutableRawPointer(pointer)
                Self.record("Swift.UnsafeMutableRawPointer.advanced(by:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try raw.advanced(by: Self.ordinalPositionThree))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutableRawPointer.load(fromByteOffset:as:)`() {
            Self.withOrdinalBuffer { pointer in
                let raw = UnsafeMutableRawPointer(pointer)
                Self.record("Swift.UnsafeMutableRawPointer.load(fromByteOffset:as:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        Benchmark.consume(try raw.load(fromByteOffset: Self.ordinalPositionThree, as: UInt8.self))
                    } catch {}
                }
            }
        }

        @Test
        func `Swift.UnsafeMutableRawPointer.storeBytes(of:toByteOffset:as:)`() {
            Self.withOrdinalBuffer { pointer in
                let raw = UnsafeMutableRawPointer(pointer)
                Self.record("Swift.UnsafeMutableRawPointer.storeBytes(of:toByteOffset:as:)", expected: 0) {
                    do throws(Ordinal.Error) {
                        try raw.storeBytes(of: 9 as UInt8, toByteOffset: Self.ordinalPositionThree, as: UInt8.self)
                    } catch {}
                }
            }
        }

        @Test
        func `Ordinal.init(_: Difference)`() {
            Self.record("Ordinal.init(_: Difference)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Ordinal(Self.ordinalDifference))
                } catch {}
            }
        }

        @Test
        func `Tagged.init(_: O)`() {
            Self.record("Tagged.init(_: O)", expected: 0) {
                Benchmark.consume(Position.Offset(Self.ordinalPositionThree))
            }
        }

        @Test
        func `Property.saturating(by: Base.Count)`() {
            Self.record("Property.saturating(by: Base.Count)", expected: 0) {
                Benchmark.consume(Self.ordinalPositionOne.advance.saturating(by: Self.ordinalCount))
                Benchmark.consume(Self.ordinalPositionThree.retreat.saturating(by: Self.ordinalCount))
            }
        }

        @Test
        func `Property.exact(by: Base.Count)`() {
            Self.record("Property.exact(by: Base.Count)", expected: 0) {
                do throws(Ordinal.Error) {
                    Benchmark.consume(try Self.ordinalPositionOne.advance.exact(by: Self.ordinalCount))
                    Benchmark.consume(try Self.ordinalPositionThree.retreat.exact(by: Self.ordinalCount))
                } catch {}
            }
        }

        @Test
        func `Property.clamped(by: Base.Count, to: Base)`() {
            Self.record("Property.clamped(by: Base.Count, to: Base)", expected: 0) {
                Benchmark.consume(
                    Self.ordinalPositionOne.advance.clamped(by: Self.ordinalCount, to: Self.ordinalPositionThree)
                )
                Benchmark.consume(
                    Self.ordinalPositionThree.retreat.clamped(by: Self.ordinalCount, to: Self.ordinalPositionOne)
                )
            }
        }

        @Test
        func `Swift.Int.init(exactly: Tagged<Tag, Ordinal>)`() {
            Self.record("Swift.Int.init(exactly: Tagged<Tag, Ordinal>)", expected: 0) {
                Benchmark.consume(Int(exactly: Self.ordinalPositionThree))
            }
        }

        @Test
        func `Swift.Int.init(bitPattern: some Ordinal.Protocol)`() {
            Self.record("Swift.Int.init(bitPattern: some Ordinal.`Protocol`)", expected: 0) {
                Benchmark.consume(Self.ordinalBitPattern(Self.ordinalThree))
                Benchmark.consume(Self.ordinalBitPattern(Self.ordinalPositionThree))
            }
        }

        @Test
        func `Swift.UnsafePointer.subscript(_: Tagged<Pointee, Ordinal>)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                Self.record("Swift.UnsafePointer.subscript(_: Tagged<Pointee, Ordinal>)", expected: 0) {
                    Benchmark.consume(constant[Self.ordinalPositionThree])
                }
            }
        }

        @Test
        func `Swift.UnsafePointer.subscript(_: some Ordinal.Protocol)`() {
            Self.withOrdinalBuffer { pointer in
                let constant = UnsafePointer(pointer)
                Self.record("Swift.UnsafePointer.subscript(_: some Ordinal.`Protocol`)", expected: 0) {
                    Benchmark.consume(Self.ordinalPointee(constant, Self.ordinalThree))
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.subscript(_: Tagged<Pointee, Ordinal>)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.subscript(_: Tagged<Pointee, Ordinal>)", expected: 0) {
                    pointer[Self.ordinalPositionOne] = pointer[Self.ordinalPositionThree]
                    Benchmark.consume(pointer[Self.ordinalPositionOne])
                }
            }
        }

        @Test
        func `Swift.UnsafeMutablePointer.subscript(_: some Ordinal.Protocol)`() {
            Self.withOrdinalBuffer { pointer in
                Self.record("Swift.UnsafeMutablePointer.subscript(_: some Ordinal.`Protocol`)", expected: 0) {
                    Benchmark.consume(Self.ordinalPointee(pointer, Self.ordinalThree))
                }
            }
        }
    }
#endif

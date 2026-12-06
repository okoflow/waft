import CoreGraphics
import Testing
@testable import WaftFeatures

struct ChoiceFlowTests {
    @Test
    func `keeps the choices on one line when they fit`() {
        let lines = ChoiceFlow.lines(of: [40, 40, 40], fitting: 124, spacing: 2)

        #expect(lines == [0 ..< 3])
    }

    @Test
    func `moves the choices that do not fit to the next line`() {
        let lines = ChoiceFlow.lines(of: [40, 40, 40, 40], fitting: 100, spacing: 2)

        #expect(lines == [0 ..< 2, 2 ..< 4])
    }

    @Test
    func `splits the choices evenly between the lines`() {
        let lines = ChoiceFlow.lines(of: [30, 30, 30, 30, 30, 30], fitting: 160, spacing: 2)

        #expect(lines == [0 ..< 3, 3 ..< 6])
    }

    @Test
    func `keeps a wide choice from an even split that does not fit`() {
        let lines = ChoiceFlow.lines(of: [20, 20, 20, 90], fitting: 100, spacing: 2)

        #expect(lines == [0 ..< 3, 3 ..< 4])
    }

    @Test
    func `gives a choice wider than the row a line of its own`() {
        let lines = ChoiceFlow.lines(of: [30, 200, 30], fitting: 100, spacing: 2)

        #expect(lines == [0 ..< 1, 1 ..< 2, 2 ..< 3])
    }

    @Test
    func `has no lines without choices`() {
        #expect(ChoiceFlow.lines(of: [], fitting: 100, spacing: 2).isEmpty)
    }
}

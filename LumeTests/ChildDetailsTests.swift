@testable import Lume
import Testing

@MainActor
struct ChildDetailsTests {
    @Test func fullNameFallsBackToTheShortName() {
        let child = Child(name: "Aarav")
        #expect(child.displayFullName == "Aarav")

        child.fullName = "Aarav Sharma"
        #expect(child.displayFullName == "Aarav Sharma")
    }

    @Test func classAndHouseAreJoinedAndEitherCanBeMissing() {
        let child = Child(name: "Aarav")
        #expect(child.classAndHouse == nil)

        child.classSection = "Class 7-B"
        #expect(child.classAndHouse == "Class 7-B")

        child.house = "Blue House"
        #expect(child.classAndHouse == "Class 7-B · Blue House")

        child.classSection = nil
        #expect(child.classAndHouse == "Blue House")
    }
}

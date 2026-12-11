import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct ChildDraftTests {
    private func schools(in context: ModelContext) throws -> [School] {
        try context.fetch(FetchDescriptor<School>())
    }

    @Test func aNameIsRequiredButASchoolIsNot() {
        var draft = ChildDraft()
        #expect(!draft.canSave)

        draft.name = "   "
        #expect(!draft.canSave)

        draft.name = "Aarav"
        #expect(draft.canSave)
    }

    @Test func addingAChildWithoutASchoolCreatesNoSchool() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        let child = try ChildDraft(name: "  Aarav ", schoolName: "  ").save(in: context)
        try context.save()

        #expect(child.name == "Aarav")
        #expect(child.school == nil)
        #expect(try schools(in: context).isEmpty)
    }

    @Test func addingAChildWithASchoolCreatesIt() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        let child = try ChildDraft(name: "Aarav", schoolName: " Delhi Public School ").save(in: context)
        try context.save()

        #expect(child.school?.name == "Delhi Public School")
        #expect(try schools(in: context).count == 1)
    }

    @Test func childrenAtTheSameSchoolShareIt() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        let first = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        let second = try ChildDraft(name: "Diya", schoolName: "delhi public school").save(in: context)
        try context.save()

        #expect(first.school === second.school)
        #expect(try schools(in: context).count == 1)
    }

    @Test func editingChangesTheNameAndMovesTheChildToAnotherSchool() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        try context.save()

        var draft = ChildDraft(child: child)
        draft.name = "Aarav Sharma"
        draft.schoolName = "Kendriya Vidyalaya"
        try draft.save(editing: child, in: context)
        try context.save()

        #expect(child.name == "Aarav Sharma")
        #expect(child.school?.name == "Kendriya Vidyalaya")
        #expect(try schools(in: context).map(\.name) == ["Kendriya Vidyalaya"])
    }

    @Test func aSchoolStillAttendedBySomeoneElseIsKeptWhenAChildLeaves() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let aarav = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        try ChildDraft(name: "Diya", schoolName: "Delhi Public School").save(in: context)
        try context.save()

        var draft = ChildDraft(child: aarav)
        draft.schoolName = ""
        try draft.save(editing: aarav, in: context)
        try context.save()

        #expect(aarav.school == nil)
        #expect(try schools(in: context).count == 1)
    }

    @Test func clearingTheSchoolRemovesItWhenNobodyElseAttends() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        try context.save()

        var draft = ChildDraft(child: child)
        draft.schoolName = ""
        try draft.save(editing: child, in: context)
        try context.save()

        #expect(child.school == nil)
        #expect(try schools(in: context).isEmpty)
    }

    @Test func aDraftLoadedFromAChildHasNoChangesUntilEdited() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)

        var draft = ChildDraft(child: child)
        #expect(draft == ChildDraft(child: child))

        draft.name = "Aarav S"
        #expect(draft != ChildDraft(child: child))
    }

    @Test func spacesAloneAreNotAChange() {
        let original = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")

        #expect(!ChildDraft(name: " Aarav ", schoolName: "Delhi Public School  ").hasChanges(since: original))
        #expect(ChildDraft(name: "Aarav", schoolName: "Delhi").hasChanges(since: original))
    }

    @Test func everyNewFieldIsSavedTrimmedAndBlankOnesStayNil() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var draft = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")
        draft.fullName = "  Aarav Sharma "
        draft.classSection = "Class 7-B"
        draft.house = "Blue House"
        draft.studentID = "DPS-2018-8421"
        draft.busRoute = "Route 14 · Morning & drop"
        draft.teacherName = "Mrs. Sunita Kapoor"
        draft.teacherPhone = " 00000 00001 "
        draft.principalName = "Dr. Meera Khanna"
        draft.principalPhone = "00000 00002"

        let child = try draft.save(in: context)
        try context.save()

        #expect(child.fullName == "Aarav Sharma")
        #expect(child.classSection == "Class 7-B")
        #expect(child.house == "Blue House")
        #expect(child.studentID == "DPS-2018-8421")
        #expect(child.busRoute == "Route 14 · Morning & drop")
        #expect(child.teacherName == "Mrs. Sunita Kapoor")
        #expect(child.teacherPhone == "00000 00001")
        #expect(child.school?.principalName == "Dr. Meera Khanna")
        #expect(child.school?.principalPhone == "00000 00002")
        #expect(child.school?.receptionName == nil)
        #expect(child.school?.receptionPhone == nil)
    }

    @Test func aChildWithNoDetailsHasNoneStored() throws {
        let container = try TestStore.makeContainer()
        let child = try ChildDraft(name: "Aarav").save(in: container.mainContext)

        #expect(child.fullName == nil)
        #expect(child.classSection == nil)
        #expect(child.teacherPhone == nil)
        #expect(child.busRoute == nil)
    }

    @Test func schoolContactsAreIgnoredWhenThereIsNoSchool() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var draft = ChildDraft(name: "Aarav")
        draft.principalName = "Dr. Meera Khanna"

        let child = try draft.save(in: context)
        try context.save()

        #expect(child.school == nil)
        #expect(try context.fetchCount(FetchDescriptor<School>()) == 0)
    }

    @Test func editingTheSameSchoolCanClearItsContacts() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var draft = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")
        draft.principalName = "Dr. Meera Khanna"
        let child = try draft.save(in: context)
        try context.save()

        var edit = ChildDraft(child: child)
        edit.principalName = ""
        try edit.save(editing: child, in: context)

        #expect(child.school?.principalName == nil)
    }

    @Test func movingToAKnownSchoolKeepsItsContactsUnlessSomeAreTyped() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var diya = ChildDraft(name: "Diya", schoolName: "Delhi Public School")
        diya.principalName = "Dr. Meera Khanna"
        try diya.save(in: context)
        let aarav = try ChildDraft(name: "Aarav", schoolName: "Kendriya Vidyalaya").save(in: context)
        try context.save()

        var move = ChildDraft(child: aarav)
        move.schoolName = "Delhi Public School"
        try move.save(editing: aarav, in: context)
        #expect(aarav.school?.principalName == "Dr. Meera Khanna")

        var typed = ChildDraft(child: aarav)
        typed.principalName = "Dr. R. Nair"
        try typed.save(editing: aarav, in: context)
        #expect(aarav.school?.principalName == "Dr. R. Nair")
    }

    @Test func loadingAChildIntoADraftRestoresEveryField() throws {
        let container = try TestStore.makeContainer()
        var draft = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")
        draft.fullName = "Aarav Sharma"
        draft.teacherPhone = "00000 00001"
        draft.receptionName = "Riya Sen"
        let child = try draft.save(in: container.mainContext)

        let loaded = ChildDraft(child: child)

        #expect(!loaded.hasChanges(since: draft))
        #expect(loaded.fullName == "Aarav Sharma")
        #expect(loaded.teacherPhone == "00000 00001")
        #expect(loaded.receptionName == "Riya Sen")
        #expect(loaded.schoolName == "Delhi Public School")
    }

    @Test func movingToAnotherKnownSchoolNeverOverwritesItsContactsWithTheOldOnes() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var diya = ChildDraft(name: "Diya", schoolName: "Kendriya Vidyalaya")
        diya.principalName = "Dr. R. Nair"
        try diya.save(in: context)
        var aarav = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")
        aarav.principalName = "Dr. Meera Khanna"
        aarav.receptionPhone = "00000 00003"
        let child = try aarav.save(in: context)
        try context.save()

        var move = ChildDraft(child: child)
        move.schoolName = "Kendriya Vidyalaya"
        try move.save(editing: child, in: context)
        try context.save()

        #expect(child.school?.name == "Kendriya Vidyalaya")
        #expect(child.school?.principalName == "Dr. R. Nair")
        #expect(child.school?.receptionPhone == nil)
    }

    @Test func movingToANewSchoolDoesNotCarryTheOldSchoolsContacts() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var aarav = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")
        aarav.principalName = "Dr. Meera Khanna"
        let child = try aarav.save(in: context)
        try context.save()

        var move = ChildDraft(child: child)
        move.schoolName = "Modern School"
        try move.save(editing: child, in: context)
        try context.save()

        #expect(child.school?.name == "Modern School")
        #expect(child.school?.principalName == nil)
    }

    @Test func contactsTypedWhileMovingSchoolAreSavedOnTheNewSchool() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        var aarav = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")
        aarav.principalName = "Dr. Meera Khanna"
        let child = try aarav.save(in: context)
        try context.save()

        var move = ChildDraft(child: child)
        move.schoolName = "Modern School"
        move.principalName = "Mr. A. Rao"
        try move.save(editing: child, in: context)

        #expect(child.school?.principalName == "Mr. A. Rao")
    }

    @Test func eachNewFieldCountsAsAChange() {
        let original = ChildDraft(name: "Aarav", schoolName: "Delhi Public School")

        var changed = original
        changed.busRoute = "Route 14"
        #expect(changed.hasChanges(since: original))

        changed = original
        changed.receptionPhone = "00000 00003"
        #expect(changed.hasChanges(since: original))
    }

    @Test func deletingAChildDeletesTheirItemsAndCountsThemFirst() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        context.insert(ParentTask(title: "Fee", child: child))
        context.insert(CalendarEvent(title: "Sports Day", child: child))
        try context.insert(Suggestion(title: "Notice", createdAt: TestStore.noon(day: 10), child: child))
        context.insert(ParentTask(title: "Someone else's task"))
        try context.save()
        #expect(child.dependentItemCount == 3)

        child.delete(from: context)
        try context.save()

        #expect(try context.fetchCount(FetchDescriptor<Child>()) == 0)
        #expect(try context.fetch(FetchDescriptor<ParentTask>()).map(\.title) == ["Someone else's task"])
        #expect(try context.fetchCount(FetchDescriptor<CalendarEvent>()) == 0)
        #expect(try context.fetchCount(FetchDescriptor<Suggestion>()) == 0)
    }

    @Test func deletingAChildKeepsASchoolThatAnotherChildAttends() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let aarav = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        try ChildDraft(name: "Diya", schoolName: "Delhi Public School").save(in: context)
        try context.save()

        aarav.delete(from: context)
        try context.save()

        #expect(try schools(in: context).count == 1)
    }

    @Test func deletingTheLastChildAtASchoolRemovesTheSchool() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = try ChildDraft(name: "Aarav", schoolName: "Delhi Public School").save(in: context)
        try context.save()

        child.delete(from: context)
        try context.save()

        #expect(try schools(in: context).isEmpty)
    }
}

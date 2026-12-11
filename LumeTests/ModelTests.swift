import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct ModelTests {
    @Test func newTaskAndEventHaveNoInventedDates() {
        let task = ParentTask(title: "Consent form")
        let event = CalendarEvent(title: "Annual Day")

        #expect(task.dueDate == nil)
        #expect(task.completedAt == nil)
        #expect(task.amountPaise == nil)
        #expect(event.startDate == nil)
    }

    @Test func taskAndEventSnapshotTheirSourceTitle() throws {
        let circular = try Communication(title: "Annual Day circular", kind: .pdf, receivedAt: TestStore.noon(day: 10))

        let task = ParentTask(title: "Consent form", source: circular)
        let event = CalendarEvent(title: "Annual Day", source: circular)

        #expect(task.sourceTitle == "Annual Day circular")
        #expect(event.sourceTitle == "Annual Day circular")
        #expect(ParentTask(title: "Manual entry").sourceTitle == nil)
    }

    @Test func deletingTheSourceKeepsItemsAndTheirTitleSnapshot() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let circular = try Communication(title: "Annual Day circular", kind: .pdf, receivedAt: TestStore.noon(day: 10))
        let task = ParentTask(title: "Consent form", source: circular)
        let event = CalendarEvent(title: "Annual Day", source: circular)
        context.insert(circular)
        context.insert(task)
        context.insert(event)
        try context.save()

        context.delete(circular)
        try context.save()

        try #expect(context.fetchCount(FetchDescriptor<ParentTask>()) == 1)
        try #expect(context.fetchCount(FetchDescriptor<CalendarEvent>()) == 1)
        #expect(task.source == nil)
        #expect(event.source == nil)
        #expect(task.sourceTitle == "Annual Day circular")
        #expect(event.sourceTitle == "Annual Day circular")
    }

    @Test func deletingAChildDeletesTheirTasksAndEvents() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = Child(name: "Diya")
        context.insert(child)
        context.insert(ParentTask(title: "Annual school fee", child: child))
        context.insert(CalendarEvent(title: "Sports Day", child: child))
        context.insert(ParentTask(title: "Unassigned task"))
        try context.save()

        context.delete(child)
        try context.save()

        let remaining = try context.fetch(FetchDescriptor<ParentTask>())
        #expect(remaining.map(\.title) == ["Unassigned task"])
        try #expect(context.fetchCount(FetchDescriptor<CalendarEvent>()) == 0)
    }

    @Test func deletingACategoryKeepsItsItemsUncategorised() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let category = Lume.Category(name: "Music", symbolName: "music.note", colorKey: .aqua, sortOrder: 4)
        let task = ParentTask(title: "Bring recorder", category: category)
        let event = CalendarEvent(title: "Recital", category: category)
        context.insert(category)
        context.insert(task)
        context.insert(event)
        try context.save()

        context.delete(category)
        try context.save()

        try #expect(context.fetchCount(FetchDescriptor<ParentTask>()) == 1)
        try #expect(context.fetchCount(FetchDescriptor<CalendarEvent>()) == 1)
        #expect(task.category == nil)
        #expect(event.category == nil)
    }

    @Test func deletingASchoolKeepsItsChildren() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let school = School(name: "Kendriya Vidyalaya")
        let child = Child(name: "Diya", school: school)
        context.insert(child)
        try context.save()

        context.delete(school)
        try context.save()

        try #expect(context.fetchCount(FetchDescriptor<Child>()) == 1)
        #expect(child.school == nil)
    }

    @Test func relationshipsAreVisibleFromBothSides() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let child = Child(name: "Aarav")
        let category = Lume.Category(name: "Forms", symbolName: "doc.text", colorKey: .lavender, sortOrder: 0)
        let task = ParentTask(title: "Consent form", category: category, child: child)
        context.insert(task)
        try context.save()

        #expect(child.tasks.map(\.title) == ["Consent form"])
        #expect(category.tasks.map(\.title) == ["Consent form"])
    }
}

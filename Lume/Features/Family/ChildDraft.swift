import Foundation
import SwiftData

/// The editable values of a child and their school. The add and edit forms both work on one of these.
struct ChildDraft: Equatable {
    var name = ""
    var fullName = ""
    var classSection = ""
    var house = ""
    var studentID = ""
    var busRoute = ""
    var teacherName = ""
    var teacherPhone = ""
    var schoolName = ""
    var principalName = ""
    var principalPhone = ""
    var receptionName = ""
    var receptionPhone = ""
    /// The contacts the form was opened with. Only contacts that differ from these were typed by the parent.
    private var loadedContacts = Array(repeating: "", count: 4)

    init(name: String = "", schoolName: String = "") {
        self.name = name
        self.schoolName = schoolName
    }

    init(child: Child) {
        name = child.name
        fullName = child.fullName ?? ""
        classSection = child.classSection ?? ""
        house = child.house ?? ""
        studentID = child.studentID ?? ""
        busRoute = child.busRoute ?? ""
        teacherName = child.teacherName ?? ""
        teacherPhone = child.teacherPhone ?? ""
        schoolName = child.school?.name ?? ""
        principalName = child.school?.principalName ?? ""
        principalPhone = child.school?.principalPhone ?? ""
        receptionName = child.school?.receptionName ?? ""
        receptionPhone = child.school?.receptionPhone ?? ""
        loadedContacts = contacts
    }

    var canSave: Bool {
        !Self.trimmed(name).isEmpty
    }

    /// School contacts belong to a school, so the form only asks for them once a school is named.
    var hasSchool: Bool {
        !Self.trimmed(schoolName).isEmpty
    }

    private var contacts: [String] {
        [
            Self.trimmed(principalName), Self.trimmed(principalPhone),
            Self.trimmed(receptionName), Self.trimmed(receptionPhone),
        ]
    }

    /// Editing a child pre-fills their school's contacts, so only a change counts as typing.
    private var hasTypedContacts: Bool {
        contacts != loadedContacts
    }

    private var values: [String] {
        [
            Self.trimmed(name), Self.trimmed(fullName), Self.trimmed(classSection), Self.trimmed(house),
            Self.trimmed(studentID), Self.trimmed(busRoute), Self.trimmed(teacherName), Self.trimmed(teacherPhone),
            Self.trimmed(schoolName), Self.trimmed(principalName), Self.trimmed(principalPhone),
            Self.trimmed(receptionName), Self.trimmed(receptionPhone),
        ]
    }

    /// Whether the parent changed anything. Spaces around a value don't count.
    func hasChanges(since original: ChildDraft) -> Bool {
        values != original.values
    }

    /// Creates the child, or updates `child` when editing. Blank fields become "not added".
    @discardableResult
    func save(editing child: Child? = nil, in context: ModelContext) throws -> Child {
        let target = child ?? Child(name: Self.trimmed(name))
        if child == nil {
            context.insert(target)
        }
        target.name = Self.trimmed(name)
        target.fullName = Self.clean(fullName)
        target.classSection = Self.clean(classSection)
        target.house = Self.clean(house)
        target.studentID = Self.clean(studentID)
        target.busRoute = Self.clean(busRoute)
        target.teacherName = Self.clean(teacherName)
        target.teacherPhone = Self.clean(teacherPhone)
        let previous = target.school
        target.school = try school(replacing: previous, in: context)
        if let previous, previous !== target.school, previous.children.allSatisfy({ $0 === target }) {
            context.delete(previous)
        }
        return target
    }

    /// The school with this name (ignoring case), so two children at one school share it.
    /// The casing it was first saved with wins; retyping it in another case changes nothing.
    private func school(replacing previous: School?, in context: ModelContext) throws -> School? {
        guard hasSchool else { return nil }
        let name = Self.trimmed(schoolName)
        let existing = try context.fetch(FetchDescriptor<School>())
            .first { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }
        guard let existing else {
            let school = School(name: name)
            context.insert(school)
            if hasTypedContacts {
                applyContacts(to: school)
            }
            return school
        }
        // Editing the same school can clear its contacts. Moving to a different one keeps that school's
        // contacts unless the parent typed new ones, so the old school's pre-filled values never leak across.
        if existing === previous || hasTypedContacts {
            applyContacts(to: existing)
        }
        return existing
    }

    private func applyContacts(to school: School) {
        school.principalName = Self.clean(principalName)
        school.principalPhone = Self.clean(principalPhone)
        school.receptionName = Self.clean(receptionName)
        school.receptionPhone = Self.clean(receptionPhone)
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func clean(_ text: String) -> String? {
        let value = trimmed(text)
        return value.isEmpty ? nil : value
    }
}

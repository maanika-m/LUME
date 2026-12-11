#if DEBUG
    import Foundation
    import SwiftData
    import UIKit

    /// In-memory sample family for previews. Dates are relative to today so "Tomorrow" is never empty.
    enum PreviewData {
        static let parentName = "Keshav"

        static let container: ModelContainer = {
            do {
                let container = try ModelContainer(
                    for: Schema(LumeSchema.models),
                    configurations: ModelConfiguration(isStoredInMemoryOnly: true)
                )
                insertSampleFamily(into: container.mainContext)
                try container.mainContext.save()
                return container
            } catch {
                fatalError("PreviewData container failed: \(error)")
            }
        }()

        private static func insertSampleFamily(into context: ModelContext) {
            let categories = Category.makeDefaults()
            categories.forEach(context.insert)

            let aarav = Child(name: "Aarav", school: delhiPublicSchool())
            aarav.fullName = "Aarav Sharma"
            aarav.classSection = "Class 7-B"
            aarav.house = "Blue House"
            aarav.studentID = "DPS-2018-8421"
            aarav.teacherName = "Mrs. Sunita Kapoor"
            aarav.teacherPhone = "00000 00001"
            aarav.busRoute = "Route 14 · Morning & drop"
            let diya = Child(name: "Diya", school: School(name: "Kendriya Vidyalaya, Andrews Ganj"))
            [aarav, diya].forEach(context.insert)

            let feeDeadline = day(1).formatted(date: .long, time: .omitted)
            let feeCircular = Communication(
                title: "Fee circular 2026-27",
                kind: .pdf,
                rawText: "Annual school fee of ₹8,500 is payable by \(feeDeadline).",
                receivedAt: day(-2, hour: 16)
            )
            let sportsCircular = Communication(
                title: "Sports Day circular",
                kind: .image,
                receivedAt: day(-3, hour: 11)
            )

            let payments = paymentTasks(aarav: aarav, diya: diya, source: feeCircular)
            payments.forEach { $0.category = categories[0] }
            let events = events(aarav: aarav, diya: diya, sportsCircular: sportsCircular)
            events.forEach { $0.category = categories[1] }
            let forms = formTasks(for: aarav)
            forms.forEach { $0.category = categories[2] }
            let prepare = prepareTasks(aarav: aarav, diya: diya, sportsCircular: sportsCircular)
            prepare.forEach { $0.category = categories[3] }

            (payments + forms + prepare).forEach(context.insert)
            events.forEach(context.insert)
            reviewQueue(aarav: aarav, diya: diya, categories: categories).forEach(context.insert)
        }

        /// Three items waiting in the Inbox, as in Figma: Prepare (newest), Payments, Events.
        private static func reviewQueue(aarav: Child, diya: Child, categories: [Category]) -> [Suggestion] {
            let outfit = Communication(
                title: "Class 2A WhatsApp group",
                kind: .text,
                rawText: "Children should come in a red outfit for the colour day activity.",
                receivedAt: day(0, hour: 8)
            )
            let reminder = Communication(
                title: "Fee reminder",
                kind: .pdf,
                receivedAt: day(-1, hour: 10),
                attachmentData: samplePDF(text: "Annual school fee reminder. Please pay at the school office."),
                attachmentName: "Fee reminder.pdf"
            )
            let meeting = Communication(
                title: "Class 4B WhatsApp group",
                kind: .text,
                rawText: "Parent–teacher meeting is scheduled. Please confirm your slot with the class teacher.",
                receivedAt: day(-1, hour: 9)
            )
            return [
                Suggestion(
                    title: "Bring a red outfit for school activity",
                    createdAt: outfit.receivedAt,
                    category: categories[3],
                    child: diya,
                    source: outfit
                ),
                Suggestion(
                    title: "Annual school fee reminder",
                    date: day(5),
                    amountPaise: 850_000,
                    createdAt: reminder.receivedAt,
                    category: categories[0],
                    child: aarav,
                    source: reminder
                ),
                Suggestion(
                    kind: .event,
                    title: "Parent–teacher meeting scheduled",
                    createdAt: meeting.receivedAt,
                    category: categories[1],
                    child: aarav,
                    source: meeting
                ),
            ]
        }

        /// Figma's placeholder contacts for Aarav's school.
        private static func delhiPublicSchool() -> School {
            let school = School(name: "Delhi Public School, R.K. Puram")
            school.principalName = "Dr. Meera Khanna"
            school.principalPhone = "00000 00002"
            school.receptionName = "Riya Sen"
            school.receptionPhone = "00000 00003"
            return school
        }

        private static func paymentTasks(aarav: Child, diya: Child, source: Communication) -> [ParentTask] {
            [
                ParentTask(
                    title: "Annual school fee",
                    detail: "School fee payment",
                    dueDate: day(1),
                    amountPaise: 850_000,
                    child: diya,
                    source: source
                ),
                ParentTask(
                    title: "Bus fee, second term",
                    detail: "Transport fee",
                    dueDate: day(7),
                    amountPaise: 320_000,
                    child: aarav,
                    source: Communication(title: "Transport fee notice", kind: .image, receivedAt: day(-4, hour: 10))
                ),
            ]
        }

        private static func events(aarav: Child, diya: Child, sportsCircular: Communication) -> [CalendarEvent] {
            let meetingMessage = Communication(
                title: "Class 4B WhatsApp group",
                kind: .text,
                rawText: "PTM tomorrow at 9:00 AM in the classroom. Both parents are welcome.",
                receivedAt: day(-1, hour: 18)
            )
            return [
                CalendarEvent(
                    title: "Parent–Teacher Meeting",
                    detail: "School meeting",
                    startDate: day(1, hour: 9),
                    child: diya,
                    source: meetingMessage
                ),
                CalendarEvent(
                    title: "Sports Day",
                    detail: "Sports ground",
                    startDate: day(1, hour: 10),
                    child: aarav,
                    source: sportsCircular
                ),
            ]
        }

        /// The second task has no due date: the circular gave none, so it stays unknown.
        private static func formTasks(for child: Child) -> [ParentTask] {
            let tripCircular = Communication(
                title: "Science Centre field trip",
                kind: .pdf,
                receivedAt: day(-1, hour: 9)
            )
            return [
                ParentTask(
                    title: "Field trip consent form",
                    detail: "Sign and return to class teacher",
                    dueDate: day(1),
                    child: child,
                    source: tripCircular
                ),
                ParentTask(
                    title: "Passport photos for ID card",
                    detail: "Two photos",
                    child: child,
                    source: tripCircular
                ),
            ]
        }

        /// The second task has no source: it stands in for a manual entry.
        private static func prepareTasks(aarav: Child, diya: Child, sportsCircular: Communication) -> [ParentTask] {
            [
                ParentTask(
                    title: "White sports uniform",
                    detail: "Sports Day",
                    dueDate: day(1),
                    child: aarav,
                    source: sportsCircular
                ),
                ParentTask(
                    title: "Chart paper and crayons",
                    detail: "Art class",
                    dueDate: day(1),
                    child: diya
                ),
            ]
        }

        /// A one-page PDF, so the sample notice has a real attachment to open in Quick Look.
        private static func samplePDF(text: String) -> Data {
            let page = CGRect(x: 0, y: 0, width: 595, height: 842)
            return UIGraphicsPDFRenderer(bounds: page).pdfData { context in
                context.beginPage()
                text.draw(in: page.insetBy(dx: 48, dy: 48), withAttributes: [.font: UIFont.systemFont(ofSize: 18)])
            }
        }

        /// A time `offset` days from today. The fallbacks only apply to invalid calendar input.
        private static func day(_ offset: Int, hour: Int = 0) -> Date {
            let calendar = Calendar.current
            let start = calendar.startOfDay(for: .now)
            let shifted = calendar.date(byAdding: .day, value: offset, to: start) ?? start
            return calendar.date(byAdding: .hour, value: hour, to: shifted) ?? shifted
        }
    }
#endif

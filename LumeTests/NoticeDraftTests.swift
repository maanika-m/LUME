import Foundation
@testable import Lume
import SwiftData
import Testing

@MainActor
struct NoticeDraftTests {
    @Test func titleIsSuggestedFromTheFirstLineOfPastedText() {
        let draft = NoticeDraft(text: "\n  PTM on Saturday\nPlease come by 9 AM.")

        #expect(draft.suggestedTitle == "PTM on Saturday")
        #expect(draft.resolvedTitle == "PTM on Saturday")
        #expect(draft.canSave)
    }

    @Test func aLongFirstLineIsCutToSixtyCharacters() {
        let draft = NoticeDraft(text: String(repeating: "a", count: 200))

        #expect(draft.suggestedTitle.count == 60)
    }

    @Test func typedTitleWinsOverTheSuggestion() {
        let draft = NoticeDraft(text: "PTM on Saturday", title: "  Parent meeting ")

        #expect(draft.resolvedTitle == "Parent meeting")
    }

    @Test func pdfTitleIsSuggestedFromItsFileName() {
        let attachment = NoticeAttachment(kind: .pdf, data: Data([1]), name: "Fee circular 2026.pdf")
        let draft = NoticeDraft(attachment: attachment)

        #expect(draft.suggestedTitle == "Fee circular 2026")
        #expect(draft.canSave)
    }

    @Test func photoNeedsATypedTitle() {
        let attachment = NoticeAttachment(kind: .image, data: Data([1]), name: nil)
        var draft = NoticeDraft(attachment: attachment)
        #expect(!draft.canSave)

        draft.title = "Sports Day notice"
        #expect(draft.canSave)
    }

    @Test func pastingTextCountsAsAChange() {
        let original = NoticeDraft()
        var draft = original
        #expect(!draft.hasChanges(since: original))

        draft.text = "PTM on Saturday"
        #expect(draft.hasChanges(since: original))
    }

    @Test func emptyTextCannotBeSaved() {
        #expect(!NoticeDraft(text: "  \n ", title: "Something").canSave)
    }

    @Test func savingPastedTextStoresTheNoticeAndQueuesOneItemForReview() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let now = try TestStore.noon(day: 11)
        let child = Child(name: "Aarav")
        context.insert(child)

        let notice = NoticeDraft(text: "PTM on Saturday\nPlease come by 9 AM.", child: child).save(
            in: context,
            now: now
        )
        try context.save()

        #expect(notice.kind == .text)
        #expect(notice.rawText == "PTM on Saturday\nPlease come by 9 AM.")
        #expect(notice.receivedAt == now)
        let suggestions = try context.fetch(FetchDescriptor<Suggestion>())
        let suggestion = try #require(suggestions.first)
        #expect(suggestions.count == 1)
        #expect(suggestion.status == .suggested)
        #expect(suggestion.title == "PTM on Saturday")
        #expect(suggestion.source === notice)
        #expect(suggestion.child === child)
        try #expect(context.fetchCount(FetchDescriptor<ParentTask>()) == 0)
        try #expect(context.fetchCount(FetchDescriptor<CalendarEvent>()) == 0)
    }

    @Test func nothingIsReadOutOfTheNotice() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext

        try NoticeDraft(text: "Fee of ₹8,500 due on 15 November").save(in: context, now: TestStore.noon(day: 11))

        let suggestion = try #require(try context.fetch(FetchDescriptor<Suggestion>()).first)
        #expect(suggestion.date == nil)
        #expect(suggestion.amountPaise == nil)
        #expect(suggestion.child == nil)
        #expect(suggestion.category == nil)
    }

    @Test func savingAnAttachmentStoresItUnprocessed() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let data = Data([0x25, 0x50, 0x44, 0x46])
        let attachment = NoticeAttachment(kind: .pdf, data: data, name: "Fee circular.pdf")

        let notice = try NoticeDraft(attachment: attachment).save(in: context, now: TestStore.noon(day: 11))
        try context.save()

        #expect(notice.kind == .pdf)
        #expect(notice.attachmentData == data)
        #expect(notice.attachmentName == "Fee circular.pdf")
        #expect(notice.rawText == nil)
        #expect(notice.title == "Fee circular")
    }

    @Test func deletingANoticeDeletesItsPendingReviewItems() throws {
        let container = try TestStore.makeContainer()
        let context = container.mainContext
        let notice = try NoticeDraft(text: "PTM on Saturday").save(in: context, now: TestStore.noon(day: 11))
        try context.save()

        context.delete(notice)
        try context.save()

        try #expect(context.fetchCount(FetchDescriptor<Suggestion>()) == 0)
    }
}

import Foundation
@testable import Lume
import SwiftData
import Testing
import UIKit

/// Serialized: these tests share the temporary preview folder.
@MainActor
@Suite(.serialized)
struct CommunicationPreviewTests {
    @Test func textNoticeHasNothingToPreview() throws {
        let notice = try Communication(
            title: "PTM",
            kind: .text,
            rawText: "PTM on Saturday",
            receivedAt: TestStore.noon(day: 10)
        )

        #expect(try notice.writePreviewFile() == nil)
    }

    @Test func pdfIsWrittenUnchangedUnderItsOwnName() throws {
        let data = Data([0x25, 0x50, 0x44, 0x46])
        let notice = try Communication(
            title: "Fee circular",
            kind: .pdf,
            receivedAt: TestStore.noon(day: 10),
            attachmentData: data,
            attachmentName: "Fee circular.pdf"
        )

        let url = try #require(try notice.writePreviewFile())

        #expect(url.lastPathComponent == "Fee circular.pdf")
        #expect(try Data(contentsOf: url) == data)
        try Communication.removePreviewFiles()
    }

    @Test func photoWithoutANameGetsTheExtensionOfItsFormat() throws {
        let png = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).pngData { context in
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 2))
        }
        let notice = try Communication(
            title: "Photo",
            kind: .image,
            receivedAt: TestStore.noon(day: 10),
            attachmentData: png
        )

        let url = try #require(try notice.writePreviewFile())

        #expect(url.lastPathComponent == "Photo.png")
        try Communication.removePreviewFiles()
    }

    @Test func removingPreviewFilesLeavesNoCopyBehind() throws {
        let notice = try Communication(
            title: "Fee circular",
            kind: .pdf,
            receivedAt: TestStore.noon(day: 10),
            attachmentData: Data([1]),
            attachmentName: "Fee circular.pdf"
        )
        let url = try #require(try notice.writePreviewFile())

        try Communication.removePreviewFiles()

        #expect(!FileManager.default.fileExists(atPath: url.path))
        try Communication.removePreviewFiles()
    }
}

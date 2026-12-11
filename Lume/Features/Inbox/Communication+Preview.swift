import Foundation
import ImageIO
import UniformTypeIdentifiers

extension Communication {
    private static let previewFolder = FileManager.default.temporaryDirectory.appending(path: "NoticePreview")

    /// Writes the stored image or PDF to a temporary file for Quick Look. `nil` for a text notice.
    /// Call `removePreviewFiles()` when the preview closes, so no copy is left behind.
    func writePreviewFile() throws -> URL? {
        guard let attachmentData else { return nil }
        try FileManager.default.createDirectory(at: Self.previewFolder, withIntermediateDirectories: true)
        let url = Self.previewFolder.appending(path: attachmentName ?? photoFileName(for: attachmentData))
        try attachmentData.write(to: url, options: [.atomic, .completeFileProtection])
        return url
    }

    static func removePreviewFiles() throws {
        guard FileManager.default.fileExists(atPath: previewFolder.path) else { return }
        try FileManager.default.removeItem(at: previewFolder)
    }

    /// A picked photo has no file name, and Quick Look needs the right extension to open it.
    private func photoFileName(for data: Data) -> String {
        let type = CGImageSourceCreateWithData(data as CFData, nil)
            .flatMap(CGImageSourceGetType)
            .flatMap { UTType($0 as String) }
        return "Photo.\(type?.preferredFilenameExtension ?? "jpg")"
    }
}

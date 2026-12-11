import os
import PhotosUI
import SwiftData
import SwiftUI
import UniformTypeIdentifiers

/// The global Add sheet: choose how to add something, then fill it in.
struct AddToLumeSheet: View {
    private static let closeButtonSize: CGFloat = 44

    @State private var path: [AddRoute] = []
    @State private var photoItem: PhotosPickerItem?
    @State private var isImportingPDF = false
    @State private var importFailed = false
    let onDone: () -> Void

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.rowInset) {
                    header
                    options
                }
                .padding(.horizontal, Spacing.screenInset)
                .padding(.vertical, Spacing.cardInset)
            }
            .background(Color.lumeBackground)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AddRoute.self, destination: destination)
            .fileImporter(isPresented: $isImportingPDF, allowedContentTypes: [.pdf], onCompletion: importPDF)
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task { await importPhoto(item) }
            }
            .alert("Couldn't open that file. Please try another.", isPresented: $importFailed) {}
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("Add to Lume")
                    .font(.lumeCaptureHeading)
                    .foregroundStyle(Color.lumeTextPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text("Quickly capture notices, tasks, fees, or events.")
                    .font(.lumeBody)
                    .foregroundStyle(Color.lumeTextSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onDone) {
                Image(systemName: "xmark")
                    .foregroundStyle(Color.lumeTextSecondary)
                    .padding(Spacing.gap)
                    .frame(minWidth: Self.closeButtonSize, minHeight: Self.closeButtonSize)
                    .background(Color.lumeCaptureCloseSurface, in: .circle)
            }
            .accessibilityLabel("Close")
        }
    }

    private var options: some View {
        VStack(spacing: 0) {
            Button { path.append(.manual) } label: {
                AddOptionRow(
                    systemImage: "square.and.pencil",
                    title: "Add manually",
                    subtitle: "Create a custom school task or event"
                )
            }
            PhotosPicker(selection: $photoItem, matching: .images) {
                AddOptionRow(
                    systemImage: "photo.on.rectangle",
                    title: "Choose photo or screenshot",
                    subtitle: "Import a school message or notice image"
                )
            }
            Button { isImportingPDF = true } label: {
                AddOptionRow(
                    systemImage: "text.document",
                    title: "Import PDF circular",
                    subtitle: "Add a school circular or fee document"
                )
            }
            Button { path.append(.pasteText) } label: {
                AddOptionRow(
                    systemImage: "text.alignleft",
                    title: "Paste message text",
                    subtitle: "Paste text from a school message or group",
                    showsSeparator: false
                )
            }
        }
        .buttonStyle(.plain)
        .background(Color.lumeFamilySurface, in: .rect(cornerRadius: Radius.group))
    }

    @ViewBuilder
    private func destination(for route: AddRoute) -> some View {
        switch route {
        case .manual:
            ManualEntryView(onDone: onDone)
        case .pasteText:
            NoticeEntryView(attachment: nil, onDone: onDone)
        case let .attachment(attachment):
            NoticeEntryView(attachment: attachment, onDone: onDone)
        }
    }

    private func importPhoto(_ item: PhotosPickerItem) async {
        defer { photoItem = nil }
        do {
            guard let data = try await item.loadTransferable(type: Data.self) else {
                importFailed = true
                return
            }
            open(NoticeAttachment(kind: .image, data: data, name: nil))
        } catch {
            importFailed = true
            Logger.persistence.error("Photo import failed: \(Logger.code(of: error), privacy: .public)")
        }
    }

    private func importPDF(_ result: Result<URL, any Error>) {
        Task {
            do {
                let url = try result.get()
                let data = try await Self.read(url)
                open(NoticeAttachment(kind: .pdf, data: data, name: url.lastPathComponent))
            } catch {
                importFailed = true
                Logger.persistence.error("PDF import failed: \(Logger.code(of: error), privacy: .public)")
            }
        }
    }

    /// Opens the notice form, unless the parent has already moved on to another form while the file loaded.
    private func open(_ attachment: NoticeAttachment) {
        guard path.isEmpty else { return }
        path.append(.attachment(attachment))
    }

    /// Reads off the main actor: a large or still-downloading file must not freeze the sheet.
    @concurrent
    private static func read(_ url: URL) async throws -> Data {
        let hasAccess = url.startAccessingSecurityScopedResource()
        defer {
            if hasAccess {
                url.stopAccessingSecurityScopedResource()
            }
        }
        return try Data(contentsOf: url)
    }
}

#if DEBUG
    #Preview("Light") {
        AddToLumeSheet {}
            .modelContainer(PreviewData.container)
    }

    #Preview("Dark") {
        AddToLumeSheet {}
            .modelContainer(PreviewData.container)
            .preferredColorScheme(.dark)
    }

    #Preview("Large text") {
        AddToLumeSheet {}
            .modelContainer(PreviewData.container)
            .dynamicTypeSize(.accessibility2)
    }
#endif

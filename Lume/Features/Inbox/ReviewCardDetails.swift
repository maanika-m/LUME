import os
import QuickLook
import SwiftUI

/// The expanded part of a review card: what is known so far, and the original notice.
struct ReviewCardDetails: View {
    let suggestion: Suggestion
    @State private var previewURL: URL?
    @State private var previewFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            field("Type", value: suggestion.kind == .task ? String(localized: "Task") : String(localized: "Event"))
            field("Child", value: suggestion.child?.name ?? String(localized: "Not chosen"))
            field(suggestion.kind == .task ? "Due date" : "Date", value: dateText)
            if let amountText {
                field("Amount", value: amountText)
            }
            if let detail = suggestion.detail {
                field("Details", value: detail)
            }
            if let source = suggestion.source {
                original(of: source)
            }
        }
        .quickLookPreview($previewURL)
        .onChange(of: previewURL) { _, url in
            if url == nil {
                removePreviewFiles()
            }
        }
        .alert("Couldn't open the original. Please try again.", isPresented: $previewFailed) {}
    }

    /// The pasted text as it was, or a button that opens the stored photo or PDF in Quick Look.
    @ViewBuilder
    private func original(of source: Communication) -> some View {
        if let text = source.rawText {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("Original notice")
                    .font(.lumeDetail)
                    .opacity(Opacity.secondaryOnCategory)
                Text(text)
                    .font(.lumeDetail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.gap)
                    .background(Color.lumeRowSurface, in: .rect(cornerRadius: Radius.row))
                    .overlay {
                        RoundedRectangle(cornerRadius: Radius.row)
                            .strokeBorder(Color.lumeTextOnCategory.opacity(Opacity.avatarSurface))
                    }
            }
            .accessibilityElement(children: .combine)
        } else if source.attachmentData != nil {
            Button {
                openOriginal(of: source)
            } label: {
                Label(
                    source.attachmentName ?? String(localized: "View original photo"),
                    systemImage: source.kind == .pdf ? "text.document" : "photo"
                )
            }
            .buttonStyle(ReviewActionButtonStyle(kind: .secondary))
            .accessibilityHint("Opens the original notice")
        }
    }

    private func openOriginal(of source: Communication) {
        do {
            previewURL = try source.writePreviewFile()
        } catch {
            previewFailed = true
            Logger.persistence.error("Opening the original failed: \(Logger.code(of: error), privacy: .public)")
        }
    }

    private func removePreviewFiles() {
        do {
            try Communication.removePreviewFiles()
        } catch {
            Logger.persistence.error("Removing the preview copy failed: \(Logger.code(of: error), privacy: .public)")
        }
    }

    private func field(_ label: LocalizedStringKey, value: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(label)
                .font(.lumeDetail)
                .opacity(Opacity.secondaryOnCategory)
            Text(value)
                .font(.lumeTask)
        }
        .accessibilityElement(children: .combine)
    }

    /// Unknown dates are shown as unknown, never filled in.
    private var dateText: String {
        guard let date = suggestion.date else { return String(localized: "Not set") }
        let showsTime = suggestion.kind == .event && !suggestion.isAllDay
        return date.formatted(date: .abbreviated, time: showsTime ? .shortened : .omitted)
    }

    private var amountText: String? {
        guard suggestion.kind == .task, let paise = suggestion.amountPaise else { return nil }
        return (Decimal(paise) / 100).formatted(.currency(code: "INR").precision(.fractionLength(0 ... 2)))
    }
}

#Preview {
    ReviewCardDetails(suggestion: Suggestion(
        title: "Annual school fee reminder",
        amountPaise: 850_000,
        createdAt: .now
    ))
    .foregroundStyle(Color.lumeTextOnCategory)
    .padding()
    .background(CategoryColor.lime.fill)
}

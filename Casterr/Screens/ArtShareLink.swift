import SwiftUI

/// A share button whose sheet shows the text and, when there is one, the show's art. Without a link it shares
/// the text alone.
struct ArtShareLink<Label: View>: View {
    let share: (text: String, url: URL?)
    let art: UIImage?
    @ViewBuilder let label: () -> Label

    var body: some View {
        let preview = art.map { SharePreview(share.text, image: Image(uiImage: $0)) }
        if let url = share.url {
            if let preview {
                ShareLink(item: url, message: Text(share.text), preview: preview, label: label)
            } else {
                ShareLink(item: url, message: Text(share.text), preview: SharePreview(share.text), label: label)
            }
        } else if let preview {
            ShareLink(item: share.text, preview: preview, label: label)
        } else {
            ShareLink(item: share.text, preview: SharePreview(share.text), label: label)
        }
    }
}

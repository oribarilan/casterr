import AVKit
import SwiftUI

/// Apple's AirPlay button, with the look of the other round controls in Now Playing. A tap opens the system list of
/// audio devices. The icon is tangerine while audio plays on another device. Apple's button already says "AirPlay" to
/// VoiceOver.
struct AirPlayButton: View {
    var body: some View {
        RoutePicker()
            .frame(width: 52, height: 44)
            .background(.white.opacity(0.14), in: .capsule)
    }
}

private struct RoutePicker: UIViewRepresentable {
    func makeUIView(context: Context) -> AVRoutePickerView {
        let picker = AVRoutePickerView()
        picker.tintColor = .white
        picker.activeTintColor = UIColor(Color.tangerine)
        picker.prioritizesVideoDevices = false
        return picker
    }

    func updateUIView(_ picker: AVRoutePickerView, context: Context) {}
}

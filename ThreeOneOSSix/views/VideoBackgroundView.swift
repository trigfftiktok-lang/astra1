import AVKit
import SwiftUI

/// Full-screen decorative video used behind the ASTRA IOS interface.
/// Playback is muted, loops automatically, and never receives touch events.
struct VideoBackgroundView: View {
    @StateObject private var playback = VideoBackgroundPlayback()

    var body: some View {
        VideoPlayer(player: playback.player)
            .aspectRatio(contentMode: .fill)
            .ignoresSafeArea()
            .allowsHitTesting(false)
            .onAppear { playback.start() }
            .onDisappear { playback.stop() }
            .accessibilityHidden(true)
    }
}

private final class VideoBackgroundPlayback: ObservableObject {
    let player: AVPlayer
    private var endObserver: NSObjectProtocol?

    init() {
        if let url = Bundle.main.url(forResource: "AstraBackground", withExtension: "mp4") {
            player = AVPlayer(url: url)
        } else {
            player = AVPlayer()
        }
        player.isMuted = true
        player.actionAtItemEnd = .none
        endObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player.currentItem,
            queue: .main
        ) { [weak self] _ in
            guard let self else { return }
            self.player.seek(to: .zero)
            self.player.play()
        }
    }

    func start() {
        player.isMuted = true
        player.play()
    }

    func stop() {
        player.pause()
    }

    deinit {
        if let endObserver {
            NotificationCenter.default.removeObserver(endObserver)
        }
    }
}

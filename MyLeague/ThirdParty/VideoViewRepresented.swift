//
//  VideoViewRepresented.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import AVFoundation
import SwiftUI
import UIKit

/// Plays an ability clip once, muted, filling its frame.
///
/// Riot's CDN has every clip as H.264 MP4 next to the WebM, so AVPlayer can
/// play it without VLC.
struct VideoViewRepresented: UIViewRepresentable {
    @Binding var mediaUrl: URL?

    func makeUIView(context: Context) -> PlayerView {
        PlayerView()
    }

    func updateUIView(_ view: PlayerView, context: Context) {
        view.play(mediaUrl)
    }

    static func dismantleUIView(_ view: PlayerView, coordinator: ()) {
        view.stop()
    }

    final class PlayerView: UIView {
        /// Zoomed in 12%, matching the VLC version's `scaleFactor` of 1.12.
        private static let zoom: CGFloat = 1.12

        private let player = AVPlayer()
        private let playerLayer = AVPlayerLayer()
        private var url: URL?

        init() {
            super.init(frame: .zero)
            // Muted clips shouldn't stop music playing in other apps.
            try? AVAudioSession.sharedInstance().setCategory(.ambient)
            player.isMuted = true
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspectFill
            layer.addSublayer(playerLayer)
            clipsToBounds = true
        }

        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            let inset = (1 - Self.zoom) / 2
            playerLayer.frame = bounds.insetBy(dx: bounds.width * inset, dy: bounds.height * inset)
            CATransaction.commit()
        }

        /// Starts `url` from the beginning; does nothing if it's already the current clip.
        func play(_ url: URL?) {
            guard url != self.url else { return }
            self.url = url
            player.replaceCurrentItem(with: url.map { AVPlayerItem(url: $0) })
            player.play()
        }

        func stop() {
            player.pause()
            player.replaceCurrentItem(with: nil)
        }
    }
}

#Preview {
    VideoViewRepresented(mediaUrl: .constant(URL(string: "https://d28xe8vt774jo5.cloudfront.net/champion-abilities/0103/ability_0103_R1.mp4")!))
        .frame(width: 330, height: 220)
}

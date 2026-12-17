import SwiftUI
import WebKit
import AVFoundation
import MediaPlayer

struct StandByWebView: UIViewRepresentable {
    // Update this URL to your deployed standby-music URL (or local LAN IP for dev)
    private let appURL = URL(string: "https://standby-music.vercel.app")!

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.allowsPictureInPictureMediaPlayback = false
        config.userContentController.add(context.coordinator, name: "standbyNative")

        let webView = WKWebView(frame: .zero, configuration: config)
        webView.isOpaque = false
        webView.backgroundColor = .black
        webView.scrollView.backgroundColor = .black
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.load(URLRequest(url: appURL))

        context.coordinator.configureAudioForForeground()
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKScriptMessageHandler {
        private var isPlaying = false
        private var currentTitle = "StandBy Music"
        private var currentArtist = ""

        override init() {
            super.init()
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleEnterBackground),
                name: UIApplication.didEnterBackgroundNotification,
                object: nil
            )
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleEnterForeground),
                name: UIApplication.didBecomeActiveNotification,
                object: nil
            )
        }

        deinit {
            NotificationCenter.default.removeObserver(self)
        }

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "standbyNative",
                  let body = message.body as? [String: Any],
                  let type = body["type"] as? String else { return }

            if type == "wakeLock", let enabled = body["enabled"] as? Bool {
                DispatchQueue.main.async {
                    UIApplication.shared.isIdleTimerDisabled = enabled
                }
            } else if type == "playbackState" {
                let status = body["status"] as? String ?? "unstarted"
                isPlaying = (status == "playing")
                if let track = body["track"] as? [String: Any] {
                    currentTitle = track["title"] as? String ?? "StandBy Music"
                    currentArtist = track["artist"] as? String ?? ""
                }
            }
        }

        func configureAudioForForeground() {
            do {
                try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
                try AVAudioSession.sharedInstance().setActive(true)
            } catch {}
            MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
        }

        @objc private func handleEnterForeground() {
            configureAudioForForeground()
        }

        @objc private func handleEnterBackground() {
            if isPlaying {
                do {
                    try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
                    try AVAudioSession.sharedInstance().setActive(true)
                } catch {}
                MPNowPlayingInfoCenter.default().nowPlayingInfo = [
                    MPMediaItemPropertyTitle: currentTitle,
                    MPMediaItemPropertyArtist: currentArtist,
                    MPNowPlayingInfoPropertyPlaybackRate: 1.0
                ]
            } else {
                configureAudioForForeground()
            }
        }
    }
}

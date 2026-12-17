import SwiftUI

@main
struct StandByApp: App {
    var body: some Scene {
        WindowGroup {
            StandByWebView()
                .ignoresSafeArea()
                .background(Color.black)
                .preferredColorScheme(.dark)
        }
    }
}

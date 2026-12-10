import SwiftUI
import PashmakKit

@main
struct PashmakApp: App {
    @StateObject private var model = AppModel()
    @StateObject private var store = Store()
    @StateObject private var speaker = Speaker()

    init() {
        Analytics.start()
    }

    var body: some Scene {
        WindowGroup {
            entry
                .environmentObject(model)
                .environmentObject(store)
                .environmentObject(speaker)
                .tint(Palette.turquoise)
        }
    }

    @ViewBuilder private var entry: some View {
        #if DEBUG
        if let screen = Demo.screen {
            DemoRoot(screen: screen)
        } else {
            RootView()
        }
        #else
        RootView()
        #endif
    }
}

/// First run: first word → why Persian → plans. Afterwards: the courtyard.
struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @State private var stage: Stage = .firstWord

    enum Stage { case firstWord, why, plans }

    var body: some View {
        Group {
            if model.progress.onboardingDone {
                HomeView()
            } else {
                switch stage {
                case .firstWord:
                    FirstWordView { stage = .why }
                case .why:
                    ReasonView { reason in
                        model.progress.reason = reason
                        stage = .plans
                    }
                case .plans:
                    PaywallView(context: .onboarding) { model.progress.onboardingDone = true }
                }
            }
        }
        .background(Palette.background.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: model.progress.onboardingDone)
        .animation(.easeInOut(duration: 0.25), value: stage)
        .onOpenURL { url in
            if url.host == "nowruz" { model.showNowruz = true }
        }
    }
}

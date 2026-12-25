import SwiftUI
import PashmakKit

@main
struct PashmakApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var model = AppModel()
    @StateObject private var store = Store()
    @StateObject private var speaker = Speaker()

    var body: some Scene {
        WindowGroup {
            entry
                .environmentObject(model)
                .environmentObject(store)
                .environmentObject(speaker)
                .tint(Palette.turquoise)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active { Telemetry.noteActive() }
                    if phase == .active && store.phase != .loading && store.phase != .purchasing {
                        Task { await store.refresh() }
                    }
                }
                .onAppear { Telemetry.noteActive() }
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

/// First run: first word → reason → courtyard. Show the offer at the first locked lesson.
struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @State private var stage: Stage?

    enum Stage { case firstWord, why }

    var body: some View {
        Group {
            if model.progress.onboardingDone {
                HomeView()
            } else {
                if model.progress.reason != nil {
                    // Upgrade from the old offer stage, including a force quit at that point.
                    HomeView().onAppear { model.progress.onboardingDone = true }
                } else {
                    switch stage ?? .firstWord {
                    case .firstWord:
                        FirstWordView {
                            Telemetry.record(.onboardingStep(FunnelOnboarding.read))
                            stage = .why
                        }
                        .onAppear { Telemetry.record(.onboardingStep(FunnelOnboarding.word)) }
                    case .why:
                        ReasonView { reason in
                            model.finishOnboarding(reason)
                        }
                        .onAppear { Telemetry.record(.onboardingStep(FunnelOnboarding.why)) }
                    }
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

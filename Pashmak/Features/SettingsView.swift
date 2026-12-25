import SwiftUI
import StoreKit
import PashmakKit

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var store: Store
    @EnvironmentObject private var speaker: Speaker
    @Environment(\.dismiss) private var dismiss
    @State private var paywall = false
    @State private var manage = false

    private var version: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        return "\(v) (\(b))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(L.t("Your first words", "İlk kelimelerin")) {
                    Picker(L.t("Reading for", "Kimin için"), selection: Binding(
                        get: { model.progress.reason ?? .family },
                        set: { model.progress.reason = $0 })) {
                        ForEach(Reason.allCases, id: \.self) { reason in
                            Text(reason.title).tag(reason)
                        }
                    }
                }
                Section {
                    Toggle(L.t("Remind me when tiles fade", "Karolar solunca hatırlat"), isOn: Binding(
                        get: { model.progress.remindersOn },
                        set: { on in Task { await model.setReminders(on) } }))
                } footer: {
                    Text(L.t("At most one reminder a day, and only when something is due. No streaks.",
                             "Günde en fazla bir hatırlatma, yalnızca tekrar zamanı gelince. Seri sayacı yok."))
                }
                Section("Pashmak Plus") {
                    if store.hasPlus {
                        Label(L.t("Plus is active", "Plus açık"), systemImage: "checkmark.seal.fill")
                        if store.activePlan != .lifetime {
                            Button(L.t("Manage subscription", "Aboneliği yönet")) { manage = true }
                        }
                    } else {
                        Button(L.t("See plans", "Planları gör")) { paywall = true }
                    }
                    Button(L.t("Restore Purchases", "Satın alımları geri yükle")) { Task { await store.restore() } }
                }
                Section {
                    Text(L.t("The voices are generated with neural text-to-speech (Azure, Persian), not recorded by people. Spoken forms follow everyday Tehran usage.",
                             "Sesler yapay zekâ ile üretilmiştir (Azure, Farsça nöral seslendirme); insan kaydı değildir. Konuşma biçimleri günlük Tahran kullanımını izler."))
                        .font(Face.ui(14, weight: .regular))
                    if !speaker.hasAnyClip {
                        Text(L.t("This build has no voice clips yet, so the play buttons are hidden.",
                                 "Bu sürümde henüz ses kaydı yok, bu yüzden dinle düğmeleri gizli."))
                            .font(Face.ui(14, weight: .regular))
                            .foregroundStyle(Palette.ink2)
                    }
                } header: {
                    Text(L.t("About the audio", "Sesler hakkında"))
                }
                Section {
                    Link(L.t("Privacy Policy", "Gizlilik Politikası"), destination: Links.privacy)
                    Link(L.t("Terms of Use", "Kullanım Koşulları"), destination: Links.terms)
                    Link(L.t("Support", "Destek"), destination: Links.support)
                } footer: {
                    Text("Pashmak \(version)")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.background.ignoresSafeArea())
            .navigationTitle(L.t("Settings", "Ayarlar"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L.t("Done", "Bitti")) { dismiss() }
                }
            }
            .fullScreenCover(isPresented: $paywall) {
                PaywallView(context: .locked, source: FunnelSource.settings) { paywall = false }
            }
            .manageSubscriptionsSheet(isPresented: $manage)
        }
    }
}

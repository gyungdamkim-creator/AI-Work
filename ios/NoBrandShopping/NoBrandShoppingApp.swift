import SwiftUI

@main
struct NoBrandShoppingApp: App {
    @State private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
        }
    }
}

struct RootView: View {
    @Environment(Store.self) private var store

    var body: some View {
        TabView {
            CatalogView()
                .tabItem { Label("가격표", systemImage: "tag") }
            ShoppingListView()
                .tabItem { Label("장보기 목록", systemImage: "cart") }
                .badge(store.remainingKinds)
            SettingsView()
                .tabItem { Label("설정", systemImage: "gearshape") }
        }
        .overlay(alignment: .bottom) {
            if let t = store.toast {
                ToastView(toast: t)
                    .padding(.horizontal)
                    .padding(.bottom, 60)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .task(id: t.id) {
                        try? await Task.sleep(for: .seconds(4))
                        withAnimation {
                            if store.toast?.id == t.id { store.toast = nil }
                        }
                    }
            }
        }
        .animation(.snappy, value: store.toast)
    }
}

struct ToastView: View {
    @Environment(Store.self) private var store
    let toast: Store.Toast

    var body: some View {
        HStack(spacing: 12) {
            Text(toast.message)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(.systemBackground))
                .lineLimit(2)
            Spacer(minLength: 8)
            if toast.snapshot != nil {
                Button("되돌리기") { store.undo() }
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.tagInk)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Color.tag, in: Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.primary, in: RoundedRectangle(cornerRadius: 14))
    }
}

extension Color {
    /// 가격표 노란색
    static let tag = Color(red: 1.0, green: 0.882, blue: 0.302)
    static let tagInk = Color(red: 0.08, green: 0.08, blue: 0.08)
    /// 직접 고친 가격 표시용 빨간색 (노란 바탕 위)
    static let edited = Color(red: 0.70, green: 0.125, blue: 0.047)
}

extension Font {
    static func price(_ size: CGFloat) -> Font { .system(size: size, weight: .black, design: .rounded) }
}

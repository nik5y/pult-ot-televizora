import SwiftUI

struct WelcomeView: View {
    @EnvironmentObject private var model: AppModel
    @State private var page = 0

    private let pages = [
        WelcomePage(
            symbol: "rectangle.and.hand.point.up.left.filled",
            eyebrow: "Meet Pult",
            title: "Your TV,\none tap away.",
            detail: "A calm, tactile remote for Android and Google TV."
        ),
        WelcomePage(
            symbol: "wifi",
            eyebrow: "Stay nearby",
            title: "Same room.\nSame Wi-Fi.",
            detail: "Pult finds compatible TVs directly on your home network."
        ),
        WelcomePage(
            symbol: "lock.shield.fill",
            eyebrow: "Private by design",
            title: "No account.\nNo cloud.",
            detail: "Commands travel from this iPhone straight to your TV."
        )
    ]

    var body: some View {
        ZStack {
            PultBackground()

            VStack(spacing: 0) {
                HStack {
                    Text("PULT")
                        .font(.caption.weight(.bold))
                        .tracking(2.4)
                    Spacer()
                    Text("\(page + 1) / \(pages.count)")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 24)
                .padding(.top, 12)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        WelcomePageView(page: item)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                HStack(spacing: 8) {
                    ForEach(pages.indices, id: \.self) { index in
                        Capsule()
                            .fill(index == page ? Color.primary : Color.secondary.opacity(0.25))
                            .frame(width: index == page ? 28 : 8, height: 8)
                    }
                }
                .animation(.spring(response: 0.35), value: page)
                .padding(.bottom, 28)

                Button {
                    Haptics.select()
                    if page == pages.count - 1 {
                        model.completeWelcome()
                    } else {
                        withAnimation {
                            page += 1
                        }
                    }
                } label: {
                    HStack {
                        Text(page == pages.count - 1 ? "Find my TV" : "Continue")
                            .font(.headline)
                        Spacer()
                        Image(systemName: "arrow.right")
                    }
                    .foregroundStyle(Color(uiColor: .systemBackground))
                    .padding(.horizontal, 20)
                    .frame(height: 58)
                    .background(Color.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                }
                .buttonStyle(PultPressStyle())
                .padding(.horizontal, 20)
                .padding(.bottom, 12)
            }
        }
    }
}

private struct WelcomePage {
    let symbol: String
    let eyebrow: String
    let title: String
    let detail: String
}

private struct WelcomePageView: View {
    let page: WelcomePage

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.thinMaterial)
                    .frame(width: 190, height: 190)

                Circle()
                    .strokeBorder(.primary.opacity(0.08), lineWidth: 1)
                    .frame(width: 150, height: 150)

                Image(systemName: page.symbol)
                    .font(.system(size: 66, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                    .foregroundStyle(PultTheme.accent)
            }
            .frame(maxWidth: .infinity)
            .padding(.bottom, 52)

            Text(page.eyebrow.uppercased())
                .font(.caption.weight(.bold))
                .tracking(1.8)
                .foregroundStyle(PultTheme.accent)

            Text(page.title)
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .tracking(-1.8)
                .padding(.top, 10)

            Text(page.detail)
                .font(.title3)
                .foregroundStyle(.secondary)
                .lineSpacing(4)
                .padding(.top, 16)

            Spacer()
        }
        .padding(.horizontal, 28)
    }
}

#Preview {
    WelcomeView()
        .environmentObject(PreviewSupport.appModel)
}

import SwiftUI
import SakugaSwift

@main
struct SakugaButtonDemoApp: App {
    var body: some Scene { WindowGroup { ComponentGallery() } }
}

private struct ComponentGallery: View {
    @State private var page = CommandLine.arguments.contains("--show-checkbox") ? 2 : (CommandLine.arguments.contains("--show-toggle") ? 1 : 0)
    @State private var taps = 0
    @State private var enabled = true
    @State private var checked = false
    @State private var choice = "First"
    @State private var amount = 0.62
    private let pages = ["Button", "Toggle", "Checkbox", "Radio", "Slider"]

    var body: some View {
        ZStack {
            Color(red: 0.96, green: 0.95, blue: 1).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("SAKUGA SWIFT").font(.system(size: 12, weight: .black, design: .rounded)).tracking(2.4).foregroundStyle(SakugaTheme.violet)
                TabView(selection: $page) {
                    pageCard("Impact Button", subtitle: "Tap to play the squash and burst") {
                        SakugaButton("Confirm") { taps += 1 }
                        Text("BUTTON ACTIVATIONS · \(taps)").font(.caption.bold()).foregroundStyle(SakugaTheme.ink)
                    }.tag(0)
                    pageCard("Sakuga Toggle", subtitle: "Painted dash, splash and settle animation") { SakugaToggle("Enable effects", isOn: $enabled) }.tag(1)
                    pageCard("Sakuga Checkbox", subtitle: "Animated selection state") { SakugaCheckbox("Accept the mission", isChecked: $checked) }.tag(2)
                    pageCard("Sakuga Radio", subtitle: "Choose one option") { VStack(alignment: .leading) { SakugaRadio("First option", value: "First", selection: $choice); SakugaRadio("Second option", value: "Second", selection: $choice) } }.tag(3)
                    pageCard("Sakuga Slider", subtitle: "Drag to change the value") { SakugaSlider("Power", value: $amount, in: 0...1) }.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                Text("SWIPE TO EXPLORE · \(page + 1) / \(pages.count)").font(.system(size: 11, weight: .bold, design: .rounded)).tracking(1).foregroundStyle(SakugaTheme.ink.opacity(0.68))
            }.padding(24)
        }.preferredColorScheme(.light)
    }

    private func pageCard<Content: View>(_ title: String, subtitle: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 22) {
            Spacer()
            Text(title).font(.system(size: 28, weight: .black, design: .rounded)).foregroundStyle(SakugaTheme.ink)
            Text(subtitle).font(.subheadline).foregroundStyle(SakugaTheme.ink.opacity(0.7))
            content().padding(.top, 22).frame(maxWidth: .infinity)
            Spacer()
        }.padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

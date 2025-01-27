import SwiftUI

struct ContentView: View {
    @AppStorage("isDarkMode") private var isDarkMode: Bool = false

    var body: some View {
        NavigationView {
            VStack {
                Text("Welcome to Coin Radar!")
                    .font(.largeTitle)
                    .padding()

                // Theme Toggle
                HStack {
                    Text("Theme:")
                        .font(.headline)
                        .foregroundColor(.gray)

                    Spacer()

                    Toggle(isOn: $isDarkMode) {
                        Text(isDarkMode ? "Dark Mode" : "Light Mode")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                    .toggleStyle(SwitchToggleStyle(tint: .blue))
                }
                .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("Home")
        }
    }
}

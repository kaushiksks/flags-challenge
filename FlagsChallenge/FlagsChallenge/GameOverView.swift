import SwiftUI

struct GameOverView: View {
    let score: Int
    let total: Int

    @State private var showText = false
    @State private var bounce = false

    var body: some View {
        ZStack {
            Color(.systemIndigo)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 30) {
                Text("🎉 GAME OVER 🎉")
                    .font(.system(size: 40, weight: .heavy))
                    .foregroundColor(.white)
                    .opacity(showText ? 1 : 0)
                    .animation(.easeIn(duration: 1), value: showText)

                Text("Your Score")
                    .font(.title)
                    .foregroundColor(.white.opacity(0.8))
                    .opacity(showText ? 1 : 0)
                    .animation(.easeIn.delay(0.3), value: showText)

                Text("\(score) / \(total)")
                    .font(.system(size: 50, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
                    .scaleEffect(bounce ? 1.2 : 1)
                    .animation(.interpolatingSpring(stiffness: 100, damping: 10).delay(0.5), value: bounce)

                Spacer()
            }
            .padding()
        }
        .onAppear {
            showText = true
            bounce = true
        }
    }
}


import SwiftUI

struct ScheduleView: View {
    @ObservedObject var vm: QuizViewModel
    @State private var scheduledTime = Date()
    @State private var animateText = false
    @State private var animateCountdown = false

    var body: some View {
        ZStack {
            // Dark Background
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.indigo]),
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 30) {
                // Title
                Text("🏁 Flags Challenge")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(radius: 10)
                    .scaleEffect(animateText ? 1 : 0.8)
                    .opacity(animateText ? 1 : 0)
                    .animation(.spring(response: 1, dampingFraction: 0.6).delay(0.1), value: animateText)

                // Time Picker
                DatePicker("", selection: $scheduledTime, displayedComponents: [.hourAndMinute])
                    .datePickerStyle(WheelDatePickerStyle())
                    .labelsHidden()
                    .padding()
                    .background(Color.white)
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color.orange, lineWidth: 3)
                    )
                    .padding(.horizontal)
                    .frame(height: 200)

                // Save Button
                Button(action: {
                    vm.scheduleChallenge(time: scheduledTime)
                }) {
                    Text("💾 Save")
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                }
                .padding(.horizontal)

                // Scheduled time display
                if let scheduled = vm.scheduledTime {
                    Text("Scheduled for: \(scheduled.formatted(date: .omitted, time: .shortened))")
                        .foregroundColor(.green)
                        .transition(.opacity)
                        .animation(.easeInOut, value: vm.scheduledTime)
                }

                // Countdown Section
                if vm.showCountdownText {
                    VStack(spacing: 16) {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(2)

                        Text("CHALLENGE WILL START IN 00:\(String(format: "%02d", vm.countdownSeconds))")
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)
                            .scaleEffect(animateCountdown ? 1.1 : 1)
                            .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: animateCountdown)
                            .onAppear {
                                animateCountdown = true
                            }
                    }
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(16)
                }

                Spacer()
            }
            .padding()
        }
        .onAppear {
            animateText = true
        }
    }
}

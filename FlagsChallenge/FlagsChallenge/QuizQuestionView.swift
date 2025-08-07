import SwiftUI

struct QuizQuestionView: View {
    @ObservedObject var vm: QuizViewModel
    @State private var fadeIn = false

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.indigo]),
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)

            if vm.currentQuestionIndex < vm.questions.count, let question = vm.currentQuestion {
                VStack(spacing: 20) {
                    // Top Info
                    HStack {
                        Text("Q \(vm.currentQuestionIndex + 1)/\(vm.questions.count)")
                            .font(.headline)
                            .foregroundColor(.white)
                        Spacer()
                        Text("⏱ \(vm.timeLeft)s")
                            .font(.subheadline)
                            .foregroundColor(.white)
                    }

                    Text("Guess the Country by the Flag")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)

                    // Flag Image
                    if let url = URL(string: "https://flagcdn.com/w320/\(question.country_code.lowercased()).png") {
                        AsyncImage(url: url) { image in
                            image.resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(height: 200)
                        } placeholder: {
                            ProgressView()
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .shadow(radius: 5)
                        .padding(.horizontal)
                    }

                    // Country buttons
                    VStack(spacing: 12) {
                        ForEach(question.countries, id: \.id) { country in
                            Button(action: {
                                vm.selectAnswer(id: country.id)
                            }) {
                                HStack {
                                    Text(country.country_name)
                                        .foregroundColor(.white)
                                        .bold()
                                    Spacer()
                                    if vm.selectedAnswerID == country.id {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.white)
                                    }
                                }
                                .padding()
                                .background(buttonBackground(for: country.id, correctAnswer: question.answer_id))
                                .cornerRadius(10)
                                .shadow(radius: 3)
                            }
                            .disabled(vm.selectedAnswerID != nil) // disable only after selection
                        }
                    }
                    .opacity(fadeIn ? 1 : 0)

                    // Feedback
                    if vm.showResult {
                        if let selected = vm.selectedAnswerID {
                            if selected == question.answer_id {
                                Text("✅ Correct!")
                                    .font(.headline)
                                    .foregroundColor(.green)
                            } else {
                                Text("❌ Wrong. Correct: \(question.countries.first { $0.id == question.answer_id }?.country_name ?? "")")
                                    .font(.headline)
                                    .foregroundColor(.red)
                            }
                        }
                    }

                    Spacer()
                }
                .padding()
                .id(vm.currentQuestionIndex)
                .onAppear {
                    fadeIn = false
                    withAnimation(.easeIn(duration: 0.4)) {
                        fadeIn = true
                    }
                }
            } else {
                // Game Over
                GameOverView(score: vm.score, total: vm.questions.count)
            }
        }
    }

    // MARK: - Background for each answer button
    private func buttonBackground(for id: Int, correctAnswer: Int) -> Color {
        if vm.showResult {
            if id == correctAnswer {
                return Color.green.opacity(0.6)
            } else if id == vm.selectedAnswerID {
                return Color.red.opacity(0.6)
            } else {
                return Color.white.opacity(0.2)
            }
        } else if id == vm.selectedAnswerID {
            return Color.blue.opacity(0.6)
        }
        return Color.white.opacity(0.1)
    }
}


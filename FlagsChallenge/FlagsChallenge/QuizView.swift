import SwiftUI

struct QuizView: View {
    @State private var questions: [Question] = []
    @State private var currentQuestionIndex = 0
    @State private var score = 0
    @State private var showGameOver = false
    @State private var showQuestions = false
    @State private var countdownToStart = 20
    @State private var questionTimeRemaining = 30
    @State private var timer: Timer?
    @State private var selectedAnswerId: Int?
    @State private var showAnswerFeedback = false
    @State private var fadeIn = false

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [Color.black, Color.indigo]),
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 20) {
                if !showQuestions {
                    VStack(spacing: 16) {
                        Text("🏁 Flags Challenge")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.white)

                        Text("CHALLENGE STARTS IN \(countdownToStart) SECONDS")
                            .font(.headline)
                            .foregroundColor(.yellow)

                        Button("Start Challenge") {
                            startInitialCountdown()
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                } else {
                    if currentQuestionIndex < questions.count {
                        let question = questions[currentQuestionIndex]

                        VStack(spacing: 16) {
                            // Top Info
                            
                            HStack {
                                Text("⏱ \(questionTimeRemaining)s")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Capsule())

                                Spacer()

                                Text("Q\(currentQuestionIndex + 1)/\(questions.count)")
                                    .font(.subheadline)
                                    .foregroundColor(.white)
                            }

                            

                            Text("Guess the Country by the Flag")
                                .font(.title2)
                                .bold()
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)

                            if let url = URL(string: "https://flagcdn.com/w320/\(question.country_code.lowercased()).png") {
                                AsyncImage(url: url) { image in
                                    image.resizable()
                                        .aspectRatio(contentMode: .fit)
                                        .frame(height: 180)
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .shadow(radius: 10)
                                } placeholder: {
                                    ProgressView()
                                }
                            }

                            // Options
//                            VStack(spacing: 12) {
//                                ForEach(question.countries) { country in
//                                    Button {
//                                        handleAnswer(selectedId: country.id)
//                                    } label: {
//                                        Text(country.country_name)
//                                            .padding()
//                                            .frame(maxWidth: .infinity)
//                                            .background(buttonBackground(for: country.id, correctAnswer: question.answer_id))
//                                            .foregroundColor(.white)
//                                            .cornerRadius(10)
//                                            .shadow(radius: 3)
//                                    }
//                                    .disabled(selectedAnswerId != nil)
//                                }
//                            }
//                            .opacity(fadeIn ? 1 : 0)
//                            .animation(.easeIn(duration: 0.6), value: fadeIn)
                            VStack(spacing: 12) {
                                ForEach(question.countries) { country in
                                    Button {
                                        handleAnswer(selectedId: country.id)
                                    } label: {
                                        Text(country.country_name)
                                            .padding()
                                            .frame(maxWidth: .infinity)
                                            .background(buttonBackground(for: country.id, correctAnswer: question.answer_id))
                                            .foregroundColor(.white)
                                            .cornerRadius(10)
                                            .shadow(radius: 3)
                                    }
                                    .disabled(selectedAnswerId != nil)
                                }
                            }


                            // Feedback
                            if showAnswerFeedback {
                                Text(feedbackText(for: question.answer_id))
                                    .font(.headline)
                                    .foregroundColor(.yellow)
                                    .padding(.top, 10)
                            }
                        }
                        .padding()
                        .id(currentQuestionIndex)
                        .onAppear {
                            fadeIn = true
                              
                                   

                                    // ✅ Test if image URL is accessible
                                    URLSession.shared.dataTask(with: URL(string: "https://flagcdn.com/w320/in.png")!) { data, response, error in
                                        if let error = error {
                                            print("❌ Error loading image: \(error.localizedDescription)")
                                        } else {
                                            print("✅ Image loaded successfully: \(response.debugDescription)")
                                        }
                                    }.resume()
                                

                        }

                    } else {
                        GameOverView(score: score, total: questions.count)
                            .transition(.scale)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            loadQuestions()
        }
    }

    // MARK: - Load Questions
    private func loadQuestions() {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json") else {
            print("❌ JSON file not found.")
            return
        }

        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(QuestionData.self, from: data)
            self.questions = decoded.questions
            print("✅ Loaded \(questions.count) questions.")
        } catch {
            print("❌ Failed to decode JSON: \(error)")
        }
    }

    // MARK: - Countdown Before Start
    private func startInitialCountdown() {
        countdownToStart = 20
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            if countdownToStart > 0 {
                countdownToStart -= 1
            } else {
                t.invalidate()
                showQuestions = true
                startQuestionTimer()
            }
        }
    }

    // MARK: - Timer per question
    private func startQuestionTimer() {
        questionTimeRemaining = 30
        selectedAnswerId = nil
        showAnswerFeedback = false
        fadeIn = false

        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { t in
            if questionTimeRemaining > 0 {
                questionTimeRemaining -= 1
            } else {
                t.invalidate()
                showAnswerFeedback = true
                handleAnswerTimeout()
            }
        }
    }

    private func handleAnswer(selectedId: Int) {
        guard selectedAnswerId == nil else { return }

        let question = questions[currentQuestionIndex]
        selectedAnswerId = selectedId
        showAnswerFeedback = true
        timer?.invalidate()

        if selectedId == question.answer_id {
            score += 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            startNextQuestion()
        }
    }

    private func handleAnswerTimeout() {
        selectedAnswerId = -1
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            startNextQuestion()
        }
    }

    private func startNextQuestion() {
        currentQuestionIndex += 1
        fadeIn = false
        showAnswerFeedback = false
        selectedAnswerId = nil

        if currentQuestionIndex >= questions.count {
            showGameOver = true
        } else {
            startQuestionTimer()
        }
    }

    // MARK: - UI Helpers
    private func buttonBackground(for id: Int, correctAnswer: Int) -> Color {
        if let selected = selectedAnswerId {
            if selected == id {
                return selected == correctAnswer ? .green : .red
            } else if id == correctAnswer {
                return .green
            } else {
                return Color.white.opacity(0.2)
            }
        }
        return Color.white.opacity(0.1)
    }

    private func feedbackText(for correctId: Int) -> String {
        if let selected = selectedAnswerId {
            if selected == correctId {
                return "✅ Correct"
            } else {
                return "❌ Wrong. Correct: \(questions[currentQuestionIndex].countries.first { $0.id == correctId }?.country_name ?? "")"
            }
        }
        return ""
    }
}

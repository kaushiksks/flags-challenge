import Foundation
import Combine

class QuizViewModel: ObservableObject {
    @Published var questions: [Question] = []
    @Published var currentQuestionIndex = 0
    @Published var selectedAnswerID: Int? = nil
    @Published var showResult = false
    @Published var timeLeft = 30
    @Published var score = 0

    @Published var scheduledTime: Date? = nil
    @Published var showCountdownText = false
    @Published var countdownSeconds = 10
    @Published var challengeStarted = false
    @Published var isGameOver = false

    private var questionTimer: AnyCancellable?
    private var countdownTimer: AnyCancellable?

    var currentQuestion: Question? {
        questions[safe: currentQuestionIndex]
    }

    init() {
        loadQuestions()
    }

    func scheduleChallenge(time: Date) {
        scheduledTime = time
        showCountdownText = true
        isGameOver = false
        challengeStarted = false
        score = 0
        currentQuestionIndex = 0
        selectedAnswerID = nil
        showResult = false
        startPreChallengeCountdown()
    }

    private func startPreChallengeCountdown() {
        countdownSeconds = 20
        countdownTimer?.cancel()

        countdownTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.countdownSeconds > 0 {
                    self.countdownSeconds -= 1
                } else {
                    self.countdownTimer?.cancel()
                    self.showCountdownText = false
                    self.challengeStarted = true
                    self.startQuestionTimer()
                }
            }
    }
    
    class QuizViewModel: ObservableObject {
        @Published var challengeStarted: Bool = false
        
        func resetToSchedule() {
            challengeStarted = false
        }

        func startChallenge() {
            challengeStarted = true
        }
    }


    private func startQuestionTimer() {
        timeLeft = 30
        selectedAnswerID = nil
        showResult = false

        questionTimer?.cancel()
        questionTimer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }

                if self.timeLeft > 0 {
                    self.timeLeft -= 1
                } else {
                    self.questionTimer?.cancel()
                    self.showResult = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        self.nextQuestion()
                    }
                }
            }
    }

    func selectAnswer(id: Int) {
        guard !showResult else { return }

        selectedAnswerID = id
        showResult = true
        questionTimer?.cancel()

        if let question = currentQuestion, id == question.answer_id {
            score += 1
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            self.nextQuestion()
        }
    }

    func nextQuestion() {
        selectedAnswerID = nil
        showResult = false

        if currentQuestionIndex + 1 < questions.count {
            currentQuestionIndex += 1
            startQuestionTimer()
        } else {
            finishChallenge()
        }
    }

    private func finishChallenge() {
        challengeStarted = false
        isGameOver = true
        questionTimer?.cancel()
    }

    private func loadQuestions() {
        guard let url = Bundle.main.url(forResource: "questions", withExtension: "json"),
              let data = try? Data(contentsOf: url) else {
            print("❌ Could not load questions.json")
            return
        }

        do {
            let decoded = try JSONDecoder().decode(QuestionData.self, from: data)
            self.questions = decoded.questions
            print("✅ Loaded \(questions.count) questions.")
        } catch {
            print("❌ JSON Decoding error: \(error)")
        }
    }
    
    func restartChallenge() {
        currentQuestionIndex = 0
        selectedAnswerID = nil
        showResult = false
        score = 0
        challengeStarted = true
        timeLeft = 30
        showCountdownText = false
        scheduledTime = nil
    }

}

// Safe array access
extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}


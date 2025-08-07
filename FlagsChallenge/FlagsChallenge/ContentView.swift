//
//  ContentView.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var vm = QuizViewModel()

    var body: some View {
        NavigationView {
            Group {
                if vm.scheduledTime == nil {
                    // No scheduled time yet - show schedule screen
                    ScheduleView(vm: vm)
                } else if vm.showCountdownText {
                    // Countdown before challenge starts
                    CountdownView(vm: vm)
                } else if vm.challengeStarted {
                    // Show quiz questions
                    QuizQuestionView(vm: vm)
                } else {
                    // Challenge finished - show game over and score
                    GameOverView(score: vm.score, total: vm.questions.count)
                }
            }
            .navigationTitle("Flags Challenge")
            .animation(.default, value: vm.challengeStarted)
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

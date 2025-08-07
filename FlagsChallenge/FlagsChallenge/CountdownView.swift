//
//  CountdownView.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//

import SwiftUI



struct CountdownView: View {
    @ObservedObject var vm: QuizViewModel

    var body: some View {
        VStack {
            if vm.showCountdownText {
                Text("CHALLENGE WILL START IN 00:\(vm.countdownSeconds < 10 ? "0\(vm.countdownSeconds)" : "\(vm.countdownSeconds)")")
                    .font(.title2)
                    .bold()
                    .padding()
            }
            Spacer()
        }
    }
}

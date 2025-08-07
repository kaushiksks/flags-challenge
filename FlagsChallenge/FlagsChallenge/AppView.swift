//
//  AppView.swift
//  FlagsChallenge
//
//  Created by Netcom on 04/08/25.
//

import Foundation
import SwiftUI



struct AppView: View {
    @StateObject private var vm = QuizViewModel()
    @AppStorage("hasStarted") var hasStarted: Bool = false
    var body: some View {
        NavigationView {
            if vm.challengeStarted {
//                QuizView(vm: vm)
                QuizView()
            } else {
                ScheduleView(vm: vm)
            }
        }
    }
}


extension Collection {
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
}


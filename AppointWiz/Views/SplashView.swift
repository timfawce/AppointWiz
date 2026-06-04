//
//  SplashView.swift
//  AppointWiz
//

import SwiftUI

struct SplashView: View {
    let onFinish: () -> Void

    @State private var calendarOpacity = 0.0
    @State private var calendarOffset: CGFloat = 50
    @State private var tickScale: CGFloat = 0
    @State private var subtitleOpacity = 0.0
    @State private var letterVisible: [Bool] = Array(repeating: false, count: 9)

    private let letters = Array("Appointly")
    private let highlightDay = 17

    var body: some View {
        ZStack {
            Color(red: 1.0, green: 0.98, blue: 0.94).ignoresSafeArea()

            VStack(spacing: 36) {
                calendarCard
                    .opacity(calendarOpacity)
                    .offset(y: calendarOffset)

                HStack(spacing: 0) {
                    ForEach(Array(letters.enumerated()), id: \.offset) { index, letter in
                        Text(String(letter))
                            .font(.system(size: 44, weight: .bold))
                            .foregroundStyle(Color(red: 0.94, green: 0.47, blue: 0.13))
                            .scaleEffect(letterVisible[index] ? 1 : 0.3)
                            .opacity(letterVisible[index] ? 1 : 0)
                    }
                }

                Text("Smart tutoring. Better appointments.")
                    .font(.subheadline)
                    .foregroundStyle(Color(red: 0.47, green: 0.41, blue: 0.35))
                    .opacity(subtitleOpacity)
            }
            .padding(.horizontal, 24)
            .padding(.top, 48)
        }
        .onAppear(perform: runAnimation)
    }

    private var calendarCard: some View {
        VStack(spacing: 10) {
            Text("June 2026")
                .font(.subheadline.weight(.bold))
            HStack {
                ForEach(["S", "M", "T", "W", "T", "F", "S"], id: \.self) { d in
                    Text(d)
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            let grid: [[Int?]] = [
                [nil, nil, nil, nil, nil, 1, 2],
                [3, 4, 5, 6, 7, 8, 9],
                [10, 11, 12, 13, 14, 15, 16],
                [17, 18, 19, 20, 21, 22, 23],
                [24, 25, 26, 27, 28, 29, 30],
            ]
            ForEach(grid.indices, id: \.self) { row in
                HStack {
                    ForEach(0..<7, id: \.self) { col in
                        let day = grid[row][col]
                        ZStack {
                            if day == highlightDay {
                                Circle()
                                    .fill(Color(red: 0.94, green: 0.47, blue: 0.13))
                                    .frame(width: 32, height: 32)
                                Text("✓")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .scaleEffect(tickScale)
                            } else if let day {
                                Text("\(day)")
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                    }
                }
            }
        }
        .padding(22)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color(red: 0.94, green: 0.47, blue: 0.13).opacity(0.15), radius: 20, y: 6)
    }

    private func runAnimation() {
        withAnimation(.easeOut(duration: 0.7)) {
            calendarOpacity = 1
            calendarOffset = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                tickScale = 1
            }
        }
        for index in letters.indices {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8 + Double(index) * 0.065) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    letterVisible[index] = true
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
            withAnimation(.easeIn(duration: 0.6)) { subtitleOpacity = 1 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.9) {
            onFinish()
        }
    }
}

//
//  ContentView.swift
//  carplayissue
//
//  Created by Enguerrand Arminjon on 28/02/2026.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var carPlayState = CarPlayStateManager.shared

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "car.fill")
                .imageScale(.large)
                .foregroundStyle(.tint)

            // --- CPListImageRowItem elements ---
            Text("Elements in CPListImageRowItem")
                .font(.headline)

            Text("\(carPlayState.elementCount)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .monospacedDigit()

            HStack(spacing: 16) {
                Button {
                    carPlayState.removeElement()
                } label: {
                    Label("Remove", systemImage: "minus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .disabled(carPlayState.elementCount <= 1)

                Button {
                    carPlayState.addElement()
                } label: {
                    Label("Add", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
            .padding(.horizontal)

            Button {
                carPlayState.triggerLastElementUpdate()
            } label: {
                Label("Update last element", systemImage: "clock.arrow.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .padding(.horizontal)

            Button {
                carPlayState.triggerFirstElementUpdate()
            } label: {
                Label("Update first element", systemImage: "clock.arrow.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.purple)
            .padding(.horizontal)
        }
        .padding()
    }
}

#Preview {
    ContentView()
}


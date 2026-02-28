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
            Text("Éléments dans CPListImageRowItem")
                .font(.headline)

            Text("\(carPlayState.elementCount)")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .monospacedDigit()

            HStack(spacing: 16) {
                Button {
                    carPlayState.removeElement()
                } label: {
                    Label("Retirer", systemImage: "minus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
                .disabled(carPlayState.elementCount <= 1)

                Button {
                    carPlayState.addElement()
                } label: {
                    Label("Ajouter", systemImage: "plus.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
            }
            .padding(.horizontal)

            Button {
                carPlayState.triggerLastElementUpdate()
            } label: {
                Label("Mettre à jour le dernier élément", systemImage: "clock.arrow.circlepath")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .tint(.orange)
            .padding(.horizontal)

            Button {
                carPlayState.triggerFirstElementUpdate()
            } label: {
                Label("Mettre à jour le premier élément", systemImage: "clock.arrow.circlepath")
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


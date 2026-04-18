//
//  ContentView.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/14/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(LLColor.tint)

            Text("Local Loop")
                .textStyle(.title, color: LLColor.label)

            Text("Design system tokens are active.")
                .textStyle(.body, color: LLColor.bodyText)
        }
        .padding()
        .background(LLColor.background)
    }
}

#Preview {
    ContentView()
}

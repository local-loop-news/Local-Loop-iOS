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
                .foregroundStyle(.primary)

            Text("Local Loop")
                .localLoopTextStyle(.title, color: .label)

            Text("Design system tokens are active.")
                .localLoopTextStyle(.body, color: .bodyText)
        }
        .padding()
        .background(Color.background)
    }
}

#Preview {
    ContentView()
}

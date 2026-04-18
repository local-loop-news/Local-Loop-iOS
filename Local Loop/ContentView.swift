//
//  ContentView.swift
//  Local Loop
//
//  Created by Spencer Jones on 4/14/26.
//

import SwiftUI

struct ContentView: View {
    @State private var feedStore = LLFeedStore()

    var body: some View {
        NavigationStack {
            Group {
                if feedStore.isLoading && feedStore.articles.isEmpty {
                    ProgressView("Loading feed…")
                        .localLoopTextStyle(.body, color: .bodyText)
                } else if let errorMessage = feedStore.errorMessage, feedStore.articles.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "wifi.exclamationmark")
                            .font(.system(size: 24))
                            .foregroundStyle(.secondaryLabel)

                        Text("Couldn’t load feed")
                            .localLoopTextStyle(.headline, color: .label)

                        Text(errorMessage)
                            .localLoopTextStyle(.footnote, color: .secondaryLabel)
                            .multilineTextAlignment(.center)

                        Button("Try Again") {
                            Task {
                                await feedStore.loadFeed(force: true)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(24)
                } else {
                    List(feedStore.articles) { article in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(article.title)
                                .localLoopTextStyle(.headline, color: .label)
                                .lineLimit(2)

                            Text(article.source)
                                .localLoopTextStyle(.caption2, color: .secondaryLabel)

                            Text(article.summary)
                                .localLoopTextStyle(.footnote, color: .bodyText)
                                .lineLimit(3)
                        }
                        .padding(.vertical, 6)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Local Loop")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await feedStore.loadFeed(force: true)
                        }
                    } label: {
                        Image(systemName: "arrow.clockwise")
                    }
                    .accessibilityLabel("Refresh feed")
                }
            }
        }
        .task {
            await feedStore.loadFeed()
        }
    }
}

#Preview {
    ContentView()
}

//
//  WebViewTest.swift
//  mymon
//
//  Created by John M Clayton on 8/27/22.
//

import Foundation
import SwiftUI
import SwiftUIWebView

struct WebViewTest: View {
    @State private var action = WebViewAction.idle
    @State private var state = WebViewState.empty
    @State private var address = "https://www.google.com"

    var body: some View {
        NavigationView {
            VStack {
                navigationToolbar
                errorView
                Divider()
                WebView(action: $action,
                        state: $state)
                Spacer()
            }
            .navigationBarTitle(state.pageTitle ?? "Load a page", displayMode: .inline)
            .navigationBarItems(
                leading: Button(action: {
                    action = .goBack
                }) {
                    if state.canGoBack {
                        Image(systemName: "chevron.left")
                            .imageScale(.large)
                    }
                },
                trailing: Button(action: {
                    action = .goForward
                }) {
                    if state.canGoForward {
                        Image(systemName: "chevron.right")
                            .imageScale(.large)
                    }
                })
        }
    }

    private var navigationToolbar: some View {
        HStack(spacing: 10) {
            TextField("Address", text: $address)
            if state.isLoading {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
            }
            Spacer()
            Button("Go") {
                if let url = URL(string: address) {
                    action = .load(URLRequest(url: url))
                }
            }
            Button(action: {
                action = .reload
            }) {
                Image(systemName: "arrow.counterclockwise")
                    .imageScale(.large)
            }
        }.padding()
    }

    private var errorView: some View {
        Group {
            if let error = state.error {
                Text(error.localizedDescription)
                    .foregroundColor(.red)
            }
        }
    }
}

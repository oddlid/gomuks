//
//  ContentView.swift
//  gomuks
//
//  Created by Odd Eivind Ebbesen on 2025-08-08.
//

import SwiftUI
import WebKit

struct ContentView: View {
	@State private var navPath = NavigationPath()

	var body: some View {
		NavigationStack(path: $navPath) {
			LoginView(navPath: $navPath)
				.navigationTitle("Log in")
				#if !os(macOS)
					.navigationBarTitleDisplayMode(.inline)
				#endif
		}
	}
}

struct LoginView: View {
	@AppStorage(AppStorageKeys.url) private var url = ""
	@AppStorage(AppStorageKeys.user) private var user = ""
	@AppStorage(AppStorageKeys.password) private var password = ""
	@AppStorage(AppStorageKeys.connected) private var connected = false
	@Binding var navPath: NavigationPath

	var body: some View {
		VStack {
			Form {
				Section("gomuks server details") {
					TextField("Instance URL", text: $url).textContentType(.URL)
					TextField("Username", text: $user)
						.textContentType(.username)
						.disableAutocorrection(true)
						#if !os(macOS)
							.autocapitalization(.none)
						#endif
					SecureField("Password", text: $password).textContentType(.password).disableAutocorrection(true)
					HStack {
						Spacer()
						NavigationLink(
							destination: GomuksWebView(navPath: $navPath),
							label: {
								Text("Connect")
								Image(systemName: "arrowshape.forward")
							}
						)
					}
				}
			}
			.onAppear {
				if connected {
					navPath.append("gomuksWebView")
				}
			}
			.navigationDestination(for: String.self) { _ in
				GomuksWebView(navPath: $navPath)
			}
			.padding()
			Spacer()
		}
	}
}

struct GomuksWebView: View {
	@Environment(\.dismiss) private var dismiss
	@AppStorage(AppStorageKeys.url) private var url = ""
	@AppStorage(AppStorageKeys.connected) private var connected = false
	@State private var isLoading = true
	@State private var error: Error? = nil
	@Binding var navPath: NavigationPath

	var body: some View {
		VStack {
			if let error = error {
				Text("Error: \(error.localizedDescription)")
			} else if !url.isEmpty {
				WebView(url: URL(string: url)!, isLoading: $isLoading, error: $error)
				if isLoading {
					ProgressView().scaleEffect(2)
				}
			} else {
				Text("Failed to load")
			}
		}
		.navigationBarBackButtonHidden(true)
		.toolbar {
			ToolbarItem(placement: .automatic) {
				Button(action: {
					// I tried putting connected = false in the completionHandler, but then, sometimes,
					// the sync was too slow, so it was still true when the login screen appeared, which would
					// direct it back here.
					// Seems like it has time to sync if we set it before doing the rest.
					connected = false
					WKWebsiteDataStore.default().removeData(
						ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(),
						modifiedSince: Date(timeIntervalSince1970: 0),
						completionHandler: {}
					)
					dismiss()
				}) {
					Image(systemName: "rectangle.portrait.and.arrow.forward")
				}
			}
			ToolbarItem(placement: .principal) {
				Text("\(url)")
			}
		}
	}
}

#Preview {
	ContentView()
}

// Just keeping it here temporary, for reference
//	func makeRequest(url: String, user: String, pass: String) -> URLRequest {
//		var req = URLRequest(url: URL(string: url)!)
//		req.httpMethod = "POST"
//		let authData = "\(user):\(pass)".data(using: .utf8)!
//		req.setValue("Basic \(authData.base64EncodedString())", forHTTPHeaderField: "Authorization")
//		return req
//	}

//
//  WebView.swift
//  gomuks
//
//  Created by Odd Eivind Ebbesen on 2025-09-09.
//

import SwiftUI
import WebKit

@MainActor
struct WebView {
	var url: URL
	@Binding var isLoading: Bool
	@Binding var error: Error?

	func makeCoordinator() -> WebView.Coordinator {
		Coordinator(self)
	}

	func makeWebView(context: Context) -> WKWebView {
		let webView = WKWebView()
		webView.navigationDelegate = context.coordinator
		webView.allowsBackForwardNavigationGestures = true
		let req = URLRequest(url: url, cachePolicy: .returnCacheDataElseLoad)
		webView.load(req)
		return webView
	}

	class Coordinator: NSObject, WKNavigationDelegate {
		@AppStorage(AppStorageKeys.user) private var user = ""
		@AppStorage(AppStorageKeys.password) private var password = ""
		@AppStorage(AppStorageKeys.connected) private var connected = false

		var parent: WebView

		init(_ uiWebView: WebView) {
			self.parent = uiWebView
		}

		func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
			parent.isLoading = true
		}

		func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
			// Called when the web view begins to show content
		}

		func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
			parent.isLoading = false
			connected = true
		}

		func webView(
			_ webView: WKWebView,
			didFailProvisionalNavigation navigation: WKNavigation!,
			withError error: Error
		) {
			parent.isLoading = false
			parent.error = error
		}

		func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: any Error) {
			parent.isLoading = false
			parent.error = error
		}

		func webView(
			_ webView: WKWebView,
			didReceive challenge: URLAuthenticationChallenge,
			completionHandler: @escaping @MainActor (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
		) {
			guard (webView.url?.host) != nil else {
				return
			}
			let authMethod = challenge.protectionSpace.authenticationMethod
			switch authMethod {
				case NSURLAuthenticationMethodDefault, NSURLAuthenticationMethodHTTPBasic, NSURLAuthenticationMethodHTTPDigest:
					let creds = URLCredential(user: user, password: password, persistence: .none)
					completionHandler(.useCredential, creds)
				case NSURLAuthenticationMethodServerTrust:
					completionHandler(.performDefaultHandling, nil)
				default:
					completionHandler(.cancelAuthenticationChallenge, nil)
			}
		}
	}
}

#if os(macOS)
	extension WebView: NSViewRepresentable {
		func makeNSView(context: Context) -> WKWebView {
			makeWebView(context: context)
		}
		func updateNSView(_ nsView: WKWebView, context: Context) {

		}
	}
#else
	extension WebView: UIViewRepresentable {

		func makeUIView(context: Context) -> WKWebView {
			makeWebView(context: context)
		}

		func updateUIView(_ uiView: WKWebView, context: Context) {
		}
	}
#endif

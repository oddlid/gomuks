//
//  gomuksApp.swift
//  gomuks
//
//  Created by Odd Eivind Ebbesen on 2025-08-08.
//

import SwiftUI

@main
struct gomuksApp: App {
	var body: some Scene {
		WindowGroup(id: "gomuks-app") {
			ContentView()
		}
		.defaultSize(width: 800, height: 1200)
		#if os(macOS)
			.defaultPosition(.topTrailing)
		#endif
	}
}

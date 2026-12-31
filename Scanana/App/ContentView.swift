//
//  ContentView.swift
//  Scanana
//
//  Created by Kai Quan Tay on 28/12/26.
//

import SwiftUI

struct ContentView: View {
    @State var docManager: DocumentSegmentFinder = .init()
    @Namespace var namespace

    var body: some View {
        NavigationStack {
//            CameraScannerView(docManager: docManager, namespace: namespace)
            PhotosPagnationTest()
        }
    }
}

#Preview {
    ContentView()
}

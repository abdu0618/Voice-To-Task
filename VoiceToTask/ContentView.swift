//
//  ContentView.swift
//  VoiceToTask
//
//  Tab container: Tasks and Progress.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @State private var viewModel = TaskViewModel(context: PersistenceController.shared.viewContext)

    var body: some View {
        TabView {
            TasksView(viewModel: viewModel)
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }

            ProgressGalleryView(viewModel: viewModel)
                .tabItem {
                    Label("Progress", systemImage: "photo.on.rectangle.angled")
                }
        }
        .tint(AppTheme.accent)
        .background(AppTheme.background.ignoresSafeArea())
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.shared.viewContext)
}


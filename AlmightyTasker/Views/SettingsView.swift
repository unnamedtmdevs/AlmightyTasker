//
//  SettingsView.swift
//  AlmightyTasker
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: TaskViewModel
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @State private var showingResetAlert = false
    @State private var refreshTrigger = false
    
    var body: some View {
        ZStack {
            Color(hex: "0e0e0e")
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 60))
                            .foregroundColor(Color(hex: "28a809"))
                        
                        Text("Settings")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("Configure your experience")
                            .font(.system(size: 16, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 10)
                    
                    // Statistics
                    VStack(spacing: 16) {
                        Text("Statistics")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        HStack(spacing: 12) {
                            StatCard(
                                title: "Total Tasks",
                                value: "\(viewModel.taskService.tasks.count)",
                                color: Color(hex: "28a809")
                            )
                            
                            StatCard(
                                title: "Completed",
                                value: "\(viewModel.completedTasks.count)",
                                color: Color(hex: "d17305")
                            )
                            
                            StatCard(
                                title: "Active",
                                value: "\(viewModel.incompleteTasks.count)",
                                color: Color(hex: "e6053a")
                            )
                        }
                        .id(refreshTrigger)
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    
                    // App Settings
                    VStack(spacing: 16) {
                        Text("App Settings")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Button(action: {
                            hasCompletedOnboarding = false
                        }) {
                            HStack {
                                Image(systemName: "book.fill")
                                    .foregroundColor(Color(hex: "28a809"))
                                
                                Text("Show Onboarding")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            .padding(16)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                        
                        Button(action: {
                            showingResetAlert = true
                        }) {
                            HStack {
                                Image(systemName: "trash.fill")
                                    .foregroundColor(Color(hex: "e6053a"))
                                
                                Text("Reset All Data")
                                    .font(.system(size: 16, weight: .medium, design: .rounded))
                                    .foregroundColor(Color(hex: "e6053a"))
                                
                                Spacer()
                                
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.3))
                            }
                            .padding(16)
                            .background(Color.white.opacity(0.05))
                            .cornerRadius(12)
                        }
                    }
                    .padding(20)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    
                    // App Info
                    VStack(spacing: 8) {
                        Text("AvlTasker: Mighty")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                        
                        Text("Version 1.0.0")
                            .font(.system(size: 14, design: .rounded))
                            .foregroundColor(.white.opacity(0.5))
                        
                        Text("Premium Task Management")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundColor(.white.opacity(0.4))
                    }
                    .padding(.top, 20)
                    .padding(.bottom, 40)
                }
                .padding(.horizontal, 20)
            }
        }
        .alert("Reset All Data", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                viewModel.resetAllData()
                refreshTrigger.toggle() // Force UI refresh
            }
        } message: {
            Text("This will permanently delete all your tasks. This action cannot be undone.")
        }
        .onAppear {
            refreshTrigger.toggle() // Refresh when view appears
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}

#Preview {
    SettingsView(viewModel: TaskViewModel())
}


//
//  TaskManagerView.swift
//  AlmightyTasker
//

import SwiftUI

struct TaskManagerView: View {
    @StateObject private var viewModel = TaskViewModel()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = true
    @State private var selectedTab = 0
    
    var body: some View {
        if !hasCompletedOnboarding {
            OnboardingView()
        } else {
            mainContent
        }
    }
    
    var mainContent: some View {
        ZStack(alignment: .bottom) {
            // Tab Content
            TabView(selection: $selectedTab) {
                TaskListView(viewModel: viewModel)
                    .tag(0)
                
                SettingsView(viewModel: viewModel)
                    .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Custom Tab Bar
            HStack(spacing: 0) {
                TabBarButton(
                    icon: "checkmark.circle.fill",
                    title: "Tasks",
                    isSelected: selectedTab == 0,
                    color: Color(hex: "28a809")
                ) {
                    withAnimation {
                        selectedTab = 0
                    }
                }
                
                TabBarButton(
                    icon: "gearshape.fill",
                    title: "Settings",
                    isSelected: selectedTab == 1,
                    color: Color(hex: "d17305")
                ) {
                    withAnimation {
                        selectedTab = 1
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(Color(hex: "0e0e0e"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: -5)
            )
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .background(Color(hex: "0e0e0e"))
    }
}


struct TabBarButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? color : .white.opacity(0.4))
                
                Text(title)
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundColor(isSelected ? color : .white.opacity(0.4))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? color.opacity(0.15) : Color.clear)
            )
        }
    }
}

#Preview {
    TaskManagerView()
}

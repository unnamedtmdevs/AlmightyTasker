//
//  OnboardingView.swift
//  AlmightyTasker
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    
    var body: some View {
        ZStack {
            Color(hex: "0e0e0e")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                TabView(selection: $currentPage) {
                    OnboardingPage(
                        icon: "checkmark.circle.fill",
                        title: "Welcome to AvlTasker: Mighty",
                        description: "Your premium task management companion with smart organization",
                        accentColor: Color(hex: "28a809")
                    )
                    .tag(0)
                    
                    OnboardingPage(
                        icon: "map.circle.fill",
                        title: "Location Tags",
                        description: "Mark tasks with location pins on the map to organize them by place",
                        accentColor: Color(hex: "d17305")
                    )
                    .tag(1)
                    
                    OnboardingPage(
                        icon: "bolt.circle.fill",
                        title: "Smart Automation",
                        description: "Automate repetitive tasks and boost your daily productivity effortlessly",
                        accentColor: Color(hex: "e6053a")
                    )
                    .tag(2)
                    
                    OnboardingPage(
                        icon: "sparkles",
                        title: "Get Started",
                        description: "Create your first task and experience smart productivity management",
                        accentColor: Color(hex: "28a809")
                    )
                    .tag(3)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Page indicators
                HStack(spacing: 8) {
                    ForEach(0..<4) { index in
                        Circle()
                            .fill(currentPage == index ? Color(hex: "28a809") : Color.white.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .padding(.bottom, 20)
                
                // Continue button
                Button(action: {
                    if currentPage < 3 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        hasCompletedOnboarding = true
                    }
                }) {
                    Text(currentPage < 3 ? "Continue" : "Get Started")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: "28a809"), Color(hex: "28a809").opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: Color(hex: "28a809").opacity(0.3), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
                
                if currentPage > 0 {
                    Button("Skip") {
                        hasCompletedOnboarding = true
                    }
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 20)
                }
            }
        }
    }
}

struct OnboardingPage: View {
    let icon: String
    let title: String
    let description: String
    let accentColor: Color
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            Image(systemName: icon)
                .font(.system(size: 100))
                .foregroundColor(accentColor)
                .shadow(color: accentColor.opacity(0.5), radius: 20)
            
            VStack(spacing: 16) {
                Text(title)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Text(description)
                    .font(.system(size: 18, weight: .regular, design: .rounded))
                    .foregroundColor(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            Spacer()
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
}


//
//  TaskListView.swift
//  AlmightyTasker
//

import SwiftUI

struct TaskListView: View {
    @ObservedObject var viewModel: TaskViewModel
    @State private var showingAddTask = false
    @State private var taskToEdit: Task?
    @State private var refreshID = UUID()
    
    var filteredTasks: [Task] {
        viewModel.taskService.tasks.filter { task in
            // Search filter
            if !viewModel.searchText.isEmpty {
                let matchesSearch = task.title.localizedCaseInsensitiveContains(viewModel.searchText) ||
                                   task.description.localizedCaseInsensitiveContains(viewModel.searchText)
                if !matchesSearch { return false }
            }
            
            // Priority filter
            if let priority = viewModel.filterPriority {
                if task.priority != priority { return false }
            }
            
            // Completion filter
            if viewModel.showCompletedOnly {
                if !task.isCompleted { return false }
            }
            
            // Location filter
            if viewModel.showLocationBasedOnly {
                if !task.isLocationBased { return false }
            }
            
            return true
        }
    }
    
    var body: some View {
        ZStack {
            Color(hex: "0e0e0e")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("My Tasks")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        Text("\(viewModel.incompleteTasks.count) active")
                            .font(.system(size: 16, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }
                    
                    Spacer()
                    
                    Button(action: { showingAddTask = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(Color(hex: "28a809"))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 16)
                
                // Search bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.white.opacity(0.5))
                    
                    TextField("Search tasks...", text: $viewModel.searchText)
                        .foregroundColor(.white)
                        .font(.system(size: 16, design: .rounded))
                }
                .padding(12)
                .background(Color.white.opacity(0.1))
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
                
                // Filter chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        FilterChip(
                            title: "All",
                            isSelected: viewModel.filterPriority == nil && !viewModel.showLocationBasedOnly,
                            color: Color(hex: "28a809")
                        ) {
                            viewModel.filterPriority = nil
                            viewModel.showLocationBasedOnly = false
                        }
                        
                        ForEach(TaskPriority.allCases, id: \.self) { priority in
                            FilterChip(
                                title: priority.rawValue,
                                isSelected: viewModel.filterPriority == priority,
                                color: priority.color
                            ) {
                                viewModel.filterPriority = priority
                                viewModel.showLocationBasedOnly = false
                            }
                        }
                        
                        FilterChip(
                            title: "With Location",
                            isSelected: viewModel.showLocationBasedOnly,
                            color: Color(hex: "d17305")
                        ) {
                            viewModel.showLocationBasedOnly.toggle()
                            viewModel.filterPriority = nil
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 16)
                
                // Task list
                if filteredTasks.isEmpty {
                    EmptyTasksView()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredTasks) { task in
                                TaskRowView(
                                    task: task,
                                    viewModel: viewModel,
                                    onToggle: {
                                        refreshID = UUID() // Trigger UI refresh
                                    }
                                )
                                .onTapGesture {
                                    taskToEdit = task
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                    }
                    .id(refreshID)
                }
            }
        }
        .sheet(isPresented: $showingAddTask) {
            TaskDetailView(viewModel: viewModel, task: nil, onSave: {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    refreshID = UUID() // Refresh after adding task
                }
            })
        }
        .sheet(item: $taskToEdit) { task in
            TaskDetailView(viewModel: viewModel, task: task, onSave: {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    refreshID = UUID() // Refresh after editing task
                }
            })
        }
    }
}

struct TaskRowView: View {
    let task: Task
    @ObservedObject var viewModel: TaskViewModel
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 16) {
            Button(action: {
                viewModel.toggleTaskCompletion(task)
                onToggle() // Trigger parent refresh
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 28))
                    .foregroundColor(task.isCompleted ? Color(hex: "28a809") : .white.opacity(0.3))
            }
            .buttonStyle(PlainButtonStyle())
            
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundColor(task.isCompleted ? .white.opacity(0.5) : .white)
                    .strikethrough(task.isCompleted)
                
                HStack(spacing: 12) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(task.priority.color)
                            .frame(width: 8, height: 8)
                        Text(task.priority.rawValue)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    if task.isLocationBased {
                        HStack(spacing: 4) {
                            Image(systemName: "map.fill")
                                .font(.system(size: 10))
                            Text(task.location?.name ?? "Location")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                        }
                        .foregroundColor(Color(hex: "d17305"))
                    }
                    
                    if let dueDate = task.dueDate {
                        Text(dueDate, style: .date)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.6))
                    }
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.3))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(task.priority.color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundColor(isSelected ? .white : .white.opacity(0.7))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? color : Color.white.opacity(0.1))
                )
        }
    }
}

struct EmptyTasksView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            
            Image(systemName: "tray")
                .font(.system(size: 60))
                .foregroundColor(.white.opacity(0.3))
            
            Text("No tasks found")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.6))
            
            Text("Tap + to create your first task")
                .font(.system(size: 16, design: .rounded))
                .foregroundColor(.white.opacity(0.4))
            
            Spacer()
        }
    }
}

#Preview {
    TaskListView(viewModel: TaskViewModel())
}

//
//  TaskViewModel.swift
//  AlmightyTasker
//

import Foundation
import SwiftUI
import Combine

class TaskViewModel: ObservableObject {
    @Published var taskService: TaskService
    @Published var selectedTask: Task?
    @Published var showingTaskDetail = false
    @Published var searchText = ""
    @Published var filterPriority: TaskPriority?
    @Published var showCompletedOnly = false
    @Published var showLocationBasedOnly = false
    
    private var cancellables = Set<AnyCancellable>()
    
    init(taskService: TaskService = TaskService()) {
        self.taskService = taskService
    }
    
    var filteredTasks: [Task] {
        var filtered = taskService.tasks
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { task in
                task.title.localizedCaseInsensitiveContains(searchText) ||
                task.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Apply priority filter
        if let priority = filterPriority {
            filtered = filtered.filter { $0.priority == priority }
        }
        
        // Apply completion filter
        if showCompletedOnly {
            filtered = filtered.filter { $0.isCompleted }
        }
        
        // Apply location-based filter
        if showLocationBasedOnly {
            filtered = filtered.filter { $0.isLocationBased }
        }
        
        // Sort by priority and due date
        return filtered.sorted { task1, task2 in
            if task1.isCompleted != task2.isCompleted {
                return !task1.isCompleted
            }
            
            if task1.priority != task2.priority {
                let priorities: [TaskPriority] = [.critical, .high, .medium, .low]
                let index1 = priorities.firstIndex(of: task1.priority) ?? 3
                let index2 = priorities.firstIndex(of: task2.priority) ?? 3
                return index1 < index2
            }
            
            if let date1 = task1.dueDate, let date2 = task2.dueDate {
                return date1 < date2
            }
            
            return task1.createdAt > task2.createdAt
        }
    }
    
    var incompleteTasks: [Task] {
        taskService.tasks.filter { !$0.isCompleted }
    }
    
    var completedTasks: [Task] {
        taskService.tasks.filter { $0.isCompleted }
    }
    
    var locationBasedTasks: [Task] {
        taskService.tasks.filter { $0.isLocationBased && !$0.isCompleted }
    }
    
    func addTask(_ task: Task) {
        taskService.addTask(task)
    }
    
    func updateTask(_ task: Task) {
        taskService.updateTask(task)
    }
    
    func deleteTask(_ task: Task) {
        taskService.deleteTask(task)
    }
    
    func toggleTaskCompletion(_ task: Task) {
        withAnimation {
            taskService.toggleTaskCompletion(task)
        }
    }
    
    func resetAllData() {
        taskService.resetAllTasks()
    }
}


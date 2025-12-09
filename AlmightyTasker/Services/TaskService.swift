//
//  TaskService.swift
//  AlmightyTasker
//

import Foundation
import Combine

class TaskService: ObservableObject {
    @Published var tasks: [Task] = []
    
    private let tasksKey = "AvlTaskerMighty.tasks"
    
    init() {
        loadTasks()
    }
    
    func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: tasksKey),
           let decodedTasks = try? JSONDecoder().decode([Task].self, from: data) {
            tasks = decodedTasks
        }
    }
    
    func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: tasksKey)
        }
    }
    
    func addTask(_ task: Task) {
        tasks.append(task)
        saveTasks()
    }
    
    func updateTask(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            saveTasks()
        }
    }
    
    func deleteTask(_ task: Task) {
        tasks.removeAll { $0.id == task.id }
        saveTasks()
    }
    
    func toggleTaskCompletion(_ task: Task) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index].isCompleted.toggle()
            saveTasks()
        }
    }
    
    func getTask(by id: UUID) -> Task? {
        tasks.first { $0.id == id }
    }
    
    func filterTasks(by priority: TaskPriority? = nil, isCompleted: Bool? = nil, isLocationBased: Bool? = nil) -> [Task] {
        tasks.filter { task in
            var matches = true
            
            if let priority = priority {
                matches = matches && task.priority == priority
            }
            
            if let isCompleted = isCompleted {
                matches = matches && task.isCompleted == isCompleted
            }
            
            if let isLocationBased = isLocationBased {
                matches = matches && task.isLocationBased == isLocationBased
            }
            
            return matches
        }
    }
    
    func resetAllTasks() {
        tasks.removeAll()
        UserDefaults.standard.removeObject(forKey: tasksKey)
    }
}


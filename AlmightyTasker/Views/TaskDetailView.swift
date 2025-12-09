//
//  TaskDetailView.swift
//  AlmightyTasker
//

import SwiftUI
import MapKit

struct TaskDetailView: View {
    @ObservedObject var viewModel: TaskViewModel
    @Environment(\.dismiss) var dismiss
    
    let task: Task?
    var onSave: (() -> Void)?
    
    @State private var title = ""
    @State private var description = ""
    @State private var priority: TaskPriority = .medium
    @State private var dueDate = Date()
    @State private var hasDueDate = false
    @State private var isLocationBased = false
    @State private var locationName = ""
    @State private var selectedCoordinate: CLLocationCoordinate2D?
    @State private var showingMapPicker = false
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    
    var isEditing: Bool {
        task != nil
    }
    
    var formContent: some View {
        VStack(spacing: 24) {
                        // Title
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Title")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            
                            TextField("Enter task title", text: $title)
                                .font(.system(size: 18, design: .rounded))
                                .foregroundColor(.white)
                                .padding(16)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                        }
                        
                        // Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Description")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            
                            ZStack(alignment: .topLeading) {
                                if #available(iOS 16.0, *) {
                                    TextEditor(text: $description)
                                        .font(.system(size: 16, design: .rounded))
                                        .foregroundColor(.white)
                                        .frame(height: 100)
                                        .padding(12)
                                        .scrollContentBackground(.hidden)
                                } else {
                                    TextEditor(text: $description)
                                        .font(.system(size: 16, design: .rounded))
                                        .foregroundColor(.white)
                                        .frame(height: 100)
                                        .padding(12)
                                        .opacity(0.9)
                                }
                            }
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                        
                        // Priority
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Priority")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.7))
                            
                            HStack(spacing: 12) {
                                ForEach(TaskPriority.allCases, id: \.self) { p in
                                    Button(action: { priority = p }) {
                                        Text(p.rawValue)
                                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                                            .foregroundColor(priority == p ? .white : .white.opacity(0.6))
                                            .padding(.horizontal, 16)
                                            .padding(.vertical, 10)
                                            .background(
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(priority == p ? p.color : Color.white.opacity(0.1))
                                            )
                                    }
                                }
                            }
                        }
                        
                        // Due Date
                        VStack(alignment: .leading, spacing: 8) {
                            Toggle(isOn: $hasDueDate) {
                                Text("Set Due Date")
                                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white.opacity(0.7))
                            }
                            .tint(Color(hex: "28a809"))
                            
                            if hasDueDate {
                                DatePicker("", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                                    .datePickerStyle(.graphical)
                                    .colorScheme(.dark)
                                    .tint(Color(hex: "28a809"))
                            }
                        }
                        .padding(16)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        
                        // Location Tag
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(isOn: $isLocationBased) {
                                HStack {
                                    Image(systemName: "map.fill")
                                        .foregroundColor(Color(hex: "d17305"))
                                    Text("Add Location Tag")
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white.opacity(0.7))
                                }
                            }
                            .tint(Color(hex: "d17305"))
                            
                            if isLocationBased {
                                VStack(spacing: 12) {
                                    TextField("Location name (e.g. Office, Home)", text: $locationName)
                                        .font(.system(size: 16, design: .rounded))
                                        .foregroundColor(.white)
                                        .padding(12)
                                        .background(Color.white.opacity(0.1))
                                        .cornerRadius(8)
                                    
                                    Button(action: { showingMapPicker = true }) {
                                        HStack {
                                            Image(systemName: "map.fill")
                                            Text(selectedCoordinate == nil ? "Select on Map" : "Change Location")
                                        }
                                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(12)
                                        .background(Color(hex: "d17305"))
                                        .cornerRadius(8)
                                    }
                                    
                    if let coordinate = selectedCoordinate {
                        Map(coordinateRegion: .constant(MKCoordinateRegion(
                            center: coordinate,
                            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
                        )), annotationItems: [MapAnnotationItem(coordinate: coordinate, name: locationName)]) { item in
                            MapMarker(coordinate: item.coordinate, tint: Color(hex: "d17305"))
                        }
                        .frame(height: 150)
                        .cornerRadius(8)
                        .allowsHitTesting(false)
                    }
                                }
                            }
                        }
                        .padding(16)
                        .background(Color.white.opacity(0.05))
                        .cornerRadius(12)
                        
                        // Save Button
                        Button(action: saveTask) {
                            Text(isEditing ? "Update Task" : "Create Task")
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
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .opacity(title.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)
                        
                        if isEditing {
                            Button(action: deleteTask) {
                                Text("Delete Task")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color(hex: "e6053a").opacity(0.2))
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding(20)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color(hex: "0e0e0e")
                    .ignoresSafeArea()
                
                ScrollView {
                    formContent
                }
            }
            .navigationTitle(isEditing ? "Edit Task" : "New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "e6053a"))
                }
            }
        }
        .sheet(isPresented: $showingMapPicker) {
            MapPickerView(selectedCoordinate: $selectedCoordinate, region: $region)
        }
        .onAppear {
            if let task = task {
                title = task.title
                description = task.description
                priority = task.priority
                hasDueDate = task.dueDate != nil
                if let dueDate = task.dueDate {
                    self.dueDate = dueDate
                }
                isLocationBased = task.isLocationBased
                if let location = task.location {
                    locationName = location.name
                    selectedCoordinate = location.coordinate
                    region.center = location.coordinate
                }
            }
        }
    }
    
    private func saveTask() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespaces)
        guard !trimmedTitle.isEmpty else { return }
        
        var taskLocation: TaskLocation?
        if isLocationBased, let coordinate = selectedCoordinate {
            taskLocation = TaskLocation(
                coordinate: coordinate,
                radius: 100,
                name: locationName.isEmpty ? "Location" : locationName
            )
        }
        
        if let task = task {
            let updatedTask = Task(
                id: task.id,
                title: trimmedTitle,
                description: description,
                dueDate: hasDueDate ? dueDate : nil,
                isCompleted: task.isCompleted,
                priority: priority,
                location: taskLocation,
                isLocationBased: isLocationBased,
                createdAt: task.createdAt
            )
            viewModel.updateTask(updatedTask)
        } else {
            let newTask = Task(
                title: trimmedTitle,
                description: description,
                dueDate: hasDueDate ? dueDate : nil,
                priority: priority,
                location: taskLocation,
                isLocationBased: isLocationBased
            )
            viewModel.addTask(newTask)
        }
        
        onSave?() // Notify parent to refresh
        dismiss()
    }
    
    private func deleteTask() {
        if let task = task {
            viewModel.deleteTask(task)
            dismiss()
        }
    }
}

struct MapPickerView: View {
    @Binding var selectedCoordinate: CLLocationCoordinate2D?
    @Binding var region: MKCoordinateRegion
    @Environment(\.dismiss) var dismiss
    
    @State private var mapRegion: MKCoordinateRegion
    
    init(selectedCoordinate: Binding<CLLocationCoordinate2D?>, region: Binding<MKCoordinateRegion>) {
        self._selectedCoordinate = selectedCoordinate
        self._region = region
        self._mapRegion = State(initialValue: region.wrappedValue)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Map(coordinateRegion: $mapRegion, interactionModes: .all)
                    .ignoresSafeArea()
                
                // Center pin
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: "d17305"))
                    .shadow(radius: 5)
            }
            .navigationTitle("Select Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "e6053a"))
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        selectedCoordinate = mapRegion.center
                        region = mapRegion
                        dismiss()
                    }
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(Color(hex: "28a809"))
                }
            }
        }
    }
}

struct MapAnnotationItem: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let name: String
}

#Preview {
    TaskDetailView(viewModel: TaskViewModel(), task: nil)
}


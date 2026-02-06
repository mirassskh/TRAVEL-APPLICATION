

import SwiftUI

struct TripFormView: View {
    @EnvironmentObject var viewModel: TripViewModel
    @Environment(\.dismiss) var dismiss
    
    let trip: Trip?
    
    @State private var destination: String = ""
    @State private var country: String = ""
    @State private var startDate: Date = Date()
    @State private var endDate: Date = Date().addingTimeInterval(86400 * 7)
    @State private var budget: String = ""
    @State private var spentAmount: String = ""
    @State private var description: String = ""
    @State private var priority: TripPriority = .medium
    @State private var status: TripStatus = .planning
    @State private var category: TripCategory = .leisure
    @State private var notes: String = ""
    @State private var isBookmarked: Bool = false
    
    @State private var showingValidationAlert = false
    @State private var validationMessage = ""
    
    @FocusState private var focusedField: Field?
    
    enum Field: Hashable {
        case destination, country, budget, spent, description, notes
    }
    
    var isEditMode: Bool {
        trip != nil
    }
    
    var body: some View {
        Form {
            // Basic Information
            basicInformationSection
            
            // Dates
            datesSection
            
            // Budget
            budgetSection
            
            // Classification
            classificationSection
            
            // Additional Details
            additionalDetailsSection
            
            // Actions
            actionsSection
        }
        .navigationTitle(isEditMode ? "Edit Trip" : "New Trip")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(isEditMode ? "Update" : "Save") {
                    saveTrip()
                }
                .fontWeight(.semibold)
            }
        }
        .alert("Validation Error", isPresented: $showingValidationAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(validationMessage)
        }
        .onAppear {
            loadTripData()
        }
    }
    
    // MARK: - Basic Information Section
    private var basicInformationSection: some View {
        Section("Trip Information") {
            TextField("Destination", text: $destination)
                .focused($focusedField, equals: .destination)
                .autocorrectionDisabled()
            
            TextField("Country", text: $country)
                .focused($focusedField, equals: .country)
                .autocorrectionDisabled()
            
            TextEditor(text: $description)
                .focused($focusedField, equals: .description)
                .frame(minHeight: 100)
                .overlay(
                    Group {
                        if description.isEmpty {
                            Text("Trip description...")
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(.top, 8)
                                .padding(.leading, 5)
                                .allowsHitTesting(false)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        }
                    }
                )
        }
    }
    
    // MARK: - Dates Section
    private var datesSection: some View {
        Section("Travel Dates") {
            DatePicker("Start Date", selection: $startDate, displayedComponents: [.date])
                .datePickerStyle(.compact)
            
            DatePicker("End Date", selection: $endDate, displayedComponents: [.date])
                .datePickerStyle(.compact)
            
            if endDate > startDate {
                let days = Calendar.current.dateComponents([.day], from: startDate, to: endDate).day ?? 0
                HStack {
                    Text("Duration")
                        .foregroundColor(.secondary)
                    Spacer()
                    Text("\(days) day\(days == 1 ? "" : "s")")
                        .fontWeight(.medium)
                }
            }
        }
    }
    
    // MARK: - Budget Section
    private var budgetSection: some View {
        Section("Budget") {
            HStack {
                Text("$")
                    .foregroundColor(.secondary)
                TextField("Budget", text: $budget)
                    .focused($focusedField, equals: .budget)
                    .keyboardType(.decimalPad)
            }
            
            HStack {
                Text("$")
                    .foregroundColor(.secondary)
                TextField("Spent Amount", text: $spentAmount)
                    .focused($focusedField, equals: .spent)
                    .keyboardType(.decimalPad)
            }
            
            // Budget preview
            if let budgetValue = Double(budget), budgetValue > 0 {
                let spent = Double(spentAmount) ?? 0
                let remaining = budgetValue - spent
                
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Remaining")
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("$\(Int(remaining))")
                            .fontWeight(.medium)
                            .foregroundColor(remaining >= 0 ? .green : .red)
                    }
                    
                    ProgressView(value: min(spent / budgetValue, 1.0))
                        .tint(spent > budgetValue ? .red : .blue)
                }
            }
        }
    }
    
    // MARK: - Classification Section
    private var classificationSection: some View {
        Section("Classification") {
            Picker("Priority", selection: $priority) {
                ForEach(TripPriority.allCases) { priority in
                    HStack {
                        Circle()
                            .fill(colorForPriority(priority))
                            .frame(width: 10, height: 10)
                        Text(priority.rawValue)
                    }
                    .tag(priority)
                }
            }
            .pickerStyle(.menu)
            
            Picker("Status", selection: $status) {
                ForEach(TripStatus.allCases) { status in
                    HStack {
                        Image(systemName: status.icon)
                        Text(status.rawValue)
                    }
                    .tag(status)
                }
            }
            .pickerStyle(.menu)
            
            Picker("Category", selection: $category) {
                ForEach(TripCategory.allCases) { category in
                    HStack {
                        Text(category.emoji)
                        Text(category.rawValue)
                    }
                    .tag(category)
                }
            }
            .pickerStyle(.menu)
        }
    }
    
    // MARK: - Additional Details Section
    private var additionalDetailsSection: some View {
        Section("Additional Details") {
            TextEditor(text: $notes)
                .focused($focusedField, equals: .notes)
                .frame(minHeight: 80)
                .overlay(
                    Group {
                        if notes.isEmpty {
                            Text("Notes and reminders...")
                                .foregroundColor(.gray.opacity(0.5))
                                .padding(.top, 8)
                                .padding(.leading, 5)
                                .allowsHitTesting(false)
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        }
                    }
                )
            
            Toggle("Bookmark Trip", isOn: $isBookmarked)
        }
    }
    
    // MARK: - Actions Section
    private var actionsSection: some View {
        Section {
            Button(action: saveTrip) {
                HStack {
                    Spacer()
                    Text(isEditMode ? "Update Trip" : "Create Trip")
                        .fontWeight(.semibold)
                    Spacer()
                }
            }
            
            if isEditMode {
                Button(role: .destructive, action: deleteTrip) {
                    HStack {
                        Spacer()
                        Text("Delete Trip")
                        Spacer()
                    }
                }
            }
        }
    }
    
    // MARK: - Helper Functions
    private func loadTripData() {
        guard let trip = trip else { return }
        
        destination = trip.destination
        country = trip.country
        startDate = trip.startDate
        endDate = trip.endDate
        budget = String(format: "%.0f", trip.budget)
        spentAmount = String(format: "%.0f", trip.spentAmount)
        description = trip.description
        priority = trip.priority
        status = trip.status
        category = trip.category
        notes = trip.notes
        isBookmarked = trip.isBookmarked
    }
    
    private func saveTrip() {
        // Hide keyboard
        focusedField = nil
        
        let budgetValue = Double(budget) ?? 0
        let spentValue = Double(spentAmount) ?? 0
        
        let newTrip = Trip(
            id: trip?.id ?? UUID(),
            destination: destination,
            country: country,
            startDate: startDate,
            endDate: endDate,
            budget: budgetValue,
            spentAmount: spentValue,
            description: description,
            priority: priority,
            status: status,
            category: category,
            isBookmarked: isBookmarked,
            notes: notes,
            createdAt: trip?.createdAt ?? Date(),
            updatedAt: Date()
        )
        
        // Validate
        if !newTrip.isValid() {
            validationMessage = newTrip.validationErrors().joined(separator: "\n")
            showingValidationAlert = true
            return
        }
        
        // Save or update
        if isEditMode {
            viewModel.updateTrip(newTrip)
        } else {
            viewModel.addTrip(newTrip)
        }
        
        dismiss()
    }
    
    private func deleteTrip() {
        guard let trip = trip else { return }
        viewModel.deleteTrip(trip)
        dismiss()
    }
    
    private func colorForPriority(_ priority: TripPriority) -> Color {
        switch priority {
        case .low: return .green
        case .medium: return .yellow
        case .high: return .orange
        case .urgent: return .red
        }
    }
}

#Preview {
    NavigationStack {
        TripFormView(trip: nil)
            .environmentObject(TripViewModel())
    }
}

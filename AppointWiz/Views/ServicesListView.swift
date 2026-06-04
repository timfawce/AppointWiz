//
//  ServicesListView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct ServicesListView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Service.name) private var services: [Service]
    @Query private var businesses: [BusinessProfile]

    @State private var editingService: Service?
    @State private var showAddService = false

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    private let paletteColors = ["#E8956D", "#5B8DB8", "#9B7EBD", "#D4A847", "#6BAA8E", "#C9626A", "#F07820", "#4CAF7D"]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Text("Services")
                        .font(.largeTitle.bold())
                    Spacer()
                    Button { showAddService = true } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(.white)
                            .frame(width: 36, height: 36)
                            .background(palette.primary)
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                List {
                    if services.isEmpty {
                        ContentUnavailableView("No services yet", systemImage: "book")
                    } else {
                        ForEach(services) { service in
                            Button {
                                editingService = service
                            } label: {
                                serviceRow(service)
                            }
                            .buttonStyle(.plain)
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(palette.background)
            .sheet(isPresented: $showAddService) {
                ServiceEditorSheet(colors: paletteColors) { name, desc, duration, price, color, isActive in
                    let service = Service(
                        name: name,
                        serviceDescription: desc,
                        durationMinutes: duration,
                        price: price,
                        currency: businesses.first?.currency ?? "HKD",
                        isActive: isActive,
                        color: color
                    )
                    modelContext.insert(service)
                    try? modelContext.save()
                }
            }
            .sheet(item: $editingService) { service in
                ServiceEditorSheet(
                    colors: paletteColors,
                    existing: service,
                    onSave: { name, desc, duration, price, color, isActive in
                        service.name = name
                        service.serviceDescription = desc
                        service.durationMinutes = duration
                        service.price = price
                        service.color = color
                        service.isActive = isActive
                        try? modelContext.save()
                    },
                    onDelete: {
                        modelContext.delete(service)
                        try? modelContext.save()
                    }
                )
            }
        }
    }

    private func serviceRow(_ service: Service) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hex: service.color ?? "#F07820").opacity(0.15))
                    .frame(width: 40, height: 40)
                Circle()
                    .fill(Color(hex: service.color ?? "#F07820"))
                    .frame(width: 18, height: 18)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(service.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.foreground)
                Text("\(service.durationMinutes) min")
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
                if !service.isActive {
                    Text("INACTIVE")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(palette.mutedForeground)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(palette.muted)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            Spacer()
            Text(AppFormatters.currency(service.price, symbol: currencySymbol))
                .font(.body.weight(.bold))
                .foregroundStyle(palette.primary)
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(palette.mutedForeground)
        }
        .appCard()
    }
}

struct ServiceEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let colors: [String]
    var existing: Service?
    var onSave: (String, String?, Int, Double, String, Bool) -> Void
    var onDelete: (() -> Void)?

    @State private var name = ""
    @State private var description = ""
    @State private var duration = "60"
    @State private var price = ""
    @State private var selectedColor: String
    @State private var isActive = true

    init(
        colors: [String],
        existing: Service? = nil,
        onSave: @escaping (String, String?, Int, Double, String, Bool) -> Void,
        onDelete: (() -> Void)? = nil
    ) {
        self.colors = colors
        self.existing = existing
        self.onSave = onSave
        self.onDelete = onDelete
        _selectedColor = State(initialValue: existing?.color ?? colors[0])
        if let existing {
            _name = State(initialValue: existing.name)
            _description = State(initialValue: existing.serviceDescription ?? "")
            _duration = State(initialValue: String(existing.durationMinutes))
            _price = State(initialValue: String(existing.price))
            _isActive = State(initialValue: existing.isActive)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Service Name *", text: $name)
                TextField("Description", text: $description)
                TextField("Duration (min) *", text: $duration)
                    #if os(iOS)
                    .keyboardType(.numberPad)
                    #endif
                TextField("Price *", text: $price)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                Section("Color") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                        ForEach(colors, id: \.self) { color in
                            Circle()
                                .fill(Color(hex: color))
                                .frame(width: 32, height: 32)
                                .overlay {
                                    if selectedColor == color {
                                        Circle().stroke(.primary, lineWidth: 3)
                                    }
                                }
                                .onTapGesture { selectedColor = color }
                        }
                    }
                }
                Toggle("Active", isOn: $isActive)
                if existing != nil, let onDelete {
                    Button("Delete Service", role: .destructive) {
                        onDelete()
                        dismiss()
                    }
                }
            }
            .navigationTitle(existing == nil ? "New Service" : "Edit Service")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
    }

    private func save() {
        guard let durationInt = Int(duration), durationInt > 0,
              let priceValue = Double(price), priceValue >= 0,
              !name.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        onSave(
            name.trimmingCharacters(in: .whitespaces),
            description.isEmpty ? nil : description,
            durationInt,
            priceValue,
            selectedColor,
            isActive
        )
        dismiss()
    }
}

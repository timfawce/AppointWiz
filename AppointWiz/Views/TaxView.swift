//
//  TaxView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData
import PhotosUI

struct TaxView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Appointment.startTime) private var appointments: [Appointment]
    @Query(sort: \Expense.expenseDate, order: .reverse) private var expenses: [Expense]

    @State private var section: TaxSection = .tax
    @State private var showAddExpense = false

    enum TaxSection: String, CaseIterable {
        case tax = "Tax Estimate"
        case mpf = "MPF"
        case expenses = "Expenses"
    }

    private static let expenseCategories = [
        "Transport", "Teaching Materials", "Books & References",
        "Printing & Stationery", "Internet & Phone", "Professional Development",
        "Rent / Venue", "Equipment", "Other",
    ]

    private var taxYear: (start: Date, end: Date, label: String) {
        AppDataService.hkTaxYearDates()
    }

    private var completedInTaxYear: [Appointment] {
        appointments.filter { apt in
            apt.status == .completed && apt.startTime >= taxYear.start && apt.startTime <= taxYear.end
        }
    }

    private var expensesInTaxYear: [Expense] {
        expenses.filter { $0.expenseDate >= taxYear.start && $0.expenseDate <= taxYear.end }
    }

    private var grossIncome: Double {
        completedInTaxYear.reduce(0) { $0 + $1.price }
    }

    private var totalExpenses: Double {
        expensesInTaxYear.reduce(0) { $0 + $1.amount }
    }

    private var netIncome: Double { grossIncome - totalExpenses }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tax & MPF")
                        .font(.largeTitle.bold())
                    Text("Tax Year \(taxYear.label) (Apr 1 – Mar 31)")
                        .font(.subheadline)
                        .foregroundStyle(palette.mutedForeground)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 8)

                Picker("Section", selection: $section) {
                    ForEach(TaxSection.allCases, id: \.self) { sec in
                        Text(sec.rawValue).tag(sec)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                ScrollView {
                    switch section {
                    case .tax: taxContent
                    case .mpf: mpfContent
                    case .expenses: expensesContent
                    }
                }
            }
            .background(palette.background)
            .sheet(isPresented: $showAddExpense) {
                AddExpenseSheet(categories: Self.expenseCategories)
            }
        }
    }

    private var taxContent: some View {
        let netChargeable = max(0, netIncome - TaxCalculator.hkBasicAllowance)
        let progressive = TaxCalculator.progressiveTax(netChargeable: netChargeable)
        let standard = max(0, netIncome * 0.15)
        let estimated = TaxCalculator.estimatedTax(netIncome: netIncome)

        return VStack(spacing: 12) {
            summaryCard(title: "Income Summary") {
                row("Completed sessions (\(taxYear.label))", value: fmt(grossIncome))
                row("Deductible expenses", value: "-\(fmt(totalExpenses))", valueColor: .green)
                row("Net Income", value: fmt(netIncome), bold: true)
            }
            summaryCard(title: "Tax Calculation") {
                row("Net income", value: fmt(netIncome))
                row("Basic allowance", value: "-\(fmt(TaxCalculator.hkBasicAllowance))", valueColor: .green)
                row("Net chargeable income", value: fmt(netChargeable))
                row("Progressive tax", value: fmt(progressive))
                row("Standard rate (15%)", value: fmt(standard))
                row("Estimated Tax", value: fmt(estimated), bold: true)
                Text("Lower of progressive rates and 15% standard rate applies. Basic allowance HK$132,000 (2024/25).\n⚠️ Estimate only — consult a tax professional.")
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
                    .padding(.top, 4)
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private var mpfContent: some View {
        let monthlyIncome = grossIncome / 12
        let mpf = TaxCalculator.mpfContributions(monthlyIncome: monthlyIncome)

        return VStack(spacing: 12) {
            summaryCard(title: "Monthly Income Basis") {
                row("Annual income (this tax year)", value: fmt(grossIncome))
                row("Monthly average", value: fmt(monthlyIncome))
            }
            summaryCard(title: "MPF Contributions") {
                if mpf.exempt {
                    Text("Monthly income is below HK$7,100. No mandatory MPF contribution required.")
                        .font(.caption)
                        .foregroundStyle(palette.mutedForeground)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 8)
                } else {
                    row("Relevant monthly income", value: fmt(min(monthlyIncome, TaxCalculator.mpfMaxRelevant)))
                    row("Contribution rate", value: "5%")
                    row("Monthly contribution", value: fmt(mpf.monthly))
                    row("Annual MPF", value: fmt(mpf.annual), bold: true)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private var expensesContent: some View {
        VStack(spacing: 12) {
            summaryCard(title: "This Tax Year (\(taxYear.label))") {
                row("Total expenses", value: fmt(totalExpenses), bold: true)
                row("Number of entries", value: "\(expensesInTaxYear.count)")
            }

            if expenses.isEmpty {
                Text("No expenses yet. Tap below to add one.")
                    .font(.subheadline)
                    .foregroundStyle(palette.mutedForeground)
                    .padding(.vertical, 24)
            } else {
                summaryCard(title: "All Expenses") {
                    ForEach(expenses) { expense in
                        HStack {
                            if expense.receiptData != nil {
                                StoredImageView(data: expense.receiptData)
                                    .frame(width: 36, height: 36)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                            } else {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(palette.muted)
                                    .frame(width: 36, height: 36)
                                    .overlay {
                                        Image(systemName: "doc.text")
                                            .foregroundStyle(palette.mutedForeground)
                                    }
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(expense.category)
                                    .font(.caption.weight(.semibold))
                                if let desc = expense.expenseDescription {
                                    Text(desc)
                                        .font(.caption2)
                                        .foregroundStyle(palette.mutedForeground)
                                }
                                Text(expense.expenseDate.formatted(date: .abbreviated, time: .omitted))
                                    .font(.caption2)
                                    .foregroundStyle(palette.mutedForeground)
                            }
                            Spacer()
                            Text(fmt(expense.amount))
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(palette.primary)
                            Button(role: .destructive) {
                                modelContext.delete(expense)
                                try? modelContext.save()
                            } label: {
                                Image(systemName: "trash")
                                    .foregroundStyle(palette.destructive)
                            }
                        }
                        .padding(.vertical, 6)
                    }
                }
            }

            Button {
                showAddExpense = true
            } label: {
                Label("Add Expense", systemImage: "plus")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(palette.primary)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 24)
    }

    private func summaryCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: title)
            content()
        }
        .appCard()
    }

    private func row(_ label: String, value: String, valueColor: Color? = nil, bold: Bool = false) -> some View {
        HStack {
            Text(label)
                .font(bold ? .subheadline.weight(.semibold) : .subheadline)
                .foregroundStyle(bold ? palette.foreground : palette.mutedForeground)
            Spacer()
            Text(value)
                .font(bold ? .title3.weight(.bold) : .subheadline.weight(.semibold))
                .foregroundStyle(valueColor ?? (bold ? palette.primary : palette.foreground))
        }
        .padding(.vertical, 4)
    }

    private func fmt(_ amount: Double) -> String {
        "HK$\(Int(amount.rounded()).formatted())"
    }
}

struct AddExpenseSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let categories: [String]

    @State private var category: String
    @State private var description = ""
    @State private var amount = ""
    @State private var date = Date()
    @State private var receiptItem: PhotosPickerItem?

    init(categories: [String]) {
        self.categories = categories
        _category = State(initialValue: categories[0])
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Category", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0).tag($0) }
                }
                TextField("Description", text: $description)
                TextField("Amount (HK$)", text: $amount)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                DatePicker("Date", selection: $date, displayedComponents: .date)
                PhotosPicker(selection: $receiptItem, matching: .images) {
                    Label("Receipt Photo", systemImage: "camera")
                }
            }
            .navigationTitle("New Expense")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { Task { await save() } } }
            }
        }
    }

    private func save() async {
        guard let amountValue = Double(amount), amountValue > 0 else { return }
        var receiptData: Data?
        if let receiptItem, let data = try? await receiptItem.loadTransferable(type: Data.self) {
            receiptData = data
        }
        let business = AppDataService.ensureBusiness(in: modelContext)
        let expense = Expense(
            category: category,
            expenseDescription: description.isEmpty ? nil : description,
            amount: amountValue,
            expenseDate: date,
            receiptData: receiptData,
            business: business
        )
        modelContext.insert(expense)
        try? modelContext.save()
        dismiss()
    }
}

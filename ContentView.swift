import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query private var entries: [FinanceEntry]
    
    @StateObject private var viewModel = FinanceViewModel()
    
    @State private var selectedDate = Date()
    @State private var incomeText = ""
    @State private var expenseText = ""
    @State private var savingsText = ""
    @State private var selectedCategory = "Food"
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var last7Days: [FinanceEntry] {
        viewModel.lastSevenDaysEntries(from: entries)
    }
    
    var body: some View {
        NavigationStack {
            TabView {
                enterDataView
                    .tabItem {
                        Label("Enter Data", systemImage: "square.and.pencil")
                    }
                
                viewFinanceView
                    .tabItem {
                        Label("My Finances", systemImage: "list.bullet.rectangle")
                    }
                
                insightsView
                    .tabItem {
                        Label("Insights", systemImage: "chart.bar")
                    }
            }
            .navigationTitle("Finance Tracker")
            .alert(alertMessage, isPresented: $showAlert) {
                Button("OK", role: .cancel) { }
            }
        }
    }
    
    var enterDataView: some View {
        Form {
            Section(header: Text("Enter Daily Financial Data")) {
                DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                
                TextField("Income", text: $incomeText)
                    .keyboardType(.decimalPad)
                
                TextField("Expenses", text: $expenseText)
                    .keyboardType(.decimalPad)
                
                Picker("Expense Category", selection: $selectedCategory) {
                    ForEach(viewModel.categories, id: \.self) { category in
                        Text(category)
                    }
                }
                
                TextField("Savings", text: $savingsText)
                    .keyboardType(.decimalPad)
                
                Button("Save Entry") {
                    let success = viewModel.addEntry(
                        date: selectedDate,
                        incomeText: incomeText,
                        expenseText: expenseText,
                        category: selectedCategory,
                        savingsText: savingsText,
                        context: context
                    )
                    
                    if success {
                        alertMessage = "Entry saved successfully."
                        clearFields()
                    } else {
                        alertMessage = "Please enter valid numbers."
                    }
                    
                    showAlert = true
                }
            }
        }
    }
    
    var viewFinanceView: some View {
        VStack {
            if last7Days.isEmpty {
                Spacer()
                Text("No entries for the last 7 days.")
                    .font(.headline)
                    .foregroundColor(.gray)
                Spacer()
            } else {
                List {
                    ForEach(last7Days.sorted(by: { $0.date > $1.date })) { entry in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(formatDate(entry.date))
                                .font(.headline)
                            
                            Text("Income: $\(entry.income, specifier: "%.2f")")
                            Text("Expense: $\(entry.expense, specifier: "%.2f")")
                            Text("Category: \(entry.category)")
                            Text("Savings: $\(entry.savings, specifier: "%.2f")")
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteEntry)
                }
            }
        }
        .padding(.top)
    }
    
    var insightsView: some View {
        let totalIncome = viewModel.totalIncome(from: last7Days)
        let totalExpense = viewModel.totalExpense(from: last7Days)
        let totalSavings = viewModel.totalSavings(from: last7Days)
        let avgExpense = viewModel.averageExpense(from: last7Days)
        let avgSavings = viewModel.averageSavings(from: last7Days)
        let message = viewModel.insightMessage(from: last7Days)
        
        return ScrollView {
            VStack(spacing: 20) {
                Text("How Am I Doing?")
                    .font(.largeTitle)
                    .bold()
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Last 7 Days Summary")
                        .font(.title2)
                        .bold()
                    
                    Text("Total Income: $\(totalIncome, specifier: "%.2f")")
                    Text("Total Expenses: $\(totalExpense, specifier: "%.2f")")
                    Text("Total Savings: $\(totalSavings, specifier: "%.2f")")
                    Text("Average Daily Expense: $\(avgExpense, specifier: "%.2f")")
                    Text("Average Daily Savings: $\(avgSavings, specifier: "%.2f")")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
                
                VStack(spacing: 10) {
                    Text("Insight")
                        .font(.title2)
                        .bold()
                    
                    Text(message)
                        .font(.title3)
                        .foregroundColor(.blue)
                        .multilineTextAlignment(.center)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color(.systemYellow).opacity(0.2))
                .cornerRadius(12)
            }
            .padding()
        }
    }
    
    func clearFields() {
        incomeText = ""
        expenseText = ""
        savingsText = ""
        selectedCategory = "Food"
        selectedDate = Date()
    }
    
    func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
    
    func deleteEntry(at offsets: IndexSet) {
        let sortedEntries = last7Days.sorted(by: { $0.date > $1.date })
        
        for index in offsets {
            let entry = sortedEntries[index]
            context.delete(entry)
        }
        
        do {
            try context.save()
        } catch {
            print("Delete failed")
        }
    }
}

import Foundation
import SwiftData
import Combine

class FinanceViewModel: ObservableObject {
    
    let categories = [
        "Food",
        "Entertainment",
        "Transportation",
        "Rent/Mortgage",
        "Miscellaneous"
    ]
    
    func addEntry(date: Date, incomeText: String, expenseText: String, category: String, savingsText: String, context: ModelContext) -> Bool {
        
        guard let income = Double(incomeText),
              let expense = Double(expenseText),
              let savings = Double(savingsText) else {
            return false
        }
        
        let entry = FinanceEntry(
            date: date,
            income: income,
            expense: expense,
            category: category,
            savings: savings
        )
        
        context.insert(entry)
        
        do {
            try context.save()
            return true
        } catch {
            return false
        }
    }
    
    func lastSevenDaysEntries(from entries: [FinanceEntry]) -> [FinanceEntry] {
        let sorted = entries.sorted { $0.date > $1.date }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let sevenDaysAgo = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        
        return sorted.filter {
            let entryDate = calendar.startOfDay(for: $0.date)
            return entryDate >= sevenDaysAgo && entryDate <= today
        }
    }
    
    func totalIncome(from entries: [FinanceEntry]) -> Double {
        entries.reduce(0) { $0 + $1.income }
    }
    
    func totalExpense(from entries: [FinanceEntry]) -> Double {
        entries.reduce(0) { $0 + $1.expense }
    }
    
    func totalSavings(from entries: [FinanceEntry]) -> Double {
        entries.reduce(0) { $0 + $1.savings }
    }
    
    func averageExpense(from entries: [FinanceEntry]) -> Double {
        guard !entries.isEmpty else { return 0 }
        return totalExpense(from: entries) / Double(entries.count)
    }
    
    func averageSavings(from entries: [FinanceEntry]) -> Double {
        guard !entries.isEmpty else { return 0 }
        return totalSavings(from: entries) / Double(entries.count)
    }
    
    func insightMessage(from entries: [FinanceEntry]) -> String {
        let totalIncomeValue = totalIncome(from: entries)
        let totalExpenseValue = totalExpense(from: entries)
        let totalSavingsValue = totalSavings(from: entries)

        guard totalIncomeValue > 0 else {
            return "Not enough income data to analyze."
        }

        let expensePercent = (totalExpenseValue / totalIncomeValue) * 100
        let savingsPercent = (totalSavingsValue / totalIncomeValue) * 100

        if expensePercent > 30 {
            return "You are overspending!"
        } else if savingsPercent >= 10 && savingsPercent <= 30 {
            return "You have a balanced budget!"
        } else if savingsPercent > 30 {
            return "You are saving well!"
        } else {
            return "Keep tracking your finances."
        }
    }
}

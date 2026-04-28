import Foundation
import SwiftData

@Model
class FinanceEntry {
    var date: Date
    var income: Double
    var expense: Double
    var category: String
    var savings: Double
    
    init(date: Date, income: Double, expense: Double, category: String, savings: Double) {
        self.date = date
        self.income = income
        self.expense = expense
        self.category = category
        self.savings = savings
    }
}

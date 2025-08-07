import Foundation

// MARK: - Metric Model
struct Metric: Codable {
    let category: String
    let name: String
    let key: String
    let weight: Double
    let high_value_ind: String
    let nlg_template: String
    let subjects: [String]
    let numeric_format: String
    
    init(category: String = "batting", name: String, key: String, weight: Double, high_value_ind: String, nlg_template: String, subjects: [String], numeric_format: String) {
        self.category = category
        self.name = name
        self.key = key
        self.weight = weight
        self.high_value_ind = high_value_ind
        self.nlg_template = nlg_template
        self.subjects = subjects
        self.numeric_format = numeric_format
    }
    
    var displayName: String {
        return nlg_template
    }
}

// MARK: - Split Model
struct Split: Codable {
    let key: String
    let type: String
    let value: String
    let label: String
    let weight: Double
    let requiresPosition: Bool
    
    init(key: String, type: String, value: String, label: String, weight: Double, requiresPosition: Bool) {
        self.key = key
        self.type = type
        self.value = value
        self.label = label
        self.weight = weight
        self.requiresPosition = requiresPosition
    }
}
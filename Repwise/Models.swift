import Foundation

struct Exercise: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var muscleGroup: String
    var sets: Int = 3
    var minReps: Int = 4
    var maxReps: Int = 8
}

struct WorkoutPlan: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var subtitle: String
    var weekdays: [String]
    var exercises: [Exercise]
}

struct LoggedSet: Identifiable, Codable, Hashable {
    var id = UUID()
    var exerciseName: String
    var setNumber: Int
    var weight: Double
    var reps: Int
}

struct WorkoutSession: Identifiable, Codable, Hashable {
    var id = UUID()
    var workoutName: String
    var date: Date
    var durationSeconds: Int
    var sets: [LoggedSet]

    var volume: Double {
        sets.reduce(0) { $0 + ($1.weight * Double($1.reps)) }
    }
}

struct FoodEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
    var calories: Int
    var date: Date = .now
}

struct SetDraft: Identifiable, Hashable {
    var id = UUID()
    var setNumber: Int
    var weight: String
    var reps: String
    var isDone = false
}

struct ExerciseLogDraft: Identifiable, Hashable {
    var id: UUID
    var exerciseName: String
    var targetSets: Int
    var targetRange: String
    var sets: [SetDraft]
}

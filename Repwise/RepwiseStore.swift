import Foundation
import SwiftUI

@MainActor
final class RepwiseStore: ObservableObject {
    @Published var plans: [WorkoutPlan] = []
    @Published var sessions: [WorkoutSession] = []
    @Published var foodEntries: [FoodEntry] = []
    @Published var dailyCalorieGoal: Int = 2400

    private let storageKey = "repwise.native.v1"

    private struct PersistedState: Codable {
        var plans: [WorkoutPlan]
        var sessions: [WorkoutSession]
        var foodEntries: [FoodEntry]
        var dailyCalorieGoal: Int
    }

    init() {
        load()
        if plans.isEmpty {
            plans = Self.defaultPlans
            save()
        }
    }

    static let defaultPlans: [WorkoutPlan] = [
        WorkoutPlan(
            name: "Hát · tricepsz · oldalsó delta",
            subtitle: "Húzó nap és váll",
            weekdays: ["Kedd", "Péntek"],
            exercises: [
                Exercise(name: "Overhead tricep extension", muscleGroup: "Tricepsz"),
                Exercise(name: "Single handed tricep pulldown", muscleGroup: "Tricepsz"),
                Exercise(name: "Lat pulldown", muscleGroup: "Hát"),
                Exercise(name: "Row (machine)", muscleGroup: "Hát"),
                Exercise(name: "Side delt (machine)", muscleGroup: "Oldalsó delta")
            ]
        ),
        WorkoutPlan(
            name: "Mell · bicepsz",
            subtitle: "Nyomó nap és kar",
            weekdays: ["Szerda"],
            exercises: [
                Exercise(name: "Chest press (machine)", muscleGroup: "Mell"),
                Exercise(name: "Incline press", muscleGroup: "Mell"),
                Exercise(name: "Preacher curl", muscleGroup: "Bicepsz"),
                Exercise(name: "Incline curl", muscleGroup: "Bicepsz"),
                Exercise(name: "Forearm", muscleGroup: "Alkar")
            ]
        ),
        WorkoutPlan(
            name: "Láb",
            subtitle: "Alsótest",
            weekdays: ["Csütörtök"],
            exercises: [
                Exercise(name: "Combfeszítő", muscleGroup: "Combfeszítő"),
                Exercise(name: "Combhajlító", muscleGroup: "Combhajlító"),
                Exercise(name: "Pendulum squat", muscleGroup: "Combfeszítő"),
                Exercise(name: "Vádli", muscleGroup: "Vádli")
            ]
        )
    ]

    var todayCalories: Int {
        foodEntries.filter { Calendar.current.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.calories }
    }

    var thisWeekSessions: Int {
        sessions.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear) }.count
    }

    var totalVolume: Double {
        sessions.reduce(0) { $0 + $1.volume }
    }

    func addPlan(name: String, subtitle: String) {
        plans.append(WorkoutPlan(name: name, subtitle: subtitle, weekdays: [], exercises: []))
        save()
    }

    func deletePlan(_ plan: WorkoutPlan) {
        plans.removeAll { $0.id == plan.id }
        save()
    }

    func renamePlan(_ plan: WorkoutPlan, name: String, subtitle: String, weekdays: [String]) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else { return }
        plans[index].name = name
        plans[index].subtitle = subtitle
        plans[index].weekdays = weekdays
        save()
    }

    func addExercise(to plan: WorkoutPlan, exercise: Exercise) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else { return }
        plans[index].exercises.append(exercise)
        save()
    }

    func updateExercise(in plan: WorkoutPlan, exercise: Exercise) {
        guard let planIndex = plans.firstIndex(where: { $0.id == plan.id }),
              let exerciseIndex = plans[planIndex].exercises.firstIndex(where: { $0.id == exercise.id }) else { return }
        plans[planIndex].exercises[exerciseIndex] = exercise
        save()
    }

    func deleteExercise(in plan: WorkoutPlan, exercise: Exercise) {
        guard let index = plans.firstIndex(where: { $0.id == plan.id }) else { return }
        plans[index].exercises.removeAll { $0.id == exercise.id }
        save()
    }

    func previousWeight(for exerciseName: String) -> Double? {
        sessions.sorted { $0.date > $1.date }
            .lazy
            .flatMap(\.sets)
            .first(where: { $0.exerciseName == exerciseName })?.weight
    }

    func saveSession(workoutName: String, startDate: Date, sets: [LoggedSet]) {
        guard !sets.isEmpty else { return }
        sessions.insert(
            WorkoutSession(workoutName: workoutName, date: .now,
                           durationSeconds: max(0, Int(Date.now.timeIntervalSince(startDate))), sets: sets),
            at: 0
        )
        save()
    }

    func addFood(name: String, calories: Int) {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, calories > 0 else { return }
        foodEntries.insert(FoodEntry(name: name, calories: calories), at: 0)
        save()
    }

    func deleteFood(_ entry: FoodEntry) {
        foodEntries.removeAll { $0.id == entry.id }
        save()
    }

    func updateCalorieGoal(_ value: Int) {
        dailyCalorieGoal = max(500, value)
        save()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let state = try? JSONDecoder().decode(PersistedState.self, from: data) else { return }
        plans = state.plans
        sessions = state.sessions
        foodEntries = state.foodEntries
        dailyCalorieGoal = state.dailyCalorieGoal
    }

    private func save() {
        let state = PersistedState(plans: plans, sessions: sessions,
                                   foodEntries: foodEntries, dailyCalorieGoal: dailyCalorieGoal)
        guard let data = try? JSONEncoder().encode(state) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

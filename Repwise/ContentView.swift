import SwiftUI
import Charts

enum RWTab: Hashable {
    case overview, plan, workout, progress, history
}

struct ContentView: View {
    @State private var selectedTab: RWTab = .overview

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(selectedTab: $selectedTab)
                .tabItem { Label("Áttekintés", systemImage: "square.grid.2x2.fill") }
                .tag(RWTab.overview)
            PlanListView()
                .tabItem { Label("Terv", systemImage: "list.bullet.rectangle.portrait") }
                .tag(RWTab.plan)
            WorkoutView()
                .tabItem { Label("Edzés", systemImage: "figure strengthtraining.traditional") }
                .tag(RWTab.workout)
            ProgressViewScreen()
                .tabItem { Label("Progress", systemImage: "chart.xyaxis.line") }
                .tag(RWTab.progress)
            HistoryView()
                .tabItem { Label("Napló", systemImage: "clock.arrow.circlepath") }
                .tag(RWTab.history)
        }
        .tint(.rwLime)
        .toolbarBackground(Color.rwSurface, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

struct DashboardView: View {
    @EnvironmentObject private var store: RepwiseStore
    @Binding var selectedTab: RWTab
    @State private var showNutrition = false

    private var nextPlan: WorkoutPlan? {
        let dayNames = ["Vasárnap", "Hétfő", "Kedd", "Szerda", "Csütörtök", "Péntek", "Szombat"]
        let todayIndex = Calendar.current.component(.weekday, from: .now) - 1
        for offset in 0..<7 {
            let day = dayNames[(todayIndex + offset) % 7]
            if let plan = store.plans.first(where: { $0.weekdays.contains(day) }) { return plan }
        }
        return store.plans.first
    }
    private let weekDayLabels: [(label: String, weekday: Int)] = [("H", 2), ("K", 3), ("Sze", 4), ("Cs", 5), ("P", 6), ("Szo", 7), ("V", 1)]
    private var loggedWeekdays: Set<Int> {
        Set(store.sessions
            .filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .weekOfYear) }
            .map { Calendar.current.component(.weekday, from: $0.date) })
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    HStack(spacing: 12) {
                        metricCard(value: "\(store.thisWeekSessions)", label: "Edzés ezen a héten", icon: "flame.fill")
                        metricCard(value: store.totalVolume >= 1000 ? String(format: "%.1fk", store.totalVolume / 1000) : String(Int(store.totalVolume)), label: "Összvolumen · kg", icon: "scalemass.fill")
                    }
                    if let plan = nextPlan {
                        RWCard {
                            VStack(alignment: .leading, spacing: 15) {
                                HStack {
                                    Text("KÖVETKEZŐ EDZÉS").font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(1.5).foregroundStyle(Color.rwLime)
                                    Spacer()
                                    Text("\(plan.exercises.count) gyakorlat").font(.system(size: 11, weight: .medium)).foregroundStyle(Color.rwMuted)
                                }
                                Text(plan.name).font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(.white)
                                Text(plan.subtitle).font(.system(size: 13)).foregroundStyle(Color.rwMuted)
                                HStack(spacing: 7) {
                                    ForEach(plan.weekdays, id: \.self) { day in
                                        Text(day).font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.rwLime)
                                            .padding(.horizontal, 10).padding(.vertical, 7)
                                            .background(Color.rwLime.opacity(0.10), in: Capsule())
                                    }
                                }
                                RWPrimaryButton(title: "Edzés indítása", icon: "play.fill") { selectedTab = .workout }
                            }
                        }
                    }
                    RWCard {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("NAPI KALÓRIA").font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(1.5).foregroundStyle(Color.rwMuted)
                                    Text("\(store.todayCalories) / \(store.dailyCalorieGoal) kcal").font(.system(size: 22, weight: .bold, design: .rounded)).foregroundStyle(.white)
                                }
                                Spacer()
                                ZStack {
                                    Circle().stroke(Color.white.opacity(0.08), lineWidth: 7)
                                    Circle().trim(from: 0, to: min(Double(store.todayCalories) / Double(max(1, store.dailyCalorieGoal)), 1))
                                        .stroke(Color.rwLime, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                                        .rotationEffect(.degrees(-90))
                                        .animation(.spring(response: 0.7, dampingFraction: 0.8), value: store.todayCalories)
                                    Image(systemName: "bolt.fill").font(.system(size: 14, weight: .bold)).foregroundStyle(Color.rwLime)
                                }.frame(width: 48, height: 48)
                            }
                            RWProgressBar(progress: Double(store.todayCalories) / Double(max(1, store.dailyCalorieGoal)))
                            Button { showNutrition = true } label: {
                                HStack { Text("Táplálkozás megnyitása"); Spacer(); Image(systemName: "arrow.up.right") }
                                    .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.rwLime)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    RWSectionTitle(title: "Heti fókusz", trailing: "KÖVETKEZETESSÉG")
                    HStack(spacing: 8) {
                        ForEach(weekDayLabels.indices, id: \.self) { index in
                            let day = weekDayLabels[index]
                            let completed = loggedWeekdays.contains(day.weekday)
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle().fill(completed ? Color.rwLime : Color.rwSurfaceRaised)
                                    if completed {
                                        Image(systemName: "checkmark").font(.system(size: 12, weight: .black)).foregroundStyle(Color.rwBackground)
                                    }
                                }.frame(height: 34)
                                Text(day.label).font(.system(size: 10, weight: .medium)).foregroundStyle(Color.rwMuted)
                            }.frame(maxWidth: .infinity)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .background(Color.rwBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showNutrition) { NutritionView() }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 5) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)).uppercased())
                    .font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.3).foregroundStyle(Color.rwMuted)
                Text("Építsd a\nprogresszt.")
                    .font(.system(size: 34, weight: .bold, design: .rounded)).foregroundStyle(.white).lineSpacing(-3)
            }
            Spacer()
            ZStack {
                RoundedRectangle(cornerRadius: 16).fill(Color.rwLime).frame(width: 48, height: 48)
                Image(systemName: "dumbbell.fill").font(.system(size: 21, weight: .bold)).foregroundStyle(Color.rwBackground)
            }
        }
    }

    private func metricCard(value: String, label: String, icon: String) -> some View {
        RWCard {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: icon).foregroundStyle(Color.rwLime).font(.system(size: 16, weight: .semibold))
                Text(value).font(.system(size: 25, weight: .bold, design: .rounded)).foregroundStyle(.white)
                Text(label).font(.system(size: 11, weight: .medium)).foregroundStyle(Color.rwMuted).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct PlanListView: View {
    @EnvironmentObject private var store: RepwiseStore
    @State private var showNewPlan = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    pageHeader(title: "Edzéstervek", eyebrow: "A TE RENDSZERED")
                    ForEach(store.plans) { plan in
                        NavigationLink(destination: PlanDetailView(planID: plan.id)) {
                            RWCard {
                                VStack(alignment: .leading, spacing: 13) {
                                    HStack {
                                        Text(plan.name).font(.system(size: 18, weight: .bold, design: .rounded)).foregroundStyle(.white)
                                        Spacer()
                                        Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .bold)).foregroundStyle(Color.rwLime)
                                    }
                                    Text(plan.subtitle).font(.system(size: 12)).foregroundStyle(Color.rwMuted)
                                    HStack(spacing: 7) {
                                        Label("\(plan.exercises.count) gyakorlat", systemImage: "dumbbell")
                                        Text("·")
                                        Text(plan.weekdays.isEmpty ? "Nincs nap beállítva" : plan.weekdays.joined(separator: " / "))
                                    }.font(.system(size: 11, weight: .medium)).foregroundStyle(Color.rwMuted)
                                    HStack(spacing: 5) {
                                        ForEach(0..<min(plan.exercises.count, 5), id: \.self) { _ in
                                            Capsule().fill(Color.rwLime.opacity(0.75)).frame(width: 22, height: 4)
                                        }
                                    }
                                }
                            }
                        }.buttonStyle(.plain)
                    }
                    Button { showNewPlan = true } label: {
                        Label("Új edzésterv létrehozása", systemImage: "plus.circle.fill")
                            .font(.system(size: 14, weight: .bold)).foregroundStyle(Color.rwLime)
                            .frame(maxWidth: .infinity).padding(.vertical, 17)
                            .background(Color.rwSurface, in: RoundedRectangle(cornerRadius: 17))
                    }.buttonStyle(.plain)
                }.padding(18)
            }
            .background(Color.rwBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showNewPlan) { PlanEditorSheet() }
        }
    }
}

struct PlanDetailView: View {
    @EnvironmentObject private var store: RepwiseStore
    let planID: UUID
    @State private var showAddExercise = false
    @State private var editingExercise: Exercise?
    @State private var showPlanEditor = false

    private var plan: WorkoutPlan? { store.plans.first(where: { $0.id == planID }) }

    var body: some View {
        ScrollView {
            if let plan {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("EDZÉSTERV").font(.system(size: 10, weight: .heavy)).tracking(1.5).foregroundStyle(Color.rwLime)
                        Text(plan.name).font(.system(size: 27, weight: .bold, design: .rounded)).foregroundStyle(.white)
                        Text(plan.subtitle).font(.system(size: 13)).foregroundStyle(Color.rwMuted)
                    }
                    HStack {
                        Label("3 sorozat", systemImage: "repeat")
                        Spacer()
                        Label("4–8 ismétlés", systemImage: "target")
                    }.font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.rwLime)
                    RWSectionTitle(title: "Gyakorlatok", trailing: "\(plan.exercises.count) DB")
                    ForEach(plan.exercises.indices, id: \.self) { index in
                        let exercise = plan.exercises[index]
                        Button { editingExercise = exercise } label: {
                            HStack(spacing: 13) {
                                Text(String(format: "%02d", index + 1)).font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(Color.rwLime)
                                    .frame(width: 34, height: 34).background(Color.rwLime.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(exercise.name).font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                                    Text(exercise.muscleGroup).font(.system(size: 11)).foregroundStyle(Color.rwMuted)
                                }
                                Spacer()
                                Text("\(exercise.sets) × \(exercise.minReps)–\(exercise.maxReps)").font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundStyle(Color.rwMuted)
                            }
                            .padding(14).background(Color.rwSurface, in: RoundedRectangle(cornerRadius: 16))
                        }.buttonStyle(.plain)
                        .contextMenu { Button(role: .destructive) { store.deleteExercise(in: plan, exercise: exercise) } label: { Label("Gyakorlat törlése", systemImage: "trash") } }
                    }
                    RWPrimaryButton(title: "Gyakorlat hozzáadása", icon: "plus") { showAddExercise = true }
                    Button { showPlanEditor = true } label: {
                        Label("Edzésterv adatainak szerkesztése", systemImage: "slider.horizontal.3")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(Color.rwMuted).frame(maxWidth: .infinity).padding(.vertical, 12)
                    }.buttonStyle(.plain)
                    Button(role: .destructive) { store.deletePlan(plan) } label: {
                        Label("Edzésterv törlése", systemImage: "trash").font(.system(size: 13, weight: .semibold)).foregroundStyle(.red.opacity(0.85)).frame(maxWidth: .infinity).padding(.vertical, 8)
                    }.buttonStyle(.plain)
                }.padding(18)
            } else {
                emptyState("Az edzésterv nem található.", icon: "dumbbell")
            }
        }
        .background(Color.rwBackground.ignoresSafeArea())
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showAddExercise) { if let plan { ExerciseEditorSheet(plan: plan, exercise: nil) } }
        .sheet(item: $editingExercise) { exercise in if let plan { ExerciseEditorSheet(plan: plan, exercise: exercise) } }
        .sheet(isPresented: $showPlanEditor) { if let plan { PlanEditorSheet(plan: plan) } }
    }
}

struct PlanEditorSheet: View {
    @EnvironmentObject private var store: RepwiseStore
    @Environment(\.dismiss) private var dismiss
    let plan: WorkoutPlan?
    @State private var name: String
    @State private var subtitle: String
    @State private var days: Set<String>
    private let allDays = ["Hétfő", "Kedd", "Szerda", "Csütörtök", "Péntek", "Szombat", "Vasárnap"]

    init(plan: WorkoutPlan? = nil) {
        self.plan = plan
        _name = State(initialValue: plan?.name ?? "")
        _subtitle = State(initialValue: plan?.subtitle ?? "")
        _days = State(initialValue: Set(plan?.weekdays ?? []))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Edzésterv") {
                    TextField("Név", text: $name)
                    TextField("Rövid leírás", text: $subtitle)
                }
                Section("Edzésnapok") {
                    ForEach(allDays, id: \.self) { day in
                        Toggle(day, isOn: Binding(get: { days.contains(day) }, set: { isOn in
                            if isOn { days.insert(day) } else { days.remove(day) }
                        }))
                    }
                }
            }
            .scrollContentBackground(.hidden).background(Color.rwBackground)
            .navigationTitle(plan == nil ? "Új edzésterv" : "Szerkesztés")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Mégse") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Mentés") {
                        if let plan { store.renamePlan(plan, name: name, subtitle: subtitle, weekdays: allDays.filter { days.contains($0) }) }
                        else { store.addPlan(name: name, subtitle: subtitle); if let newPlan = store.plans.last { store.renamePlan(newPlan, name: name, subtitle: subtitle, weekdays: allDays.filter { days.contains($0) }) } }
                        dismiss()
                    }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

struct ExerciseEditorSheet: View {
    @EnvironmentObject private var store: RepwiseStore
    @Environment(\.dismiss) private var dismiss
    let plan: WorkoutPlan
    let exercise: Exercise?
    @State private var name: String
    @State private var muscleGroup: String
    @State private var sets: Int
    @State private var minReps: Int
    @State private var maxReps: Int

    init(plan: WorkoutPlan, exercise: Exercise?) {
        self.plan = plan
        self.exercise = exercise
        _name = State(initialValue: exercise?.name ?? "")
        _muscleGroup = State(initialValue: exercise?.muscleGroup ?? "")
        _sets = State(initialValue: exercise?.sets ?? 3)
        _minReps = State(initialValue: exercise?.minReps ?? 4)
        _maxReps = State(initialValue: exercise?.maxReps ?? 8)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Gyakorlat") {
                    TextField("Gyakorlat neve", text: $name)
                    TextField("Izomcsoport", text: $muscleGroup)
                }
                Section("Sorozat és ismétlés") {
                    Stepper("Sorozatok: \(sets)", value: $sets, in: 1...10)
                    Stepper("Minimum ismétlés: \(minReps)", value: $minReps, in: 1...30)
                    Stepper("Maximum ismétlés: \(maxReps)", value: $maxReps, in: minReps...30)
                }
            }
            .scrollContentBackground(.hidden).background(Color.rwBackground)
            .navigationTitle(exercise == nil ? "Új gyakorlat" : "Gyakorlat szerkesztése")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Mégse") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Mentés") {
                        let item = Exercise(id: exercise?.id ?? UUID(), name: name, muscleGroup: muscleGroup,
                                            sets: sets, minReps: minReps, maxReps: max(maxReps, minReps))
                        if exercise == nil { store.addExercise(to: plan, exercise: item) }
                        else { store.updateExercise(in: plan, exercise: item) }
                        dismiss()
                    }.disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }.preferredColorScheme(.dark)
    }
}

struct WorkoutView: View {
    @EnvironmentObject private var store: RepwiseStore
    @State private var selectedPlanID: UUID?
    @State private var drafts: [ExerciseLogDraft] = []
    @State private var startDate = Date()
    @State private var showSaved = false
    @State private var showEmptyAlert = false

    private var selectedPlan: WorkoutPlan? { store.plans.first(where: { $0.id == selectedPlanID }) }
    private var completedCount: Int { drafts.flatMap(\.sets).filter(\.isDone).count }
    private var totalCount: Int { drafts.reduce(0) { $0 + $1.sets.count } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    pageHeader(title: "Edzés", eyebrow: "MUNKAMENET")
                    if store.plans.isEmpty {
                        RWCard { emptyState("Nincs edzésterved. Hozz létre egyet a Terv fülön.", icon: "dumbbell") }
                    } else {
                        planPicker
                        if let plan = selectedPlan {
                            RWCard {
                                HStack {
                                    VStack(alignment: .leading, spacing: 5) {
                                        Text("MAI MUNKAMENET").font(.system(size: 10, weight: .heavy)).tracking(1.3).foregroundStyle(Color.rwLime)
                                        Text(plan.name).font(.system(size: 18, weight: .bold, design: .rounded)).foregroundStyle(.white)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 4) {
                                        Text("\(completedCount)/\(totalCount)").font(.system(size: 20, weight: .bold, design: .rounded)).foregroundStyle(Color.rwLime)
                                        Text("kész sorozat").font(.system(size: 10, weight: .medium)).foregroundStyle(Color.rwMuted)
                                    }
                                }
                                .padding(.bottom, 13)
                                RWProgressBar(progress: totalCount == 0 ? 0 : Double(completedCount) / Double(totalCount))
                            }
                            ForEach($drafts) { $exercise in
                                RWCard {
                                    VStack(alignment: .leading, spacing: 13) {
                                        HStack(alignment: .top) {
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(exercise.exerciseName).font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                                                Text("Cél: \(exercise.targetSets) × \(exercise.targetRange)").font(.system(size: 11)).foregroundStyle(Color.rwMuted)
                                            }
                                            Spacer()
                                            Text("\(exercise.sets.filter(\.isDone).count)/\(exercise.sets.count)")
                                                .font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundStyle(Color.rwLime)
                                        }
                                        HStack {
                                            Text("SZETT").frame(width: 40, alignment: .leading)
                                            Text("SÚLY · KG").frame(maxWidth: .infinity)
                                            Text("ISM.").frame(width: 65)
                                            Text("KÉSZ").frame(width: 42)
                                        }.font(.system(size: 9, weight: .heavy)).tracking(0.8).foregroundStyle(Color.rwMuted)
                                        ForEach($exercise.sets) { $set in
                                            HStack(spacing: 8) {
                                                Text(String(format: "%02d", set.setNumber)).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(Color.rwMuted).frame(width: 40, alignment: .leading)
                                                TextField("0", text: $set.weight).keyboardType(.decimalPad)
                                                    .font(.system(size: 14, weight: .semibold, design: .monospaced)).multilineTextAlignment(.center)
                                                    .padding(.vertical, 9).background(Color.rwSurfaceRaised, in: RoundedRectangle(cornerRadius: 9))
                                                TextField("0", text: $set.reps).keyboardType(.numberPad)
                                                    .font(.system(size: 14, weight: .semibold, design: .monospaced)).multilineTextAlignment(.center)
                                                    .frame(width: 65).padding(.vertical, 9).background(Color.rwSurfaceRaised, in: RoundedRectangle(cornerRadius: 9))
                                                Button { withAnimation(.spring(response: 0.3)) { set.isDone.toggle() } } label: {
                                                    Image(systemName: set.isDone ? "checkmark.circle.fill" : "circle")
                                                        .font(.system(size: 22)).foregroundStyle(set.isDone ? Color.rwLime : Color.rwMuted)
                                                        .frame(width: 42)
                                                }.buttonStyle(.plain)
                                            }
                                        }
                                    }
                                }
                            }
                            RWPrimaryButton(title: "Edzés befejezése", icon: "checkmark") { finishWorkout() }
                                .padding(.top, 3)
                        }
                    }
                }.padding(18).padding(.bottom, 25)
            }
            .background(Color.rwBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .onAppear { selectInitialPlan() }
            .onChange(of: selectedPlanID) { _ in resetDrafts() }
            .alert("Edzés elmentve", isPresented: $showSaved) { Button("Rendben", role: .cancel) { resetDrafts() } } message: { Text("A teljesített sorozatok bekerültek az edzésnaplóba.") }
            .alert("Nincs rögzített sorozat", isPresented: $showEmptyAlert) { Button("Rendben", role: .cancel) {} } message: { Text("Jelölj késznek legalább egy sorozatot a mentéshez.") }
        }
    }

    private var planPicker: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text("VÁLASSZ EDZÉSTERVET").font(.system(size: 10, weight: .heavy)).tracking(1.3).foregroundStyle(Color.rwMuted)
            Menu {
                ForEach(store.plans) { plan in
                    Button(plan.name) { selectedPlanID = plan.id }
                }
            } label: {
                HStack {
                    Text(selectedPlan?.name ?? "Edzésterv kiválasztása").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                    Spacer()
                    Image(systemName: "chevron.down").foregroundStyle(Color.rwLime)
                }.padding(15).background(Color.rwSurface, in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private func selectInitialPlan() {
        if selectedPlanID == nil { selectedPlanID = store.plans.first?.id }
        if drafts.isEmpty { resetDrafts() }
    }

    private func resetDrafts() {
        guard let plan = selectedPlan else { drafts = []; return }
        startDate = .now
        drafts = plan.exercises.map { exercise in
            let previous = store.previousWeight(for: exercise.name).map { $0.compactWeight } ?? ""
            return ExerciseLogDraft(id: exercise.id, exerciseName: exercise.name,
                                    targetSets: exercise.sets,
                                    targetRange: "\(exercise.minReps)–\(exercise.maxReps)",
                                    sets: (1...exercise.sets).map { SetDraft(setNumber: $0, weight: previous, reps: "", isDone: false) })
        }
    }

    private func finishWorkout() {
        guard let plan = selectedPlan else { return }
        let logged = drafts.flatMap { exercise in
            exercise.sets.filter(\.isDone).compactMap { set -> LoggedSet? in
                guard let weight = Double(set.weight.replacingOccurrences(of: ",", with: ".")),
                      let reps = Int(set.reps), weight >= 0, reps > 0 else { return nil }
                return LoggedSet(exerciseName: exercise.exerciseName, setNumber: set.setNumber, weight: weight, reps: reps)
            }
        }
        guard !logged.isEmpty else { showEmptyAlert = true; return }
        store.saveSession(workoutName: plan.name, startDate: startDate, sets: logged)
        showSaved = true
    }
}

struct ProgressViewScreen: View {
    @EnvironmentObject private var store: RepwiseStore

    private var chartSessions: [WorkoutSession] { Array(store.sessions.sorted { $0.date < $1.date }.suffix(12)) }
private var topLifts: [(name: String, weight: Double)] {
    let allSets = store.sessions.flatMap { $0.sets }
    let grouped = Dictionary(grouping: allSets, by: { $0.exerciseName })

    var results: [(name: String, weight: Double)] = []

    for (name, sets) in grouped {
        var maxWeight = 0.0
        for set in sets {
            maxWeight = max(maxWeight, set.weight)
        }
        results.append((name: name, weight: maxWeight))
    }

    results.sort { $0.weight > $1.weight }
    return Array(results.prefix(3))
}

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    pageHeader(title: "Progress", eyebrow: "LÁTHATÓ FEJLŐDÉS")
                    HStack(spacing: 10) {
                        smallStat(title: "EDZÉSEK", value: "\(store.sessions.count)")
                        smallStat(title: "ÖSSZVOLUMEN", value: store.totalVolume >= 1000 ? String(format: "%.1fk", store.totalVolume / 1000) : "\(Int(store.totalVolume))")
                    }
                    RWCard {
                        VStack(alignment: .leading, spacing: 12) {
                            RWSectionTitle(title: "Edzésvolumen", trailing: "KG × ISMÉTLÉS")
                            if chartSessions.isEmpty {
                                emptyState("A grafikon az első elmentett edzés után jelenik meg.", icon: "chart.area")
                            } else {
                                Chart {
                                    ForEach(chartSessions) { session in
                                        AreaMark(x: .value("Dátum", session.date), y: .value("Volumen", session.volume))
                                            .foregroundStyle(LinearGradient(colors: [.rwLime.opacity(0.35), .rwLime.opacity(0.01)], startPoint: .top, endPoint: .bottom))
                                            .interpolationMethod(.catmullRom)
                                        LineMark(x: .value("Dátum", session.date), y: .value("Volumen", session.volume))
                                            .foregroundStyle(Color.rwLime).lineStyle(StrokeStyle(lineWidth: 2.5))
                                            .interpolationMethod(.catmullRom)
                                        PointMark(x: .value("Dátum", session.date), y: .value("Volumen", session.volume))
                                            .foregroundStyle(Color.rwLime)
                                    }
                                }
                                .chartXAxis { AxisMarks(values: .automatic(desiredCount: 4)) { _ in AxisGridLine().foregroundStyle(Color.white.opacity(0.06)); AxisValueLabel().foregroundStyle(Color.rwMuted) } }
                                .chartYAxis { AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { _ in AxisGridLine().foregroundStyle(Color.white.opacity(0.06)); AxisValueLabel().foregroundStyle(Color.rwMuted) } }
                                .frame(height: 190)
                            }
                        }
                    }
                    RWCard {
                        VStack(alignment: .leading, spacing: 14) {
                            RWSectionTitle(title: "Erőrekordok", trailing: "TOP 3")
                            if topLifts.isEmpty { emptyState("Rögzíts edzést a rekordok követéséhez.", icon: "trophy") }
                            ForEach(topLifts.indices, id: \.self) { index in
                                let lift = topLifts[index]
                                HStack(spacing: 12) {
                                    Text("0\(index + 1)").font(.system(size: 12, weight: .heavy, design: .monospaced)).foregroundStyle(Color.rwLime)
                                    Text(lift.name).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                                    Spacer()
                                    Text("\(lift.weight.compactWeight) kg").font(.system(size: 13, weight: .bold, design: .monospaced)).foregroundStyle(Color.rwLime)
                                }
                                if index < topLifts.count - 1 { Divider().overlay(Color.rwLine) }
                            }
                        }
                    }
                }.padding(18)
            }
            .background(Color.rwBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func smallStat(title: String, value: String) -> some View {
        RWCard {
            VStack(alignment: .leading, spacing: 7) {
                Text(title).font(.system(size: 9, weight: .heavy)).tracking(1).foregroundStyle(Color.rwMuted)
                Text(value).font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(.white)
            }
        }
    }
}

struct HistoryView: View {
    @EnvironmentObject private var store: RepwiseStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    pageHeader(title: "Edzésnapló", eyebrow: "MINDEN TELJESÍTMÉNY SZÁMÍT")
                    if store.sessions.isEmpty {
                        RWCard { emptyState("Az első befejezett edzésed itt fog megjelenni.", icon: "calendar") }
                    } else {
                        ForEach(store.sessions.sorted { $0.date > $1.date }) { session in
                            NavigationLink(destination: SessionDetailView(session: session)) {
                                RWCard {
                                    HStack(alignment: .center, spacing: 12) {
                                        VStack(spacing: 2) {
                                            Text(session.date.formatted(.dateTime.day())).font(.system(size: 20, weight: .bold, design: .rounded))
                                            Text(session.date.formatted(.dateTime.month(.abbreviated)).uppercased()).font(.system(size: 9, weight: .heavy)).tracking(1)
                                        }.foregroundStyle(Color.rwLime).frame(width: 45, height: 52).background(Color.rwLime.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
                                        VStack(alignment: .leading, spacing: 5) {
                                            Text(session.workoutName).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                                            Text("\(session.sets.count) sorozat · \(session.durationSeconds / 60) perc").font(.system(size: 11)).foregroundStyle(Color.rwMuted)
                                        }
                                        Spacer()
                                        VStack(alignment: .trailing, spacing: 4) {
                                            Text("\(Int(session.volume))").font(.system(size: 17, weight: .bold, design: .rounded)).foregroundStyle(Color.rwLime)
                                            Text("kg volumen").font(.system(size: 9, weight: .medium)).foregroundStyle(Color.rwMuted)
                                        }
                                    }
                                }
                            }.buttonStyle(.plain)
                        }
                    }
                }.padding(18)
            }
            .background(Color.rwBackground.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

private struct SessionExerciseGroup: Identifiable {
    let name: String
    let sets: [LoggedSet]
    var id: String { name }
}

struct SessionDetailView: View {
    let session: WorkoutSession
    private var grouped: [SessionExerciseGroup] {
        let dictionary = Dictionary(grouping: session.sets, by: \.exerciseName)
        return dictionary.keys.sorted().map { SessionExerciseGroup(name: $0, sets: dictionary[$0] ?? []) }
    }
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(session.date.formatted(date: .long, time: .shortened)).font(.system(size: 11, weight: .medium)).foregroundStyle(Color.rwMuted)
                    Text(session.workoutName).font(.system(size: 25, weight: .bold, design: .rounded)).foregroundStyle(.white)
                }
                HStack(spacing: 10) {
                    detailMetric("VOLUMEN", "\(Int(session.volume)) kg")
                    detailMetric("SOROZAT", "\(session.sets.count)")
                    detailMetric("IDŐ", "\(session.durationSeconds / 60) perc")
                }
                ForEach(grouped) { group in
                    RWCard {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(group.name).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                            ForEach(group.sets.sorted { $0.setNumber < $1.setNumber }) { set in
                                HStack {
                                    Text("\(set.setNumber). sorozat").foregroundStyle(Color.rwMuted)
                                    Spacer()
                                    Text("\(set.weight.compactWeight) kg × \(set.reps)").foregroundStyle(Color.rwLime).fontWeight(.semibold)
                                }.font(.system(size: 12, design: .monospaced))
                            }
                        }
                    }
                }
            }.padding(18)
        }.background(Color.rwBackground.ignoresSafeArea()).navigationBarTitleDisplayMode(.inline)
    }
    private func detailMetric(_ title: String, _ value: String) -> some View {
        RWCard { VStack(alignment: .leading, spacing: 6) { Text(title).font(.system(size: 9, weight: .heavy)).foregroundStyle(Color.rwMuted); Text(value).font(.system(size: 15, weight: .bold, design: .rounded)).foregroundStyle(.white) } }
    }
}

struct NutritionView: View {
    @EnvironmentObject private var store: RepwiseStore
    @Environment(\.dismiss) private var dismiss
    @State private var showAddFood = false
    @State private var goalText = ""
    @State private var editingGoal = false

    private var todayEntries: [FoodEntry] { store.foodEntries.filter { Calendar.current.isDateInToday($0.date) } }
    private var progress: Double { Double(store.todayCalories) / Double(max(1, store.dailyCalorieGoal)) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    RWCard {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text("MAI BEVITEL").font(.system(size: 10, weight: .heavy)).tracking(1.4).foregroundStyle(Color.rwMuted)
                                    Text("\(store.todayCalories)").font(.system(size: 38, weight: .bold, design: .rounded)).foregroundStyle(.white)
                                    Text("/ \(store.dailyCalorieGoal) kcal").font(.system(size: 13, weight: .medium)).foregroundStyle(Color.rwMuted)
                                }
                                Spacer()
                                ZStack {
                                    Circle().stroke(Color.white.opacity(0.08), lineWidth: 10)
                                    Circle().trim(from: 0, to: min(progress, 1)).stroke(Color.rwLime, style: StrokeStyle(lineWidth: 10, lineCap: .round)).rotationEffect(.degrees(-90))
                                        .animation(.spring(response: 0.6), value: store.todayCalories)
                                    Text("\(Int(progress * 100))%").font(.system(size: 14, weight: .bold, design: .rounded)).foregroundStyle(Color.rwLime)
                                }.frame(width: 76, height: 76)
                            }
                            RWProgressBar(progress: progress)
                            Button { goalText = String(store.dailyCalorieGoal); editingGoal = true } label: {
                                Label("Napi cél módosítása", systemImage: "slider.horizontal.3").font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.rwLime)
                            }.buttonStyle(.plain)
                        }
                    }
                    HStack {
                        RWSectionTitle(title: "Mai étkezések", trailing: "\(todayEntries.count) TÉTEL")
                        Spacer()
                        Button { showAddFood = true } label: { Image(systemName: "plus").font(.system(size: 13, weight: .bold)).foregroundStyle(Color.rwBackground).frame(width: 31, height: 31).background(Color.rwLime, in: Circle()) }.buttonStyle(.plain)
                    }
                    if todayEntries.isEmpty {
                        RWCard { emptyState("Adj hozzá egy ételt a napi kalóriáid követéséhez.", icon: "fork.knife") }
                    } else {
                        ForEach(todayEntries) { entry in
                            HStack(spacing: 12) {
                                Image(systemName: "leaf.fill").foregroundStyle(Color.rwLime).frame(width: 35, height: 35).background(Color.rwLime.opacity(0.1), in: RoundedRectangle(cornerRadius: 10))
                                Text(entry.name).font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                                Spacer()
                                Text("\(entry.calories) kcal").font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundStyle(Color.rwLime)
                                Button(role: .destructive) { store.deleteFood(entry) } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Color.rwMuted) }.buttonStyle(.plain)
                            }.padding(13).background(Color.rwSurface, in: RoundedRectangle(cornerRadius: 15))
                        }
                    }
                }.padding(18)
            }
            .background(Color.rwBackground.ignoresSafeArea())
            .navigationTitle("Táplálkozás")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Kész") { dismiss() }.foregroundStyle(Color.rwLime) } }
            .sheet(isPresented: $showAddFood) { AddFoodSheet() }
            .alert("Napi kalóriacél", isPresented: $editingGoal) {
                TextField("kcal", text: $goalText).keyboardType(.numberPad)
                Button("Mégse", role: .cancel) {}
                Button("Mentés") { if let value = Int(goalText) { store.updateCalorieGoal(value) } }
            } message: { Text("Állítsd be a napi célodat kcal-ban.") }
        }.preferredColorScheme(.dark)
    }
}

struct AddFoodSheet: View {
    @EnvironmentObject private var store: RepwiseStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var calories = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Étel vagy ital") { TextField("Pl. zabkása", text: $name) }
                Section("Energia") { TextField("Kalória (kcal)", text: $calories).keyboardType(.numberPad) }
            }
            .scrollContentBackground(.hidden).background(Color.rwBackground)
            .navigationTitle("Étel hozzáadása")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Mégse") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Hozzáadás") { if let value = Int(calories) { store.addFood(name: name, calories: value) }; dismiss() }.disabled(name.isEmpty || Int(calories) == nil) }
            }
        }.preferredColorScheme(.dark)
    }
}

private func pageHeader(title: String, eyebrow: String) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        Text(eyebrow).font(.system(size: 10, weight: .heavy, design: .rounded)).tracking(1.5).foregroundStyle(Color.rwLime)
        Text(title).font(.system(size: 31, weight: .bold, design: .rounded)).foregroundStyle(.white)
    }.frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 2)
}

private func emptyState(_ message: String, icon: String) -> some View {
    VStack(spacing: 9) {
        Image(systemName: icon).font(.system(size: 23)).foregroundStyle(Color.rwLime)
        Text(message).font(.system(size: 12)).foregroundStyle(Color.rwMuted).multilineTextAlignment(.center)
    }.frame(maxWidth: .infinity).padding(.vertical, 25)
}

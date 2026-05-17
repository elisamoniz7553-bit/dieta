import SwiftUI

@main
struct ElisaDietApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

enum DayMode: String {
    case work
    case off

    var title: String {
        self == .work ? "Dia de trabalho" : "Dia de folga"
    }
}

struct Meal: Identifiable {
    let id: String
    let title: String
    let time: String
    let details: String
}

enum MealPlans {
    static let work: [Meal] = [
        .init(id: "work_breakfast", title: "Lanche da manhã", time: "07:30", details: "Café com pouco adoçante, 2 ovos mexidos ou cozidos, 1 fatia fina de queijo, 1 banana com chia ou panqueca de banana."),
        .init(id: "work_snack", title: "Colação", time: "11:00", details: "4 castanhas de caju sem sal ou mixed nuts + 1 porção de fruta."),
        .init(id: "work_lunch", title: "Almoço", time: "12:50", details: "1 medida de whey com leite de amêndoas ou leite de coco."),
        .init(id: "work_afternoon", title: "Lanche da tarde", time: "16:30", details: "Salada de alface e tomate, frango grelhado, arroz e feijão."),
        .init(id: "work_dinner", title: "Jantar", time: "19:00", details: "Omelete com ovos, queijo e tomate, ou salada com frango e arroz.")
    ]

    static let off: [Meal] = [
        .init(id: "off_breakfast", title: "Lanche da manhã", time: "08:00", details: "Café com pouco adoçante, pão integral ou bagel pequeno, 2 ovos e creme de ricota."),
        .init(id: "off_snack", title: "Colação", time: "10:30", details: "4 castanhas de caju sem sal ou mixed nuts + 1 porção de fruta."),
        .init(id: "off_lunch", title: "Almoço", time: "13:00", details: "Vegetais variados, frango grelhado, arroz ou batata cozida e feijão."),
        .init(id: "off_afternoon", title: "Lanche da tarde", time: "16:00", details: "Vitamina proteica com whey, leite vegetal, abacate e chia."),
        .init(id: "off_dinner", title: "Jantar", time: "19:30", details: "Vegetais variados, frango grelhado e arroz ou batata cozida.")
    ]
}

func checkedKey(mode: DayMode, mealId: String) -> String {
    "elisa_\(mode.rawValue)_\(mealId)"
}

enum AppTheme {
    static let bg1 = Color(red: 0.81, green: 0.91, blue: 1.00)
    static let bg2 = Color.white
    static let card = Color.white.opacity(0.85)
    static let blue = Color(red: 0.29, green: 0.56, blue: 0.91)
    static let blue2 = Color(red: 0.48, green: 0.72, blue: 1.00)
    static let pink = Color(red: 1.00, green: 0.56, blue: 0.70)
    static let green = Color(red: 0.25, green: 0.72, blue: 0.51)
    static let text = Color(red: 0.12, green: 0.16, blue: 0.22)
    static let muted = Color(red: 0.42, green: 0.45, blue: 0.50)
    static let radius: CGFloat = 24
}

struct GlassPanel<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(AppTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.radius, style: .continuous)
                    .stroke(Color.white.opacity(0.75), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 6)
    }
}

struct ModeButton: View {
    let title: String
    let active: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.bold())
                .foregroundStyle(active ? Color.white : AppTheme.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(active ? AppTheme.blue : Color.white)
                .clipShape(Capsule())
                .overlay(
                    Capsule().stroke(AppTheme.blue.opacity(0.18), lineWidth: 1)
                )
        }
    }
}

struct MealRow: View {
    let meal: Meal
    let checked: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Circle()
                    .fill(checked ? AppTheme.green : Color.white)
                    .overlay(
                        Circle().stroke(checked ? AppTheme.green : AppTheme.blue.opacity(0.35), lineWidth: 2)
                    )
                    .frame(width: 26, height: 26)
                    .overlay {
                        if checked {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(meal.title)
                        .font(.headline)
                        .foregroundStyle(AppTheme.text)
                    Spacer()
                    Text(meal.time)
                        .font(.subheadline.bold())
                        .foregroundStyle(AppTheme.blue)
                }

                Text(meal.details)
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.muted)
                    .lineSpacing(3)
            }
        }
        .padding(14)
        .background(checked ? AppTheme.green.opacity(0.10) : Color.white.opacity(0.92))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(checked ? AppTheme.green.opacity(0.18) : Color.white.opacity(0.8), lineWidth: 1)
        )
    }
}

final class DietViewModel: ObservableObject {
    @AppStorage("elisa_mode") private var modeRaw: String = DayMode.work.rawValue
    @Published var mode: DayMode = .work

    init() {
        mode = DayMode(rawValue: modeRaw) ?? .work
    }

    func setMode(_ newMode: DayMode) {
        mode = newMode
        modeRaw = newMode.rawValue
    }

    var meals: [Meal] {
        mode == .work ? MealPlans.work : MealPlans.off
    }

    func isChecked(_ meal: Meal) -> Bool {
        UserDefaults.standard.bool(forKey: checkedKey(mode: mode, mealId: meal.id))
    }

    func toggle(_ meal: Meal) {
        let key = checkedKey(mode: mode, mealId: meal.id)
        UserDefaults.standard.set(!UserDefaults.standard.bool(forKey: key), forKey: key)
        objectWillChange.send()
    }

    var doneCount: Int {
        meals.filter { isChecked($0) }.count
    }

    var totalCount: Int {
        meals.count
    }

    var progress: Double {
        totalCount == 0 ? 0 : Double(doneCount) / Double(totalCount)
    }
}

struct ContentView: View {
    @StateObject private var vm = DietViewModel()

    var body: some View {
        ZStack {
            LinearGradient(colors: [AppTheme.bg1, AppTheme.bg2], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 16) {
                    header
                    hero
                    stats
                    selector
                    mealsList
                }
                .padding(14)
            }
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Elisa Diet")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.text)

                Text("Plano alimentar pessoal com check e progresso do dia")
                    .font(.subheadline)
                    .foregroundStyle(AppTheme.muted)
            }
            Spacer()
            Image(systemName: "lock.fill")
                .foregroundStyle(AppTheme.blue)
                .padding(10)
                .background(Color.white.opacity(0.8))
                .clipShape(Circle())
        }
    }

    private var hero: some View {
        GlassPanel {
            HStack(alignment: .center, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Olá, Elisa ✨")
                        .font(.title2.bold())
                        .foregroundStyle(AppTheme.text)

                    Text("Marque cada refeição quando comer e acompanhe o progresso do dia em tempo real.")
                        .font(.body)
                        .foregroundStyle(AppTheme.muted)
                        .lineSpacing(4)

                    HStack(spacing: 8) {
                        Tag(text: "Fofo", color: AppTheme.blue)
                        Tag(text: "Suave", color: AppTheme.pink)
                        Tag(text: "Pessoal", color: AppTheme.green)
                    }
                }

                Spacer()

                VStack(spacing: 6) {
                    Text("🌺🌊")
                        .font(.system(size: 42))
                    Text("Arte")
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.text)
                }
                .frame(width: 120, height: 120)
                .background(Color.white.opacity(0.75))
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            }
        }
    }

    private var stats: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Refeições feitas")
                            .font(.caption)
                            .foregroundStyle(AppTheme.muted)
                        Text("\(vm.doneCount)/\(vm.totalCount)")
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.text)
                    }
                    Spacer()
                    VStack(alignment: .leading) {
                        Text("Tipo de dia")
                            .font(.caption)
                            .foregroundStyle(AppTheme.muted)
                        Text(vm.mode.title)
                            .font(.title3.bold())
                            .foregroundStyle(AppTheme.text)
                    }
                }

                ProgressView(value: vm.progress)
                    .tint(AppTheme.blue)

                Text("Cada check aumenta o progresso.")
                    .font(.footnote)
                    .foregroundStyle(AppTheme.muted)
            }
        }
    }

    private var selector: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 12) {
                Text("Dia")
                    .font(.headline)
                    .foregroundStyle(AppTheme.text)

                HStack(spacing: 10) {
                    ModeButton(title: "Dia de trabalho", active: vm.mode == .work) {
                        vm.setMode(.work)
                    }
                    ModeButton(title: "Dia de folga", active: vm.mode == .off) {
                        vm.setMode(.off)
                    }
                }
            }
        }
    }

    private var mealsList: some View {
        GlassPanel {
            VStack(alignment: .leading, spacing: 12) {
                Text("Refeições")
                    .font(.headline)
                    .foregroundStyle(AppTheme.text)

                ForEach(vm.meals) { meal in
                    MealRow(meal: meal, checked: vm.isChecked(meal)) {
                        vm.toggle(meal)
                    }
                }
            }
        }
    }
}

struct Tag: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }
}

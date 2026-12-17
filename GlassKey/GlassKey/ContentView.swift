import SwiftUI
import UIKit

struct ContentView: View {
    @State private var sampleText: String = ""
    @FocusState private var isTestingKeyboard: Bool

    var body: some View {
        ZStack {
            ambientBackground

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    headerSection
                    testFieldCard
                    activationStepsCard
                    gesturesCard
                    privacyFooter
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 36)
            }
            .onTapGesture {
                isTestingKeyboard = false
            }
        }
        .preferredColorScheme(.dark)
    }

    private var ambientBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.04, green: 0.06, blue: 0.12),
                    Color(red: 0.07, green: 0.09, blue: 0.18),
                    Color(red: 0.03, green: 0.04, blue: 0.09)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.36, green: 0.72, blue: 1.0).opacity(0.24))
                .frame(width: 300, height: 300)
                .blur(radius: 90)
                .offset(x: -110, y: -240)

            Circle()
                .fill(Color(red: 0.56, green: 0.44, blue: 0.98).opacity(0.20))
                .frame(width: 280, height: 280)
                .blur(radius: 95)
                .offset(x: 130, y: 120)

            Circle()
                .fill(Color(red: 0.92, green: 0.84, blue: 0.74).opacity(0.10))
                .frame(width: 220, height: 220)
                .blur(radius: 80)
                .offset(x: -80, y: 310)
        }
    }

    private var headerSection: some View {
        VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 72, height: 72)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.65), .white.opacity(0.12)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: Color(red: 0.5, green: 0.82, blue: 1.0).opacity(0.28), radius: 18, y: 8)

                Text("G")
                    .font(.system(size: 34, weight: .ultraLight, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color(red: 0.74, green: 0.90, blue: 1.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }

            Text("GlassKey")
                .font(.system(size: 30, weight: .light, design: .rounded))
                .foregroundColor(.white)

            Text("Ультра-минималистичная клавиатура\nв стиле Liquid Glass")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.white.opacity(0.65))
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, 4)
    }

    private var testFieldCard: some View {
        glassCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: "sparkles")
                        .font(.system(size: 13))
                        .foregroundColor(Color(red: 0.65, green: 0.88, blue: 1.0))
                    Text("Проверка клавиатуры")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                    Spacer()
                    if !sampleText.isEmpty {
                        Button("Очистить") {
                            sampleText = ""
                        }
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.55))
                    }
                }

                TextField("Нажмите сюда и переключитесь на GlassKey...", text: $sampleText, axis: .vertical)
                    .lineLimit(2...5)
                    .focused($isTestingKeyboard)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white.opacity(0.07))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .stroke(Color.white.opacity(isTestingKeyboard ? 0.45 : 0.14), lineWidth: 1)
                            )
                    )
            }
        }
    }

    private var activationStepsCard: some View {
        glassCard {
            VStack(alignment: .leading, spacing: 14) {
                Text("Как включить на iPhone")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)

                stepRow(number: "1", text: "Откройте «Настройки» → «Основные» → «Клавиатура»")
                stepRow(number: "2", text: "Выберите «Клавиатуры» → «Новые клавиатуры…»")
                stepRow(number: "3", text: "Добавьте GlassKey (Полный доступ не требуется)")
                stepRow(number: "4", text: "Переключайтесь кнопкой глобуса внизу экрана")

                Button(action: openSystemSettings) {
                    HStack(spacing: 8) {
                        Image(systemName: "gearshape")
                            .font(.system(size: 14, weight: .medium))
                        Text("Открыть настройки iOS")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.50, green: 0.80, blue: 1.0).opacity(0.38),
                                        Color(red: 0.45, green: 0.52, blue: 0.96).opacity(0.28)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 13, style: .continuous)
                                    .stroke(Color.white.opacity(0.38), lineWidth: 1)
                            )
                    )
                }
                .padding(.top, 2)
            }
        }
    }

    private var gesturesCard: some View {
        glassCard {
            VStack(alignment: .leading, spacing: 13) {
                Text("Скрытые жесты клавиатуры")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)

                gestureRow(
                    badge: "123",
                    title: "4 оттенка жидкого стекла",
                    subtitle: "Удерживайте «123»: Хрусталь, Обсидиан, Сияние, Жемчуг"
                )
                gestureRow(
                    badge: "← →",
                    title: "Трекпад-курсор",
                    subtitle: "Проведите пальцем по пробелу влево или вправо"
                )
                gestureRow(
                    badge: "е · ь",
                    title: "Буквы «ё», «ъ» и знаки",
                    subtitle: "Удерживайте клавишу с точкой в углу (е, ь, точка)"
                )
                gestureRow(
                    badge: "EN",
                    title: "Языки и системные клавиатуры",
                    subtitle: "Тап — RU/EN, удержание — эмодзи и клавиатуры iOS"
                )
            }
        }
    }

    private var privacyFooter: some View {
        HStack(spacing: 6) {
            Image(systemName: "lock.shield")
                .font(.system(size: 12))
            Text("100% локально · Без сети · Без вибрации")
                .font(.system(size: 12))
        }
        .foregroundColor(.white.opacity(0.45))
        .padding(.top, 4)
    }

    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.white.opacity(0.10), .white.opacity(0.02)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .stroke(
                                LinearGradient(
                                    colors: [.white.opacity(0.36), .white.opacity(0.08)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 1
                            )
                    )
            )
    }

    private func stepRow(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(number)
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .frame(width: 22, height: 22)
                .background(
                    Circle()
                        .fill(Color.white.opacity(0.14))
                        .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 0.75))
                )
            Text(text)
                .font(.system(size: 13.5))
                .foregroundColor(.white.opacity(0.84))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func gestureRow(badge: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .center, spacing: 12) {
            Text(badge)
                .font(.system(size: 11.5, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.92))
                .frame(width: 44, height: 30)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.11))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .stroke(Color.white.opacity(0.30), lineWidth: 0.75)
                        )
                )

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundColor(.white.opacity(0.94))
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.60))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

import SwiftUI

@main
struct WallVisionApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct RadarTarget: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
}

struct ContentView: View {
    @State private var sensitivity: Double = 185
    @State private var fireButtonSize: Double = 48
    @State private var selectedHud = "2 dedos"
    @State private var isTraining = true
    @State private var targets: [RadarTarget] = [
        RadarTarget(x: 0.70, y: 0.28),
        RadarTarget(x: 0.34, y: 0.62),
        RadarTarget(x: 0.57, y: 0.76)
    ]

    private let hudOptions = ["2 dedos", "3 dedos", "4 dedos"]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.035, green: 0.045, blue: 0.08),
                         Color(red: 0.08, green: 0.025, blue: 0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 18) {
                    header

                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Label("RADAR DE TREINO", systemImage: "dot.radiowaves.left.and.right")
                                .font(.headline)
                                .foregroundStyle(.cyan)
                            Spacer()
                            Circle()
                                .fill(isTraining ? .green : .gray)
                                .frame(width: 8, height: 8)
                            Text(isTraining ? "ATIVO" : "PAUSADO")
                                .font(.caption.bold())
                                .foregroundStyle(isTraining ? .green : .gray)
                        }

                        RadarView(targets: targets, isActive: isTraining)
                            .frame(height: 290)
                            .frame(maxWidth: .infinity)

                        Text("Alvos exibidos são simulados e não representam jogadores da partida.")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.55))
                    }
                    .padding(16)
                    .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 22))
                    .overlay(RoundedRectangle(cornerRadius: 22).stroke(.cyan.opacity(0.22), lineWidth: 1))

                    HStack(spacing: 12) {
                        Button {
                            isTraining.toggle()
                        } label: {
                            Label(isTraining ? "Pausar treino" : "Iniciar treino",
                                  systemImage: isTraining ? "pause.fill" : "play.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(NeonButtonStyle(color: .cyan))

                        Button {
                            targets = (0..<Int.random(in: 2...5)).map { _ in
                                RadarTarget(
                                    x: CGFloat.random(in: 0.20...0.80),
                                    y: CGFloat.random(in: 0.20...0.80)
                                )
                            }
                        } label: {
                            Label("Novos alvos", systemImage: "arrow.clockwise")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(NeonButtonStyle(color: .purple))
                    }

                    settingsCard
                    footer
                }
                .padding(18)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var header: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "scope")
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(.cyan)
                Text("WALL VISION")
                    .font(.system(size: 27, weight: .black, design: .rounded))
                    .tracking(2)
                    .foregroundStyle(.white)
            }
            Text("TRAINING PANEL • IPHONE")
                .font(.caption2.weight(.bold))
                .tracking(3)
                .foregroundStyle(.cyan.opacity(0.75))
        }
        .padding(.top, 12)
    }

    private var settingsCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("CONFIGURAÇÃO HS", systemImage: "target")
                .font(.headline)
                .foregroundStyle(.cyan)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Sensibilidade geral")
                    Spacer()
                    Text("\(Int(sensitivity))")
                        .monospacedDigit()
                        .foregroundStyle(.cyan)
                }
                Slider(value: $sensitivity, in: 0...200, step: 1)
                    .tint(.cyan)
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Tamanho do botão de tiro")
                    Spacer()
                    Text("\(Int(fireButtonSize))%")
                        .monospacedDigit()
                        .foregroundStyle(.cyan)
                }
                Slider(value: $fireButtonSize, in: 30...100, step: 1)
                    .tint(.purple)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("HUD")
                Picker("HUD", selection: $selectedHud) {
                    ForEach(hudOptions, id: \.self) { option in
                        Text(option).tag(option)
                    }
                }
                .pickerStyle(.segmented)
            }

            Text("Estes valores são referências para ajuste manual nas configurações do jogo. O app não altera o Free Fire.")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.55))
        }
        .padding(16)
        .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.purple.opacity(0.22), lineWidth: 1))
    }

    private var footer: some View {
        Text("WALL VISION • SIMULADOR LOCAL")
            .font(.caption2.weight(.semibold))
            .tracking(2)
            .foregroundStyle(.white.opacity(0.35))
            .padding(.bottom, 12)
    }
}

struct RadarView: View {
    let targets: [RadarTarget]
    let isActive: Bool

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let radius = min(size.width, size.height) * 0.43

                for fraction in [0.25, 0.50, 0.75, 1.0] {
                    let ringRect = CGRect(
                        x: center.x - radius * fraction,
                        y: center.y - radius * fraction,
                        width: radius * 2 * fraction,
                        height: radius * 2 * fraction
                    )
                    context.stroke(Path(ellipseIn: ringRect),
                                   with: .color(.cyan.opacity(0.30)),
                                   lineWidth: 1)
                }

                var cross = Path()
                cross.move(to: CGPoint(x: center.x - radius, y: center.y))
                cross.addLine(to: CGPoint(x: center.x + radius, y: center.y))
                cross.move(to: CGPoint(x: center.x, y: center.y - radius))
                cross.addLine(to: CGPoint(x: center.x, y: center.y + radius))
                context.stroke(cross, with: .color(.cyan.opacity(0.22)), lineWidth: 1)

                if isActive {
                    let angle = time * 1.2
                    var sweep = Path()
                    sweep.move(to: center)
                    sweep.addArc(
                        center: center,
                        radius: radius,
                        startAngle: .radians(angle - 0.32),
                        endAngle: .radians(angle),
                        clockwise: false
                    )
                    sweep.closeSubpath()
                    context.fill(sweep, with: .color(.cyan.opacity(0.12)))

                    let end = CGPoint(
                        x: center.x + cos(angle) * radius,
                        y: center.y + sin(angle) * radius
                    )
                    var line = Path()
                    line.move(to: center)
                    line.addLine(to: end)
                    context.stroke(line, with: .color(.cyan.opacity(0.9)), lineWidth: 2)
                }

                for target in targets {
                    let point = CGPoint(
                        x: center.x + (target.x - 0.5) * radius * 1.75,
                        y: center.y + (target.y - 0.5) * radius * 1.75
                    )
                    let dot = CGRect(x: point.x - 5, y: point.y - 5, width: 10, height: 10)
                    context.fill(Path(ellipseIn: dot), with: .color(.pink))
                    let halo = CGRect(x: point.x - 10, y: point.y - 10, width: 20, height: 20)
                    context.stroke(Path(ellipseIn: halo), with: .color(.pink.opacity(0.55)), lineWidth: 1)
                }

                let centerDot = CGRect(x: center.x - 4, y: center.y - 4, width: 8, height: 8)
                context.fill(Path(ellipseIn: centerDot), with: .color(.white))
            }
        }
        .accessibilityLabel("Radar de treino com alvos simulados")
    }
}

struct NeonButtonStyle: ButtonStyle {
    let color: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.bold())
            .foregroundStyle(.white)
            .padding(.vertical, 14)
            .padding(.horizontal, 10)
            .background(color.opacity(configuration.isPressed ? 0.28 : 0.16),
                        in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(color.opacity(0.65), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

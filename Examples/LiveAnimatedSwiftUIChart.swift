import SwiftUI
import Combine
import SwiftChart

/// UIViewRepresentable wrapper that refreshes SwiftChart with a cross-fade animation.
struct AnimatedSwiftChartView: UIViewRepresentable {
    let values: [Double]
    let animated: Bool
    var color: UIColor = ChartColors.blueColor()

    func makeUIView(context: Context) -> Chart {
        let chart = Chart(frame: .zero)
        chart.backgroundColor = .clear
        chart.lineWidth = 2
        chart.bottomInset = 28
        chart.topInset = 12
        chart.showXLabelsAndGrid = true
        chart.showYLabelsAndGrid = true
        return chart
    }

    func updateUIView(_ chart: Chart, context: Context) {
        let update = {
            chart.removeAllSeries()

            let series = ChartSeries(values)
            series.color = color
            series.area = true
            series.showDots = true
            series.dotRadius = 3

            chart.xLabels = values.indices.map(Double.init)
            chart.xLabelsFormatter = { _, value in "\(Int(value) + 1)" }
            chart.add(series)
            chart.setNeedsDisplay()
        }

        guard animated else {
            update()
            return
        }

        // Chart redraws its Core Animation layers. A cross-fade keeps the update
        // smooth while SwiftUI animates the surrounding state changes.
        UIView.transition(
            with: chart,
            duration: 0.35,
            options: [.transitionCrossDissolve, .beginFromCurrentState, .allowAnimatedContent],
            animations: update
        )
    }
}

struct LiveAnimatedSwiftUIChart: View {
    @State private var points: [Double] = [18, 22, 20, 27, 24, 31, 29, 36]
    @State private var isRunning = true
    @State private var animateChart = true
    @State private var tick = 0

    private let timer = Timer.publish(every: 0.8, on: .main, in: .common).autoconnect()
    private let maximumPoints = 24

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Live traffic")
                        .font(.title2.bold())
                    Text("\(points.last ?? 0, specifier: \"%.1f\") requests/s")
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }

                Spacer()

                Circle()
                    .fill(isRunning ? .green : .gray)
                    .frame(width: 10, height: 10)
                    .animation(.easeInOut, value: isRunning)
            }

            AnimatedSwiftChartView(values: points, animated: animateChart)
                .id(points.count)
                .frame(height: 250)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .scaleEffect(animateChart ? 1 : 0.995)
                .animation(.easeInOut(duration: 0.35), value: points)

            HStack(spacing: 12) {
                Button {
                    isRunning.toggle()
                } label: {
                    Label(isRunning ? "Pause" : "Resume", systemImage: isRunning ? "pause.fill" : "play.fill")
                }
                .buttonStyle(.borderedProminent)

                Button("Reset") {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        points = [18, 22, 20, 27, 24, 31, 29, 36]
                        tick = 0
                    }
                }
                .buttonStyle(.bordered)
            }

            Toggle("Animate updates", isOn: $animateChart)
                .font(.subheadline)
        }
        .padding()
        .onReceive(timer) { _ in
            guard isRunning else { return }
            appendLivePoint()
        }
    }

    private func appendLivePoint() {
        let previous = points.last ?? 20
        let wave = sin(Double(tick) * 0.7) * 4
        let noise = Double.random(in: -2.0...2.0)
        let next = max(0, min(60, previous * 0.72 + 20 + wave + noise))

        withAnimation(.easeInOut(duration: 0.35)) {
            points.append(next)
            if points.count > maximumPoints {
                points.removeFirst(points.count - maximumPoints)
            }
            tick += 1
        }
    }
}

#Preview {
    LiveAnimatedSwiftUIChart()
}

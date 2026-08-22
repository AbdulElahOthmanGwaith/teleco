import SwiftUI
import SwiftChart

struct SwiftChartView: UIViewRepresentable {
    let values: [Double]
    var color: UIColor = ChartColors.blueColor()

    func makeUIView(context: Context) -> Chart {
        let chart = Chart(frame: .zero)
        chart.backgroundColor = .clear
        chart.lineWidth = 2
        chart.showXLabelsAndGrid = true
        chart.showYLabelsAndGrid = true
        return chart
    }

    func updateUIView(_ chart: Chart, context: Context) {
        chart.removeAllSeries()

        let series = ChartSeries(values)
        series.color = color
        series.showDots = true
        series.area = true

        chart.xLabels = values.indices.map(Double.init)
        chart.xLabelsFormatter = { _, value in "\(Int(value) + 1)" }
        chart.add(series)
        chart.setNeedsDisplay()
    }
}

struct DashboardView: View {
    @State private var points = [8.0, 12.0, 10.0, 18.0, 16.0, 22.0]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly activity")
                .font(.title2.bold())

            SwiftChartView(values: points)
                .frame(height: 240)
                .padding()
                .background(Color(.secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 16))

            Button("Add sample point") {
                points.append((points.last ?? 0) + 3)
            }
        }
        .padding()
    }
}

#Preview {
    DashboardView()
}

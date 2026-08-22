import UIKit
import SwiftChart

final class UIKitLineChartViewController: UIViewController {
    private let chart = Chart(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        configureChart()
    }

    private func configureChart() {
        chart.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(chart)

        NSLayoutConstraint.activate([
            chart.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            chart.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            chart.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            chart.heightAnchor.constraint(equalToConstant: 240)
        ])

        let revenue = ChartSeries([12, 18, 15, 25, 31, 28, 40])
        revenue.color = ChartColors.blueColor()
        revenue.area = true
        revenue.showDots = true
        revenue.dotRadius = 4

        chart.xLabels = [0, 1, 2, 3, 4, 5, 6]
        chart.xLabelsFormatter = { _, value in "W\(Int(value) + 1)" }
        chart.yLabelsFormatter = { _, value in "\(Int(value))k" }
        chart.add(revenue)
    }
}

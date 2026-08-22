# SwiftChart Examples

تحتوي هذه المجلدات على أمثلة عملية لاستخدام SwiftChart في تطبيقات iOS.

## المتطلبات

- iOS 11 أو أحدث.
- Swift 5 أو أحدث.
- إضافة ملفات مجلد `Source` إلى مشروع التطبيق، أو تثبيت المكتبة عبر CocoaPods.

## UIKit / Swift

يمكنك استخدام `Chart` مباشرة داخل `UIViewController`:

```swift
import UIKit
import SwiftChart

final class SalesViewController: UIViewController {
    private let chart = Chart(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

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

        chart.xLabels = [0, 1, 2, 3, 4, 5, 6]
        chart.xLabelsFormatter = { _, value in "W\(Int(value) + 1)" }
        chart.yLabelsFormatter = { _, value in "\(Int(value))k" }
        chart.add(revenue)
    }
}
```

### استقبال التفاعل مع الرسم

```swift
final class InteractiveChartViewController: UIViewController, ChartDelegate {
    private let chart = Chart(frame: .zero)

    override func viewDidLoad() {
        super.viewDidLoad()
        chart.delegate = self
        chart.add(ChartSeries([3, 8, 5, 11, 9, 14]))
    }

    func didTouchChart(_ chart: Chart, indexes: [Int?], x: Double, left: CGFloat) {
        guard let index = indexes.first ?? nil,
              let value = chart.valueForSeries(0, atIndex: index) else { return }
        print("x: \(x), value: \(value), index: \(index)")
    }

    func didFinishTouchingChart(_ chart: Chart) { }
    func didEndTouchingChart(_ chart: Chart) { }
}
```

## SwiftUI

لأن SwiftChart مبنية على UIKit، يمكن تضمينها في SwiftUI باستخدام `UIViewRepresentable`:

```swift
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
        chart.add(series)
        chart.setNeedsDisplay()
    }
}

struct DashboardView: View {
    @State private var points = [8, 12, 10, 18, 16, 22]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly activity")
                .font(.title2.bold())

            SwiftChartView(values: points.map(Double.init))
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
```

### SwiftUI مع بيانات قابلة للتحديث

عند تغيّر `values` تستدعي SwiftUI الدالة `updateUIView` تلقائياً، ولذلك يمكن ربط الرسم البياني بأي `@State` أو `ObservableObject` أو مصدر بيانات شبكي بعد تحويل القيم إلى `[Double]`.

## التثبيت عبر CocoaPods

أضف السطر التالي إلى `Podfile`:

```ruby
pod 'SwiftChart', :git => 'https://github.com/AbdulElahOthmanGwaith/teleco.git'
```

ثم نفّذ:

```bash
pod install
```

افتح ملف `.xcworkspace` الناتج، واستورد المكتبة باستخدام `import SwiftChart`.

## ملاحظات

إذا كان المشروع يستخدم Swift Package Manager، يمكن إضافة ملفات `Source` كـ local package أو نسخها إلى target التطبيق. أما SwiftUI فلا يحتاج إلى مكتبة إضافية؛ يكفي استخدام `UIViewRepresentable` كما في المثال السابق.

## الملفات

- `UIKitLineChartViewController.swift`: مثال كامل لتطبيق UIKit.
- `SwiftUIChartView.swift`: غلاف SwiftUI قابل لإعادة الاستخدام.
- `README.md`: شرح الاستخدام والتثبيت.

## SwiftUI متقدم: تحديث حي ورسوم متحركة

يوضح الملف `LiveAnimatedSwiftUIChart.swift` كيفية تحديث الرسم كل 0.8 ثانية باستخدام `Timer.publish`، مع الاحتفاظ بعدد محدود من النقاط، وإتاحة الإيقاف والاستئناف وإعادة الضبط. يستخدم الغلاف `AnimatedSwiftChartView` انتقال `transitionCrossDissolve` عند إعادة بناء طبقات SwiftChart، بينما تستخدم الواجهة `withAnimation` لتحريك تغييرات الحالة في SwiftUI.

```swift
struct LiveAnimatedSwiftUIChart: View {
    @State private var points = [18.0, 22.0, 20.0, 27.0]
    @State private var isRunning = true

    private let timer = Timer.publish(
        every: 0.8,
        on: .main,
        in: .common
    ).autoconnect()

    var body: some View {
        AnimatedSwiftChartView(values: points, animated: true)
            .frame(height: 250)
            .onReceive(timer) { _ in
                guard isRunning else { return }
                withAnimation(.easeInOut(duration: 0.35)) {
                    points.append(Double.random(in: 15...40))
                    if points.count > 24 { points.removeFirst() }
                }
            }
    }
}
```

لإيقاف التحديث مؤقتاً، غيّر `isRunning` إلى `false`. ولتعطيل الانتقال البصري مع إبقاء التحديث الحي، مرّر `animated: false` إلى `AnimatedSwiftChartView`.

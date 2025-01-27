import SwiftUI

struct LineChartView: View {
    let data: [Double]
    let lineColor: Color

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard data.count > 1 else { return }

                let width = geometry.size.width
                let height = geometry.size.height

                let xStep = width / CGFloat(data.count - 1)
                let yRange = (data.max() ?? 1) - (data.min() ?? 0)
                let yOffset = data.min() ?? 0

                for (index, value) in data.enumerated() {
                    let x = CGFloat(index) * xStep
                    let y = height - (CGFloat(value - yOffset) / CGFloat(yRange) * height)

                    if index == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(lineColor, lineWidth: 2)
            .background(Color(.systemBackground)) // Background adapts dynamically
        }
    }
}

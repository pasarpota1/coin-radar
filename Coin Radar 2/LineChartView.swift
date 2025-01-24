import SwiftUI

struct LineChartView: View {
    let data: [Double]
    let lineColor: Color

    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard data.count > 1 else { return }

                let maxY = data.max() ?? 1
                let minY = data.min() ?? 0

                let xStep = geometry.size.width / CGFloat(data.count - 1)
                let yScale = geometry.size.height / CGFloat(maxY - minY)

                path.move(to: CGPoint(x: 0, y: CGFloat(maxY - data[0]) * yScale))

                for index in data.indices {
                    let x = CGFloat(index) * xStep
                    let y = CGFloat(maxY - data[index]) * yScale
                    path.addLine(to: CGPoint(x: x, y: y))
                }
            }
            .stroke(lineColor, lineWidth: 2)
        }
    }
}

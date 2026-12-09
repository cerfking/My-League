//
//  SpiderChart.swift
//  MyLeague
//
//  Replaces the DDSpiderChart package.
//

import SwiftUI

/// A radar chart on a polygon grid: one axis per stat, values from 0 to 1,
/// one outlined shape per series, and each axis labeled with a value above
/// its name.
///
/// The first axis points up and the rest follow clockwise. The chart sizes
/// itself to fit its frame with room for the labels.
struct SpiderChart: View {
    struct Axis {
        /// What the axis measures, such as "Gold".
        var name: LocalizedStringResource
        /// The value shown above the name, already formatted.
        var value: String
    }

    struct Series {
        /// One value per axis, from 0 (center) to 1 (outer ring).
        var values: [Float]
        var color: Color
    }

    let axes: [Axis]
    let series: [Series]
    var ringCount = 3

    var body: some View {
        Canvas { context, size in
            guard axes.count >= 3 else { return }
            let labels = axes.map { axis in
                AxisLabel(
                    value: context.resolve(Text(axis.value).font(.system(size: 11, weight: .semibold)).foregroundStyle(.primary)),
                    name: context.resolve(Text(axis.name).font(.system(size: 9)).foregroundStyle(.secondary)),
                    in: size
                )
            }
            let layout = Layout(axisCount: axes.count, labelSizes: labels.map(\.size), size: size)

            func point(axis index: Int, distance: CGFloat) -> CGPoint {
                let direction = layout.directions[index]
                return CGPoint(x: layout.center.x + distance * direction.dx, y: layout.center.y + distance * direction.dy)
            }
            func polygon(_ distance: (Int) -> CGFloat) -> Path {
                var path = Path()
                for index in axes.indices {
                    let p = point(axis: index, distance: distance(index))
                    index == 0 ? path.move(to: p) : path.addLine(to: p)
                }
                path.closeSubpath()
                return path
            }

            // Grid: rings from the outside in, each with a faint fill, so the
            // middle is lightest.
            for ring in stride(from: ringCount, through: 1, by: -1) {
                let ringPath = polygon { _ in layout.radius * CGFloat(ring) / CGFloat(ringCount) }
                context.fill(ringPath, with: .color(.secondary.opacity(0.08)))
                context.stroke(ringPath, with: .color(.secondary.opacity(0.25)), lineWidth: 0.5)
            }

            // Data, in order, so later series draw on top.
            for entry in series where entry.values.count == axes.count {
                let shape = polygon { layout.radius * CGFloat(min(max(entry.values[$0], 0), 1)) }
                context.fill(shape, with: .color(entry.color.opacity(0.25)))
                context.stroke(shape, with: .color(entry.color), style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
            }

            // Labels just outside each corner: value on top, name below.
            for (index, label) in labels.enumerated() {
                let anchor = Layout.labelAnchor(layout.directions[index])
                let at = point(axis: index, distance: layout.labelDistance)
                let origin = CGPoint(x: at.x - anchor.x * label.size.width, y: at.y - anchor.y * label.size.height)
                context.draw(label.value, at: CGPoint(x: origin.x + label.size.width / 2, y: origin.y), anchor: .top)
                context.draw(label.name, at: CGPoint(x: origin.x + label.size.width / 2, y: origin.y + label.size.height), anchor: .bottom)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(Text(axes.map { "\(String(localized: $0.name)) \($0.value)" }.joined(separator: ", ")))
    }
}

/// An axis label's two lines, resolved for drawing, and the size of both together.
private struct AxisLabel {
    let value: GraphicsContext.ResolvedText
    let name: GraphicsContext.ResolvedText
    let size: CGSize

    init(value: GraphicsContext.ResolvedText, name: GraphicsContext.ResolvedText, in space: CGSize) {
        self.value = value
        self.name = name
        let valueSize = value.measure(in: space)
        let nameSize = name.measure(in: space)
        size = CGSize(width: max(valueSize.width, nameSize.width), height: valueSize.height + nameSize.height)
    }
}

/// The largest chart that fits its frame with every label outside its corner.
///
/// Labels differ in size, so the chart may sit off center to use the space evenly.
private struct Layout {
    static let labelPadding: CGFloat = 6

    /// Unit vectors from the center: the first axis points up, the rest go clockwise.
    let directions: [CGVector]
    /// The outer ring's radius.
    let radius: CGFloat
    let center: CGPoint
    /// How far from the center each label's anchor sits.
    let labelDistance: CGFloat

    init(axisCount: Int, labelSizes: [CGSize], size: CGSize) {
        let directions = (0..<axisCount).map { index in
            let angle = -CGFloat.pi / 2 + CGFloat(index) * 2 * .pi / CGFloat(axisCount)
            return CGVector(dx: cos(angle), dy: sin(angle))
        }

        // How far the drawing reaches left, up, right and down for a given radius.
        func bounds(radius: CGFloat) -> CGRect {
            var rect = CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius)
            for (direction, labelSize) in zip(directions, labelSizes) {
                let anchor = Self.labelAnchor(direction)
                let distance = radius + Self.labelPadding
                let label = CGRect(
                    x: direction.dx * distance - anchor.x * labelSize.width,
                    y: direction.dy * distance - anchor.y * labelSize.height,
                    width: labelSize.width, height: labelSize.height
                )
                rect = rect.union(label)
            }
            return rect
        }

        // Bounds grow with the radius, so search for the largest one that fits.
        var low: CGFloat = 0
        var high = min(size.width, size.height) / 2
        for _ in 0..<24 {
            let mid = (low + high) / 2
            let b = bounds(radius: mid)
            if b.width <= size.width && b.height <= size.height { low = mid } else { high = mid }
        }
        let fitted = bounds(radius: low)

        self.directions = directions
        self.radius = low
        self.labelDistance = low + Self.labelPadding
        self.center = CGPoint(
            x: (size.width - fitted.width) / 2 - fitted.minX,
            y: (size.height - fitted.height) / 2 - fitted.minY
        )
    }

    /// The point of a label nearest its corner: its bottom for the top axis,
    /// its leading edge for a right-hand axis, and so on.
    static func labelAnchor(_ direction: CGVector) -> UnitPoint {
        UnitPoint(x: (1 - direction.dx) / 2, y: (1 - direction.dy) / 2)
    }
}

#Preview {
    SpiderChart(
        axes: [
            .init(name: "KillParticipation-String", value: "78.6%"),
            .init(name: "Income-String", value: "11,557"),
            .init(name: "KDA", value: "6.3"),
            .init(name: "DamageTaken-String", value: "26,141"),
            .init(name: "Damage-String", value: "21,534"),
            .init(name: "Heal-String", value: "5,927"),
        ],
        series: [
            .init(values: [0.7, 0.75, 0.6, 0.55, 0.5, 0.45], color: Color(red: 0.95, green: 0.45, blue: 0.35)),
            .init(values: [0.9, 1, 0.7, 1, 0.7, 0.8], color: Color(red: 0.25, green: 0.8, blue: 0.8)),
        ]
    )
    .frame(width: 190, height: 180)
    .padding()
    .background(.black)
}

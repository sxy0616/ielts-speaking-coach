import SwiftUI

struct WaveformView: View {
    let levels: [Float]
    let isActive: Bool
    var barCount: Int = 120

    var body: some View {
        Canvas { context, size in
            let visible = levels.suffix(barCount)
            guard !visible.isEmpty else { return }

            let gap: CGFloat = 2
            let slotWidth = (size.width - gap * CGFloat(barCount - 1)) / CGFloat(barCount)
            guard slotWidth > 0 else { return }

            let color = isActive ? Color.accentColor : Color.secondary
            let startIndex = barCount - visible.count

            for (offset, level) in visible.enumerated() {
                let index = startIndex + offset
                let height = max(3, CGFloat(level) * size.height)
                let rect = CGRect(
                    x: CGFloat(index) * (slotWidth + gap),
                    y: (size.height - height) / 2,
                    width: slotWidth,
                    height: height
                )
                context.fill(
                    Path(roundedRect: rect, cornerRadius: slotWidth / 2),
                    with: .color(color)
                )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

#Preview {
    WaveformView(
        levels: (0..<80).map { index in
            Float(abs(sin(Double(index) / 6.0)) * 0.9 + 0.05)
        },
        isActive: true
    )
    .frame(height: 120)
    .background(Color.secondary.opacity(0.1))
}

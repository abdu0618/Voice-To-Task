import SwiftUI

struct SparkleAnimationView: View {
    @State private var animate = false

    var body: some View {
        ZStack {
            ForEach(0..<10, id: \.self) { index in
                Circle()
                    .fill(randomColor.opacity(0.8))
                    .frame(width: 6, height: 6)
                    .offset(
                        x: animate ? randomOffset : .zero,
                        y: animate ? randomOffset : .zero
                    )
                    .opacity(animate ? 0 : 1)
                    .animation(
                        .easeOut(duration: 0.8)
                            .delay(Double(index) * 0.02),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }

    private var randomOffset: CGFloat {
        CGFloat(Int.random(in: -30...30))
    }

    private var randomColor: Color {
        [AppTheme.accent, AppTheme.secondaryAccent, AppTheme.secondaryBackground].randomElement() ?? AppTheme.accent
    }
}


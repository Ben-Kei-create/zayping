import SwiftUI

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var opacity: Double
    var speed: CGFloat
    var hue: Double
}

struct AnimatedBackground: View {
    @State private var particles: [Particle] = []
    @State private var animationPhase: CGFloat = 0

    let particleCount = 22

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.theme.background
                    .ignoresSafeArea()

                ForEach(particles) { particle in
                    Circle()
                        .fill(
                            Color(hue: particle.hue, saturation: 0.65, brightness: 0.85)
                        )
                        .frame(width: particle.size, height: particle.size)
                        .position(
                            x: particle.x + sin(animationPhase * particle.speed) * 24,
                            y: particle.y + cos(animationPhase * particle.speed * 0.7) * 16
                        )
                        .opacity(particle.opacity)
                        .blur(radius: particle.size * 0.45)
                }

                RadialGradient(
                    colors: [
                        Color.theme.neonBlue.opacity(0.10),
                        Color.clear
                    ],
                    center: .topLeading,
                    startRadius: 80,
                    endRadius: 520
                )
                .ignoresSafeArea()

                RadialGradient(
                    colors: [
                        Color.theme.neonYellow.opacity(0.05),
                        Color.clear
                    ],
                    center: .bottomTrailing,
                    startRadius: 80,
                    endRadius: 560
                )
                .ignoresSafeArea()
            }
            .onAppear {
                particles = (0..<particleCount).map { _ in
                    Particle(
                        x: CGFloat.random(in: 0...max(geo.size.width, 1)),
                        y: CGFloat.random(in: 0...max(geo.size.height, 1)),
                        size: CGFloat.random(in: 2...5),
                        opacity: Double.random(in: 0.08...0.22),
                        speed: CGFloat.random(in: 0.3...1.4),
                        hue: Double.random(in: 0.52...0.68)
                    )
                }
                withAnimation(.linear(duration: 22).repeatForever(autoreverses: false)) {
                    animationPhase = .pi * 2
                }
            }
        }
        .allowsHitTesting(false)
    }
}

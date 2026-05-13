import SwiftUI

// MARK: - Game Key Model
struct GameKey: Identifiable {
    let id = UUID()
    let number: Int
    let headline: String
    let detail: String
}

// MARK: - Caps Call View
struct CapsCallView: View {
    let heroImageURL: URL?
    let subtitle: String
    let keys: [GameKey]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            heroSection
            contentSection
        }
        .background(Color(red: 0.97, green: 0.96, blue: 0.93))
        .cornerRadius(16)
        .clipped()
    }

    // MARK: - Hero Section
    private var heroSection: some View {
        ZStack {
            // Captain Morgan tan/gold background
            Color(red: 0.78, green: 0.68, blue: 0.45)

            if let url = heroImageURL {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Color(red: 0.78, green: 0.68, blue: 0.45)
                }
                .clipped()
            }

            // Subtle bottom vignette so wave reads against any image
            LinearGradient(
                colors: [.clear, Color.black.opacity(0.12)],
                startPoint: .top,
                endPoint: .bottom
            )

            // The pour animation - non-disruptive amber overlay
            RumPourOverlay()
        }
        .frame(height: 260)
        .clipped()
    }

    // MARK: - Content Section
    private var contentSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            VStack(alignment: .leading, spacing: 6) {
                Text("CAP'S CALL")
                    .font(.system(size: 17, weight: .black))
                    .foregroundColor(.black)
                    .kerning(0.8)

                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(Color(white: 0.35))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)

            // Key cards
            VStack(spacing: 10) {
                ForEach(keys) { key in
                    GameKeyCard(key: key)
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 18)
        }
    }
}

// MARK: - Game Key Card
struct GameKeyCard: View {
    let key: GameKey

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Number badge
            Text(String(format: "%02d", key.number))
                .font(.system(size: 11, weight: .black))
                .foregroundColor(.white)
                .frame(width: 30, height: 30)
                .background(Color.black)
                .cornerRadius(4)

            VStack(alignment: .leading, spacing: 5) {
                Text(key.headline.uppercased())
                    .font(.system(size: 11, weight: .black))
                    .foregroundColor(.black)
                    .kerning(0.4)

                Text(key.detail)
                    .font(.system(size: 12))
                    .foregroundColor(Color(white: 0.25))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(2)
            }

            Spacer(minLength: 0)
        }
        .padding(14)
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color(white: 0.87), lineWidth: 1)
        )
    }
}

// MARK: - Rum Pour Animation Overlay
//
// Three layered effects — all amber, all low-opacity:
//   1. Two sine-wave "liquid surface" layers at the bottom of the hero
//   2. A thin pour stream dripping down the right-center
//   3. Tiny bubbles rising from the wave surface
//
// Everything runs through a single TimelineView + Canvas so there's
// zero layout churn and the render cost is minimal.
private struct RumPourOverlay: View {

    // Rum amber palette
    private static let rumAmber  = Color(red: 0.73, green: 0.47, blue: 0.12)
    private static let rumLight  = Color(red: 0.85, green: 0.63, blue: 0.28)
    private static let streamX   = 0.68   // pour stream at 68% width

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate

                drawWave(context, size, phase: t * 0.55, heightFraction: 0.17,
                         amplitude: 5, opacity: 0.20)
                drawWave(context, size, phase: t * 0.85 + 1.8, heightFraction: 0.11,
                         amplitude: 3, opacity: 0.13)
                drawPourStream(context, size, t: t)
                drawBubbles(context, size, t: t)
            }
        }
    }

    // Wave shape: sine curve riding the bottom of the frame
    private func drawWave(
        _ context: GraphicsContext, _ size: CGSize,
        phase: Double, heightFraction: Double,
        amplitude: Double, opacity: Double
    ) {
        let baseY = size.height * (1.0 - heightFraction)
        var path = Path()
        path.move(to: CGPoint(x: 0, y: size.height))

        var x: CGFloat = 0
        while x <= size.width {
            let angle = (x / size.width) * .pi * 3.5 + phase
            let y = baseY + sin(angle) * amplitude
            path.addLine(to: CGPoint(x: x, y: y))
            x += 2
        }

        path.addLine(to: CGPoint(x: size.width, y: size.height))
        path.closeSubpath()

        context.fill(path, with: .color(Self.rumAmber.opacity(opacity)))
    }

    // Pour stream: thin vertical strip with animated flow segments
    private func drawPourStream(
        _ context: GraphicsContext, _ size: CGSize, t: Double
    ) {
        let x         = size.width * Self.streamX
        let width: CGFloat  = 3
        let topY: CGFloat   = 0
        let bottomY   = size.height * 0.83   // meets the wave surface

        // Animated flow segments — darker patches moving downward
        let segLen  = size.height * 0.14
        let speed   = size.height * 1.0      // px / second
        let offset  = CGFloat(t) * speed

        for i in 0..<6 {
            let raw    = offset + CGFloat(i) * segLen * 1.6
            let segTop = raw.truncatingRemainder(dividingBy: size.height)
            let segEnd = min(segTop + segLen, bottomY)
            guard segTop < bottomY else { continue }

            // Opacity fades toward the bottom (stream thins out)
            let alpha  = 0.38 * Double(1.0 - segTop / size.height)
            let rect   = CGRect(x: x - width / 2, y: segTop, width: width, height: segEnd - segTop)
            context.fill(Path(rect), with: .color(Self.rumAmber.opacity(alpha)))
        }

        // Static stream column so the stream is always visible
        let streamRect = CGRect(x: x - width / 2, y: topY, width: width, height: bottomY - topY)
        context.fill(Path(streamRect), with: .color(Self.rumAmber.opacity(0.09)))
    }

    // Bubbles: small circles rising from the wave, fading as they go
    private func drawBubbles(
        _ context: GraphicsContext, _ size: CGSize, t: Double
    ) {
        let waveBaseY  = size.height * 0.83
        let riseHeight = size.height * 0.25   // bubbles travel this far up

        // Each bubble has a unique x position and staggered phase
        let bubbleSeeds: [(xFraction: Double, phase: Double, radius: Double)] = [
            (0.52, 0.0, 2.2),
            (0.65, 1.3, 1.6),
            (0.74, 2.5, 2.0),
            (0.60, 3.8, 1.4),
            (0.70, 0.7, 1.8),
        ]

        let cycleDuration = 3.5

        for seed in bubbleSeeds {
            let localT  = (t + seed.phase).truncatingRemainder(dividingBy: cycleDuration)
            let progress = localT / cycleDuration   // 0 → 1 over cycle

            let x      = size.width  * seed.xFraction
            let y      = waveBaseY - CGFloat(progress) * riseHeight
            let alpha  = 0.35 * (1.0 - progress * 1.4)  // fade out
            guard alpha > 0 else { continue }

            let r  = CGFloat(seed.radius)
            let bubble = CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)
            context.fill(Path(ellipseIn: bubble),
                         with: .color(Self.rumLight.opacity(alpha)))
        }
    }
}

// MARK: - Preview
#if DEBUG
struct CapsCallView_Previews: PreviewProvider {
    static let sampleKeys = [
        GameKey(number: 1,
                headline: "Cubs need their spark early",
                detail: "Chicago went quiet the last two games. If they're going to hang in, they have to get something from the top three right away. Tonight we see if that group sets the tone again."),
        GameKey(number: 2,
                headline: "Braves look for the big swing",
                detail: "Atlanta lives off one swing changing the inning. If they get pitches up, they'll punish mistakes. We find out how much damage that middle can do."),
        GameKey(number: 3,
                headline: "Holmes has to steady the game",
                detail: "Atlanta's short-handed, so he can't put them in a hole. If he throws strikes and controls counts, the rest of the plan holds. We'll see how he carries that load."),
    ]

    static var previews: some View {
        ScrollView {
            CapsCallView(
                heroImageURL: nil,
                subtitle: "Three keys to set the stage, Inside Baseball for the fans that see the numbers behind the narrative.",
                keys: sampleKeys
            )
            .frame(width: 360)
        }
        .background(Color(white: 0.92))
        .previewLayout(.sizeThatFits)
    }
}
#endif

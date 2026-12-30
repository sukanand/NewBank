import SwiftUI
import ImageIO

struct SplashView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var model: SplashViewModel

    init(model: SplashViewModel) { _model = State(initialValue: model) }

    var body: some View {
        VStack(spacing: 20) {
            GIFView(name: "logo", animates: !reduceMotion)
                .frame(width: 150, height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 32))
                .accessibilityHidden(true)
            Text("New Bank")
                .font(.largeTitle.bold())
                .opacity(model.showName ? 1 : 0)
                .animation(.easeOut(duration: 0.6).delay(0.3), value: model.showName)
                .offset(y: model.showName || reduceMotion ? 0 : 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
        .contentShape(Rectangle())
        .onTapGesture { model.finish() }
        .task { await model.start() }
    }
}

/// SwiftUI's Image doesn't play GIFs, so decode the frames with ImageIO.
private struct GIFView: UIViewRepresentable {
    let name: String
    let animates: Bool

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView()
        view.contentMode = .scaleAspectFit
        view.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)

        guard let url = Bundle.main.url(forResource: name, withExtension: "gif"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return view }
        let frames = (0..<CGImageSourceGetCount(source)).compactMap {
            CGImageSourceCreateImageAtIndex(source, $0, nil).map { UIImage(cgImage: $0) }
        }
        view.image = frames.last // shown when the animation ends
        if animates {
            view.animationImages = frames
            view.animationDuration = Double(frames.count) * 0.05
            view.animationRepeatCount = 1
            view.startAnimating()
        }
        return view
    }

    func updateUIView(_ uiView: UIImageView, context: Context) {}
}

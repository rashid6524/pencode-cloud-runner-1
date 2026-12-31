import Foundation

#if canImport(SwiftUI)
import SwiftUI

struct ContentView: View {
    @State private var engine = CalculatorEngine()

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer(minLength: 0)

                displayArea

                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(CalculatorLayout.keys) { key in
                        Button {
                            handle(key)
                        } label: {
                            Text(key.label)
                                .font(.system(size: key.kind == .digit ? 32 : 28, weight: .medium))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 72)
                                .background(background(for: key.kind))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 24)
        }
        .preferredColorScheme(.dark)
    }

    private var displayArea: some View {
        VStack(alignment: .trailing, spacing: 6) {
            Text(engine.history)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(.gray)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .trailing)

            Text(engine.display)
                .font(.system(size: 76, weight: .light))
                .foregroundColor(.white)
                .minimumScaleFactor(0.4)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }

    private func background(for kind: CalcKey.Kind) -> Color {
        switch kind {
        case .digit: return Color(white: 0.22)
        case .function: return Color(white: 0.45)
        case .operation, .equals: return .orange
        }
    }

    private func handle(_ key: CalcKey) {
        switch key.action {
        case .digit(let d): engine.inputDigit(d)
        case .decimal: engine.inputDecimal()
        case .clear: engine.clear()
        case .sign: engine.toggleSign()
        case .percent: engine.percent()
        case .operation(let op): engine.setOperation(op)
        case .equals: engine.equals()
        case .backspace: engine.backspace()
        }
    }
}
#endif
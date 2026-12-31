import Foundation

/// Platform-independent calculator engine shared by the SwiftUI (iOS/macOS)
/// and SwiftWasm (browser) front-ends.
public enum CalculatorOperation: String {
    case add = "+"
    case subtract = "−"
    case multiply = "×"
    case divide = "÷"
}

public struct CalculatorEngine {
    public private(set) var display: String = "0"
    public private(set) var history: String = ""
    public private(set) var isEnteringNumber: Bool = false

    private var accumulator: Double?
    private var pendingOperation: CalculatorOperation?
    private var shouldResetDisplay: Bool = false

    public init() {}

    // MARK: - Input

    public mutating func inputDigit(_ digit: String) {
        guard digit.count == 1, digit.first?.isNumber == true else { return }

        if shouldResetDisplay {
            display = digit
            shouldResetDisplay = false
            isEnteringNumber = true
            return
        }

        if display == "0" {
            display = digit
        } else if display == "-0" {
            display = "-" + digit
        } else if display.replacingOccurrences(of: "-", with: "").count >= 9 {
            return
        } else {
            display += digit
        }
        isEnteringNumber = true
    }

    public mutating func inputDecimal() {
        if shouldResetDisplay {
            display = "0."
            shouldResetDisplay = false
            isEnteringNumber = true
            return
        }
        if !display.contains(".") {
            display += "."
            isEnteringNumber = true
        }
    }

    public mutating func toggleSign() {
        if display.hasPrefix("-") {
            display.removeFirst()
        } else if display != "0" {
            display = "-" + display
        }
    }

    public mutating func percent() {
        guard let value = Double(display) else { return }
        let result = value / 100
        display = CalculatorEngine.format(result)
        shouldResetDisplay = true
    }

    public mutating func clear() {
        display = "0"
        history = ""
        accumulator = nil
        pendingOperation = nil
        shouldResetDisplay = false
        isEnteringNumber = false
    }

    public mutating func backspace() {
        guard isEnteringNumber, !shouldResetDisplay else { return }
        if display.count <= 1 {
            display = "0"
        } else {
            display.removeLast()
            if display == "-" { display = "0" }
        }
    }

    public mutating func setOperation(_ operation: CalculatorOperation) {
        let current = Double(display) ?? 0

        if let pending = pendingOperation, let acc = accumulator, isEnteringNumber {
            let value = CalculatorEngine.compute(acc, current, pending)
            accumulator = value
            display = CalculatorEngine.format(value)
        } else if accumulator == nil {
            accumulator = current
        }

        pendingOperation = operation
        history = "\(CalculatorEngine.format(accumulator ?? current)) \(operation.rawValue)"
        shouldResetDisplay = true
        isEnteringNumber = false
    }

    public mutating func equals() {
        guard let pending = pendingOperation, let acc = accumulator else { return }
        let current = Double(display) ?? 0
        let value = CalculatorEngine.compute(acc, current, pending)
        history = "\(CalculatorEngine.format(acc)) \(pending.rawValue) \(CalculatorEngine.format(current)) ="
        display = CalculatorEngine.format(value)
        accumulator = nil
        pendingOperation = nil
        shouldResetDisplay = true
        isEnteringNumber = false
    }

    // MARK: - Math helpers

    static func compute(_ lhs: Double, _ rhs: Double, _ operation: CalculatorOperation) -> Double {
        switch operation {
        case .add: return lhs + rhs
        case .subtract: return lhs - rhs
        case .multiply: return lhs * rhs
        case .divide: return rhs == 0 ? Double.nan : lhs / rhs
        }
    }

    static func format(_ value: Double) -> String {
        if value.isNaN || value.isInfinite { return "Error" }
        let rounded = (value * 1_000_000_000).rounded() / 1_000_000_000
        if rounded == rounded.rounded() && abs(rounded) < 1_000_000_000 {
            return String(Int(rounded))
        }
        var text = String(format: "%.9g", rounded)
        if text.hasSuffix(".0") { text.removeLast(2) }
        return text
    }
}

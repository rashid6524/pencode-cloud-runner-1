import Foundation

/// Visual configuration for the iOS Calculator interface.
public struct CalcKey: Identifiable {
    public enum Kind {
        case digit
        case function
        case operation
        case equals
    }

    public let id = UUID()
    public let label: String
    public let kind: Kind
    public let action: Action

    public enum Action {
        case digit(String)
        case decimal
        case clear
        case sign
        case percent
        case operation(CalculatorOperation)
        case equals
        case backspace
    }

    public init(label: String, kind: Kind, action: Action) {
        self.label = label
        self.kind = kind
        self.action = action
    }
}

public enum CalculatorLayout {
    /// The classic 4x5 iPhone calculator keypad.
    public static let keys: [CalcKey] = [
        CalcKey(label: "AC", kind: .function, action: .clear),
        CalcKey(label: "+/\u{2212}", kind: .function, action: .sign),
        CalcKey(label: "%", kind: .function, action: .percent),
        CalcKey(label: "\u{00f7}", kind: .operation, action: .operation(.divide)),

        CalcKey(label: "7", kind: .digit, action: .digit("7")),
        CalcKey(label: "8", kind: .digit, action: .digit("8")),
        CalcKey(label: "9", kind: .digit, action: .digit("9")),
        CalcKey(label: "\u{00d7}", kind: .operation, action: .operation(.multiply)),

        CalcKey(label: "4", kind: .digit, action: .digit("4")),
        CalcKey(label: "5", kind: .digit, action: .digit("5")),
        CalcKey(label: "6", kind: .digit, action: .digit("6")),
        CalcKey(label: "\u{2212}", kind: .operation, action: .operation(.subtract)),

        CalcKey(label: "1", kind: .digit, action: .digit("1")),
        CalcKey(label: "2", kind: .digit, action: .digit("2")),
        CalcKey(label: "3", kind: .digit, action: .digit("3")),
        CalcKey(label: "+", kind: .operation, action: .operation(.add)),

        CalcKey(label: "0", kind: .digit, action: .digit("0")),
        CalcKey(label: ".", kind: .digit, action: .decimal),
        CalcKey(label: "\u{232b}", kind: .digit, action: .backspace),
        CalcKey(label: "=", kind: .equals, action: .equals)
    ]
}

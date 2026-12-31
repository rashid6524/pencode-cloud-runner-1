import Foundation

#if arch(wasm32)
import JavaScriptKit

@main
struct CreateaioscalculatorappWebApp {
    nonisolated(unsafe) static var engine = CalculatorEngine()
    nonisolated(unsafe) static var handlers: [JSClosure] = []

    static func main() {
        let document = JSObject.global.document
        let appEl = document.getElementById("app")
        let root = (appEl.isNull || appEl.isUndefined) ? document.body : appEl
        root.innerHTML = .string("")

        let page = document.createElement("div")
        _ = page.setAttribute("style", "min-height:100vh;display:flex;align-items:center;justify-content:center;background:#000;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;padding:16px;box-sizing:border-box;")

        let phone = document.createElement("div")
        _ = phone.setAttribute("style", "width:100%;max-width:390px;background:#000;border-radius:44px;padding:20px 16px 26px;box-sizing:border-box;box-shadow:0 24px 60px rgba(0,0,0,0.6);")

        let historyEl = document.createElement("div")
        _ = historyEl.setAttribute("style", "min-height:22px;text-align:right;color:#8e8e93;font-size:18px;padding:0 12px;overflow:hidden;white-space:nowrap;")
        let displayEl = document.createElement("div")
        _ = displayEl.setAttribute("style", "text-align:right;color:#fff;font-size:76px;font-weight:200;line-height:1.05;padding:4px 12px 18px;overflow:hidden;white-space:nowrap;")
        displayEl.innerText = .string(engine.display)
        _ = phone.appendChild(historyEl)
        _ = phone.appendChild(displayEl)

        let grid = document.createElement("div")
        _ = grid.setAttribute("style", "display:grid;grid-template-columns:repeat(4,1fr);gap:12px;")

        func refresh() {
            displayEl.innerText = .string(engine.display)
            historyEl.innerText = .string(engine.history)
        }

        for key in CalculatorLayout.keys {
            let button = document.createElement("button")
            button.innerText = .string(key.label)

            var bg = "#333333"
            var fg = "#ffffff"
            var size = "32px"
            switch key.kind {
            case .digit:
                bg = "#333333"; fg = "#ffffff"; size = "32px"
            case .function:
                bg = "#a5a5a5"; fg = "#000000"; size = "26px"
            case .operation, .equals:
                bg = "#ff9f0a"; fg = "#ffffff"; size = "34px"
            }

            _ = button.setAttribute("style", "aspect-ratio:1/1;border:none;border-radius:50%;background:\(bg);color:\(fg);font-size:\(size);font-weight:500;cursor:pointer;display:flex;align-items:center;justify-content:center;padding:0;transition:transform 0.08s ease,filter 0.15s ease;user-select:none;-webkit-tap-highlight-color:transparent;")

            let captured = key
            let handler = JSClosure { _ in
                switch captured.action {
                case .digit(let d): engine.inputDigit(d)
                case .decimal: engine.inputDecimal()
                case .clear: engine.clear()
                case .sign: engine.toggleSign()
                case .percent: engine.percent()
                case .operation(let op): engine.setOperation(op)
                case .equals: engine.equals()
                case .backspace: engine.backspace()
                }
                refresh()
                return .undefined
            }
            handlers.append(handler)
            _ = button.addEventListener("click", handler)
            _ = grid.appendChild(button)
        }

        _ = phone.appendChild(grid)
        _ = page.appendChild(phone)
        _ = root.appendChild(page)

        let keyHandler = JSClosure { args in
            guard let ev = args.first?.object else { return .undefined }
            let raw = ev.key.string ?? ""
            switch raw {
            case "0", "1", "2", "3", "4", "5", "6", "7", "8", "9":
                engine.inputDigit(raw)
            case ".":
                engine.inputDecimal()
            case "+":
                engine.setOperation(.add)
            case "-":
                engine.setOperation(.subtract)
            case "*", "x", "X":
                engine.setOperation(.multiply)
            case "/":
                engine.setOperation(.divide)
            case "Enter", "=":
                engine.equals()
            case "Escape", "c", "C":
                engine.clear()
            case "Backspace":
                engine.backspace()
            case "%":
                engine.percent()
            default:
                break
            }
            refresh()
            return .undefined
        }
        handlers.append(keyHandler)
        _ = document.addEventListener("keydown", keyHandler)
    }
}
#elseif canImport(SwiftUI)
import SwiftUI

@main
struct CreateaioscalculatorappApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
#else
@main
struct CreateaioscalculatorappCLI {
    static func main() {
        var engine = CalculatorEngine()
        engine.inputDigit("2")
        engine.setOperation(.add)
        engine.inputDigit("3")
        engine.equals()
        print("2 + 3 = \(engine.display)")
    }
}
#endif

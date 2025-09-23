//
//  CalculatorModel.swift
//  calculator
//
//  Created by ymayma on 23.09.2025.
//  Copyright © 2025 Илья Лошкарёв. All rights reserved.
//
import Foundation

class CalculatorModel: Calculator {
    weak var delegate: CalculatorDelegate?
    
    private(set) var result: Double?
    private(set) var operation: Operation?
    private(set) var input: Double?
    private(set) var hasPoint: Bool = false
    private(set) var fractionDigits: UInt = 0
    
    private let inputLength: UInt
    private let maxFraction: UInt
    private var inputString: String = ""
    
    required init(inputLength len: UInt, maxFraction frac: UInt) {
        self.inputLength = len
        self.maxFraction = frac
    }
    
    func addDigit(_ d: Int) {
        guard (0...9).contains(d) else { return }
        
        let currentInput = (inputString == "0" && !hasPoint) ? "" : inputString
        let newInput = currentInput + String(d)
        guard newInput.count <= inputLength else {
            delegate?.calculatorDidInputOverflow(self)
            return
        }
        
        inputString = newInput
        
        if hasPoint {
            fractionDigits += 1
        }
        
        if let value = Double(inputString) {
            input = value
            delegate?.calculatorDidUpdateValue(self, with: value, valuePrecision: fractionDigits)
        } else {
            delegate?.calculatorDidNotCompute(self, withError: "Invalid input")
        }
    }
    
    func addPoint() {
        guard !hasPoint else { return }
        
        let newInput = inputString + "."
        guard newInput.count <= inputLength else {
            delegate?.calculatorDidInputOverflow(self)
            return
        }
        
        hasPoint = true
        inputString = newInput
        
        if let value = Double(inputString.dropLast()) {
            input = value
            delegate?.calculatorDidUpdateValue(self, with: value, valuePrecision: fractionDigits)
        } else {
            input = nil
            delegate?.calculatorDidUpdateValue(self, with: 0.0, valuePrecision: fractionDigits)
        }
    }
    
    private func fractionDigits(for value: Double) -> UInt {
        let stringValue = String(format: "%.10f", value)
        let components = stringValue.split(separator: ".")
        guard components.count == 2 else { return 0 }
        let fractionPart = components[1]
        let trimmedFraction = fractionPart.prefix(while: { $0 != "0" })
        return min(UInt(trimmedFraction.count), maxFraction)
    }
    
    private func performOperation(_ left: Double, _ op: Operation, _ right: Double) throws -> Double {
        switch op {
        case .add:
            return left + right
        case .sub:
            return left - right
        case .mul:
            return left * right
        case .div:
            guard right != 0 else {
                throw NSError(domain: "CalculatorError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Division by zero"])
            }
            return left / right
        case .sign:
            return -left
        case .perc:
            return left / 100.0
        }
    }
    
    func addOperation(_ op: Operation) {
        if let currentInput = input, let currentOperation = operation, let currentResult = result {
            do {
                let newResult = try performOperation(currentResult, currentOperation, currentInput)
                result = newResult
                delegate?.calculatorDidUpdateValue(self, with: newResult, valuePrecision: fractionDigits(for: newResult))
            } catch {
                delegate?.calculatorDidNotCompute(self, withError: error.localizedDescription)
            }
        } else if let currentInput = input {
            result = currentInput
        }
        
        operation = op
        input = nil
        inputString = ""
        hasPoint = false
        fractionDigits = 0
        
        if op == .sign || op == .perc {
            if let currentResult = result {
                do {
                    let newResult = try performOperation(currentResult, op, 0.0)
                    result = newResult
                    delegate?.calculatorDidUpdateValue(self, with: newResult, valuePrecision: fractionDigits(for: newResult))
                } catch {
                    delegate?.calculatorDidNotCompute(self, withError: error.localizedDescription)
                }
            }
        }
    }
    
    func compute() {
        guard let currentInput = input, let currentOperation = operation, let currentResult = result else {
            return
        }
        
        do {
            let newResult = try performOperation(currentResult, currentOperation, currentInput)
            result = newResult
            operation = nil
            input = nil
            inputString = ""
            hasPoint = false
            fractionDigits = 0
            delegate?.calculatorDidUpdateValue(self, with: newResult, valuePrecision: fractionDigits(for: newResult))
        } catch {
            delegate?.calculatorDidNotCompute(self, withError: error.localizedDescription)
        }
    }
    
    func clear() {
        input = nil
        inputString = ""
        hasPoint = false
        fractionDigits = 0
        delegate?.calculatorDidClear(self, withDefaultValue: 0.0, defaultPrecision: 0)
    }
    
    func reset() {
        result = nil
        operation = nil
        input = nil
        inputString = ""
        hasPoint = false
        fractionDigits = 0
        delegate?.calculatorDidClear(self, withDefaultValue: 0.0, defaultPrecision: 0)
    }
}

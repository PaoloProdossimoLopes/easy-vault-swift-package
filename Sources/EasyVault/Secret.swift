import Foundation

public struct Secret: Sendable {
    public let rawValue: Data
    
    package init(rawValue: Data) {
        self.rawValue = rawValue
    }
}

extension Secret: ExpressibleByStringLiteral {
    public init(stringLiteral value: StringLiteralType) {
        self.init(rawValue: Data(value.utf8))
    }
}

extension Secret: ExpressibleByBooleanLiteral {
    public init(booleanLiteral value: BooleanLiteralType) {
        let kTrue: UInt8 = 1
        let kFalse: UInt8 = 0
        self.init(rawValue: Data([value ? kTrue : kFalse]))
    }
}

extension Secret: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: IntegerLiteralType) {
        self.init(stringLiteral: String(value))
    }
}

extension Secret: ExpressibleByFloatLiteral {
    public init(floatLiteral value: FloatLiteralType) {
        self.init(stringLiteral: String(value))
    }
}

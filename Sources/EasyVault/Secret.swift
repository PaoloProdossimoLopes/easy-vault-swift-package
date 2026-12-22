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
        self.init(rawValue: Data([value ? 1 : 0]))
    }
}

extension Secret: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: IntegerLiteralType) {
        self.init(rawValue: Data(String(value).utf8))
    }
}

extension Secret: ExpressibleByFloatLiteral {
    public init(floatLiteral value: FloatLiteralType) {
        self.init(rawValue: Data(String(value).utf8))
    }
}

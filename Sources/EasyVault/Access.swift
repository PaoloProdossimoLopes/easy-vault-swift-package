import Foundation

public struct Access: Sendable {
    public let key: String
    public let isBiometricRequired: Bool
    
    public init(key: String) {
        self.init(key: key, isBiometricRequired: false)
    }
    
    public init(key: String, isBiometricRequired: Bool) {
        self.key = key
        self.isBiometricRequired = isBiometricRequired
    }
}

extension Access: ExpressibleByStringLiteral {
    public init(stringLiteral value: String) {
        self.init(key: value)
    }
}

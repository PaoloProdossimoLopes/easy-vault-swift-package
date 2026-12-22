@_exported import EasyVault

import Foundation
import Security

public final class EasyKeychainVault: Vault {
    private let identifier: String
    
    public init(identifier: String) {
        self.identifier = identifier
    }
    
    public func get(by access: Access) throws (GetSecretError) -> Secret? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: identifier,
            kSecAttrAccount as String: access.key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var reference: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &reference)
        
        guard status == errSecSuccess, let data = reference as? Data else { return nil }
        
        return Secret(rawValue: data)
    }
    
    public func set(value secret: Secret, for access: Access) throws (SetSecretError) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: identifier,
            kSecAttrAccount as String: access.key
        ]
        
        let attributes: [String: Any] = [
            kSecValueData as String: secret.rawValue
        ]
        
        let updateStatus = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        guard updateStatus == errSecItemNotFound else {
            guard updateStatus == errSecSuccess else { throw .operationFail }
            return
        }
        var newItem = query
        newItem[kSecValueData as String] = secret.rawValue
        let addStatus = SecItemAdd(newItem as CFDictionary, nil)
        guard addStatus == errSecSuccess else { throw GenericVaultError.operationFail }
    }
    
    public func delete(by access: Access) throws (DeleteSecretError) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: identifier,
            kSecAttrAccount as String: access.key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        
        guard status == errSecSuccess || status == errSecItemNotFound else { throw .operationFail }
    }
}


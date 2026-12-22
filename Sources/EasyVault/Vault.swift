import Foundation

public protocol Vault: Sendable {
    func get(by access: Access) throws (GetSecretError) -> Secret?
    func set(value: Secret, for access: Access) throws (SetSecretError)
    func delete(by access: Access) throws (DeleteSecretError)
}

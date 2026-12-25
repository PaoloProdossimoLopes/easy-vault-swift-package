---
name: easy-vault-swift-package-guide
description: Use when integrating EasyVault into a Swift feature, creating the Keychain adapter at the app's composition root, or replacing the Keychain with a local vault in tests and previews.
---

# EasyVault

## Inject `Vault` into the feature

Link only `EasyVault` to the feature target and receive `any Vault` through the initializer. The feature owns its access key and never imports the Security framework. Here, `SessionFeature` is the consumer's module.

Use string literals for text secrets and read the stored value from `Secret.rawValue`. Handle a missing secret as `nil`.

```swift
import EasyVault

public struct SessionStore {
    private let vault: any Vault
    private let access = Access(key: "session-token")

    public init(vault: any Vault) {
        self.vault = vault
    }

    public func save(_ token: String) throws {
        try vault.set(value: Secret(stringLiteral: token), for: access)
    }

    public func load() throws -> String? {
        guard let secret = try vault.get(by: access) else { return nil }
        return String(data: secret.rawValue, encoding: .utf8)
    }

    public func remove() throws {
        try vault.delete(by: access)
    }
}
```

## Create the Keychain adapter at the app's composition root

Link `EasyKeychainVault` to the app target. Create the adapter once with a stable identifier, such as the app's bundle identifier, and pass it where the feature is built. The adapter re-exports `EasyVault`, so the app needs no separate import. Omit `import SessionFeature` if the feature lives in the app target.

Use a different identifier for each app or module whose secrets must stay separate. The adapter stores values as generic passwords under that identifier and the access key.

```swift
import EasyKeychainVault
import SessionFeature

let vault: any Vault = EasyKeychainVault(identifier: "com.example.myapp")
let session = SessionStore(vault: vault)

try session.save("YOUR_SESSION_TOKEN")
print(try session.load() ?? "No session")
```

`Access.isBiometricRequired` is available in the API, but `EasyKeychainVault` does not enforce biometric authentication yet.

## Replace the Keychain in tests and previews

Link the feature and `EasyVault` to the test target. Conform a local type to `Vault` so tests run without Keychain access and can inspect stored values.

```swift
import EasyVault

final class InMemoryVault: Vault, @unchecked Sendable {
    private var secrets: [String: Secret] = [:]

    func get(by access: Access) throws (GetSecretError) -> Secret? {
        secrets[access.key]
    }

    func set(value: Secret, for access: Access) throws (SetSecretError) {
        secrets[access.key] = value
    }

    func delete(by access: Access) throws (DeleteSecretError) {
        secrets.removeValue(forKey: access.key)
    }
}
```

```swift
import SessionFeature
import Testing

@Test func savesAndRemovesSessionToken() throws {
    let session = SessionStore(vault: InMemoryVault())

    try session.save("session-token")
    #expect(try session.load() == "session-token")

    try session.remove()
    #expect(try session.load() == nil)
}
```

`get(by:)` returns `nil` when the secret is missing, `set(value:for:)` replaces an existing value, and `delete(by:)` succeeds when the secret is already missing.

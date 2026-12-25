**English** · [Português (Brasil)](i18n/README.pt-BR.md) · [Español](i18n/README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-vault-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-vault-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyVault

Store and read secrets in Swift behind a small interface, with a Keychain adapter for the app.

```swift
import EasyKeychainVault

let vault = EasyKeychainVault(identifier: "com.example.myapp")
try vault.set(value: "YOUR_SECRET_VALUE", for: "session-token")
print(try vault.get(by: "session-token")?.rawValue.count ?? 0)
```

## Overview

**EasyVault** defines the `Vault` protocol and its value types. **EasyKeychainVault** stores secrets in the Apple Keychain. Your app chooses the implementation and injects `any Vault` into each feature.

### ✨ Features

- Read, store, update and delete secrets through `Vault`.
- Keep each app or module isolated with its own Keychain identifier.
- Depend on `EasyVault` without importing the Security framework.
- Replace the Keychain with an in-memory implementation in tests and previews.

## Why use EasyVault?

Calling `SecItemCopyMatching` inside a feature ties every test to the simulator or device Keychain. Inject `any Vault` instead: the app supplies `EasyKeychainVault`, and each test supplies its own storage.

## Installation

### Swift Package Manager

In Xcode, add `https://github.com/PaoloProdossimoLopes/easy-vault-swift-package.git` as a package dependency starting at `0.1.0`. Link `EasyVault` to feature targets and `EasyKeychainVault` to the app.

For Swift Package Manager, add this dependency to `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-vault-swift-package.git", from: "0.1.0")
]
```

Connect the targets in your package. Here, `SessionFeature` is a module you create in your app.

```swift
targets: [
    .target(
        name: "SessionFeature",
        dependencies: [
            .product(name: "EasyVault", package: "easy-vault-swift-package")
        ]
    ),
    .executableTarget(
        name: "App",
        dependencies: [
            "SessionFeature",
            .product(name: "EasyKeychainVault", package: "easy-vault-swift-package")
        ]
    ),
    .testTarget(
        name: "SessionFeatureTests",
        dependencies: [
            "SessionFeature",
            .product(name: "EasyVault", package: "easy-vault-swift-package")
        ]
    )
]
```

### Coding agents

The [agent guide](skills/easy-vault-swift-package-guide/SKILL.md) explains when to depend on `EasyVault`, how to create the Keychain adapter at the app's composition root, and how to use a local vault in tests. From the consumer project, run

```sh
npx skills add PaoloProdossimoLopes/easy-vault-swift-package --skill easy-vault-swift-package-guide
```

For manual installation, copy the [skill folder](skills/easy-vault-swift-package-guide/) into `.agents/skills/`. Install the Swift package separately.

## Examples

### 1. Use the protocol inside `SessionFeature`

Depend only on `EasyVault` and receive `any Vault` in the initializer. The feature chooses the access key and never imports the Security framework.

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

### 2. Create the Keychain adapter in the app

Create `EasyKeychainVault` once with a stable identifier, such as your app's bundle identifier. The adapter re-exports `EasyVault`. Omit `import SessionFeature` if the feature lives in the app target.

```swift
import EasyKeychainVault
import SessionFeature

let vault: any Vault = EasyKeychainVault(identifier: "com.example.myapp")
let session = SessionStore(vault: vault)

try session.save("YOUR_SESSION_TOKEN")
print(try session.load() ?? "No session")
```

The identifier maps to the Keychain service, so use a different value for each app or module whose secrets must stay separate. `get(by:)` returns `nil` when the secret does not exist, `set(value:for:)` replaces an existing secret, and `delete(by:)` does nothing when the secret is already missing. `Secret` values stored with `set` can be read back as raw `Data`, including empty and binary values.

`Access` includes `isBiometricRequired`, but `EasyKeychainVault` currently stores every item with the default Keychain accessibility and does not enforce biometric authentication.

### 3. Test the feature with a local vault

Link `SessionFeature` and `EasyVault` to the test target. Store values in a dictionary so the tests run without Keychain access.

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

Run `swift test` from your package root. The tests require no Keychain access.

## Supported platforms

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Author

Created by [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)

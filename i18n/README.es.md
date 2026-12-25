[English](../README.md) · [Português (Brasil)](README.pt-BR.md) · **Español**

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-vault-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-vault-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyVault

Almacena y lee secretos en Swift detrás de una interfaz pequeña, con un adaptador de Keychain para la app.

```swift
import EasyKeychainVault

let vault = EasyKeychainVault(identifier: "com.example.myapp")
try vault.set(value: "YOUR_SECRET_VALUE", for: "session-token")
print(try vault.get(by: "session-token")?.rawValue.count ?? 0)
```

## Descripción general

**EasyVault** define el protocolo `Vault` y sus tipos de valor. **EasyKeychainVault** almacena secretos en el Keychain de Apple. La app elige la implementación e inyecta `any Vault` en cada funcionalidad.

### ✨ Características

- Lee, almacena, actualiza y elimina secretos mediante `Vault`.
- Aísla cada app o módulo con su propio identificador de Keychain.
- Depende de `EasyVault` sin importar el framework Security.
- Sustituye el Keychain por una implementación en memoria en pruebas y vistas previas.

## ¿Por qué usar EasyVault?

Llamar a `SecItemCopyMatching` dentro de una funcionalidad ata todas las pruebas al Keychain del simulador o dispositivo. Inyecta `any Vault`: la app proporciona `EasyKeychainVault` y cada prueba proporciona su propio almacenamiento.

## Instalación

### Swift Package Manager

En Xcode, agrega `https://github.com/PaoloProdossimoLopes/easy-vault-swift-package.git` como dependencia del paquete a partir de `0.1.0`. Vincula `EasyVault` a los targets de funcionalidades y `EasyKeychainVault` a la app.

En Swift Package Manager, agrega esta dependencia a `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-vault-swift-package.git", from: "0.1.0")
]
```

Conecta los targets en tu paquete. Aquí, `SessionFeature` es un módulo que creas en tu app.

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

### Agentes de programación

La [guía para agentes](../skills/easy-vault-swift-package-guide/SKILL.md) explica cuándo depender de `EasyVault`, cómo crear el adaptador de Keychain en la raíz de composición de la app y cómo usar un almacén local en las pruebas. Desde el proyecto consumidor, ejecuta

```sh
npx skills add PaoloProdossimoLopes/easy-vault-swift-package --skill easy-vault-swift-package-guide
```

Para instalación manual, copia la [carpeta de la skill](../skills/easy-vault-swift-package-guide/) en `.agents/skills/`. Instala el paquete Swift por separado.

## Ejemplos

### 1. Usa el protocolo dentro de `SessionFeature`

Depende solo de `EasyVault` y recibe `any Vault` en el inicializador. La funcionalidad elige la clave de acceso y nunca importa el framework Security.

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

### 2. Crea el adaptador de Keychain en la app

Crea `EasyKeychainVault` una vez con un identificador estable, como el bundle identifier de la app. El adaptador reexporta `EasyVault`. Omite `import SessionFeature` si la funcionalidad está en el target de la app.

```swift
import EasyKeychainVault
import SessionFeature

let vault: any Vault = EasyKeychainVault(identifier: "com.example.myapp")
let session = SessionStore(vault: vault)

try session.save("YOUR_SESSION_TOKEN")
print(try session.load() ?? "No session")
```

El identificador corresponde al servicio de Keychain, así que usa un valor diferente para cada app o módulo cuyos secretos deban permanecer separados. `get(by:)` devuelve `nil` cuando el secreto no existe, `set(value:for:)` reemplaza un secreto existente y `delete(by:)` no hace nada cuando el secreto ya no existe. Los valores `Secret` almacenados con `set` se pueden leer de vuelta como `Data` sin procesar, incluidos valores vacíos y binarios.

`Access` incluye `isBiometricRequired`, pero `EasyKeychainVault` actualmente almacena cada elemento con la accesibilidad predeterminada de Keychain y no exige autenticación biométrica.

### 3. Prueba la funcionalidad con un almacén local

Vincula `SessionFeature` y `EasyVault` al target de pruebas. Almacena valores en un diccionario para que las pruebas se ejecuten sin acceso a Keychain.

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

Ejecuta `swift test` desde la raíz de tu paquete. Las pruebas no requieren acceso a Keychain.

## Plataformas compatibles

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Autor

Creado por [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)

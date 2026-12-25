[English](../README.md) · **Português (Brasil)** · [Español](README.es.md)

[![Swift Package Manager](https://github.com/PaoloProdossimoLopes/easy-vault-swift-package/actions/workflows/build_and_test_packages.yml/badge.svg?branch=main)](https://github.com/PaoloProdossimoLopes/easy-vault-swift-package/actions/workflows/build_and_test_packages.yml)

# EasyVault

Armazene e leia segredos em Swift por trás de uma interface pequena, com um adaptador de Keychain para o app.

```swift
import EasyKeychainVault

let vault = EasyKeychainVault(identifier: "com.example.myapp")
try vault.set(value: "YOUR_SECRET_VALUE", for: "session-token")
print(try vault.get(by: "session-token")?.rawValue.count ?? 0)
```

## Visão geral

**EasyVault** define o protocolo `Vault` e seus tipos de valor. **EasyKeychainVault** armazena segredos no Keychain da Apple. O app escolhe a implementação e injeta `any Vault` em cada funcionalidade.

### ✨ Recursos

- Leia, armazene, atualize e exclua segredos por meio de `Vault`.
- Isole cada app ou módulo com seu próprio identificador do Keychain.
- Dependa de `EasyVault` sem importar o framework Security.
- Substitua o Keychain por uma implementação em memória nos testes e previews.

## Por que usar EasyVault?

Chamar `SecItemCopyMatching` dentro de uma funcionalidade prende todos os testes ao Keychain do simulador ou dispositivo. Injete `any Vault`: o app fornece `EasyKeychainVault` e cada teste fornece o próprio armazenamento.

## Instalação

### Swift Package Manager

No Xcode, adicione `https://github.com/PaoloProdossimoLopes/easy-vault-swift-package.git` como dependência do pacote a partir de `0.1.0`. Vincule `EasyVault` aos targets de funcionalidades e `EasyKeychainVault` ao app.

No Swift Package Manager, adicione esta dependência ao `Package.swift`.

```swift
dependencies: [
    .package(url: "https://github.com/PaoloProdossimoLopes/easy-vault-swift-package.git", from: "0.1.0")
]
```

Conecte os targets no seu pacote. Aqui, `SessionFeature` é um módulo que você cria no seu app.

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

### Agentes de programação

O [guia para agentes](../skills/easy-vault-swift-package-guide/SKILL.md) explica quando depender de `EasyVault`, como criar o adaptador do Keychain na raiz de composição do app e como usar um cofre local nos testes. No projeto consumidor, execute

```sh
npx skills add PaoloProdossimoLopes/easy-vault-swift-package --skill easy-vault-swift-package-guide
```

Para instalação manual, copie a [pasta da skill](../skills/easy-vault-swift-package-guide/) para `.agents/skills/`. Instale o pacote Swift separadamente.

## Exemplos

### 1. Use o protocolo dentro de `SessionFeature`

Dependa somente de `EasyVault` e receba `any Vault` no inicializador. A funcionalidade escolhe a chave de acesso e nunca importa o framework Security.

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

### 2. Crie o adaptador do Keychain no app

Crie `EasyKeychainVault` uma vez com um identificador estável, como o bundle identifier do app. O adaptador reexporta `EasyVault`. Omita `import SessionFeature` se a funcionalidade estiver no target do app.

```swift
import EasyKeychainVault
import SessionFeature

let vault: any Vault = EasyKeychainVault(identifier: "com.example.myapp")
let session = SessionStore(vault: vault)

try session.save("YOUR_SESSION_TOKEN")
print(try session.load() ?? "No session")
```

O identificador corresponde ao serviço do Keychain, então use um valor diferente para cada app ou módulo cujos segredos precisam ficar separados. `get(by:)` retorna `nil` quando o segredo não existe, `set(value:for:)` substitui um segredo existente e `delete(by:)` não faz nada quando o segredo já está ausente. Valores `Secret` armazenados com `set` podem ser lidos de volta como `Data` bruto, inclusive valores vazios e binários.

`Access` inclui `isBiometricRequired`, mas `EasyKeychainVault` atualmente armazena todo item com a acessibilidade padrão do Keychain e não exige autenticação biométrica.

### 3. Teste a funcionalidade com um cofre local

Vincule `SessionFeature` e `EasyVault` ao target de testes. Armazene valores em um dicionário para que os testes rodem sem acesso ao Keychain.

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

Execute `swift test` na raiz do seu pacote. Os testes não exigem acesso ao Keychain.

## Plataformas suportadas

- iOS 15+, macOS 12+, tvOS 15+, watchOS 10+, visionOS 1+
- Swift 6.4+

## Autor

Criado por [Paolo Prodossimo Lopes](https://github.com/PaoloProdossimoLopes)

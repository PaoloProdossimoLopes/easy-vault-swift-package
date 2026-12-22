@testable import EasyKeychainVault

import Security
import Foundation
import Testing

@Suite("EasyKeychainVault")
struct EasyKeychainVaultTests {

    @Test
    func `should return nil when the secret does not exist`() throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }

        let result = try sut.vault.get(by: sut.access)

        #expect(result == nil)
    }

    @Test
    func `should store and retrieve a secret`() throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }

        try sut.vault.set(value: "secret-value", for: sut.access)

        #expect(try sut.vault.get(by: sut.access)?.rawValue == Data("secret-value".utf8))
    }

    @Test(arguments: ["first", "second"])
    func `should update an existing secret`(value: String) throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }
        try sut.vault.set(value: "initial", for: sut.access)

        try sut.vault.set(value: Secret(stringLiteral: value), for: sut.access)

        #expect(try sut.vault.get(by: sut.access)?.rawValue == Data(value.utf8))
    }

    @Test
    func `should isolate secrets by account`() throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }
        let otherAccess = Access(key: "other-account")
        try sut.vault.set(value: "value", for: sut.access)

        #expect(try sut.vault.get(by: otherAccess) == nil)
    }

    @Test
    func `should delete a secret and allow deleting a missing secret`() throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }
        try sut.vault.set(value: "value", for: sut.access)

        try sut.vault.delete(by: sut.access)
        try sut.vault.delete(by: sut.access)

        #expect(try sut.vault.get(by: sut.access) == nil)
    }

    private func makeSut() -> (vault: EasyKeychainVault, access: Access, identifier: String) {
        let identifier = "EasyKeychainVaultTests.\(UUID().uuidString)"
        return (EasyKeychainVault(identifier: identifier), Access(key: "test-account"), identifier)
    }

    private func cleanup(_ identifier: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: identifier
        ]
        SecItemDelete(query as CFDictionary)
    }
}

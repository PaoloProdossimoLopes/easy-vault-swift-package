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
    func `should isolate secrets by identifier`() throws {
        let first = makeSut()
        let secondIdentifier = "EasyKeychainVaultTests.\(UUID().uuidString)"
        let secondVault = EasyKeychainVault(identifier: secondIdentifier)
        defer {
            cleanup(first.identifier)
            cleanup(secondIdentifier)
        }
        try first.vault.set(value: "first-value", for: first.access)
        try secondVault.set(value: "second-value", for: first.access)

        #expect(try first.vault.get(by: first.access)?.rawValue == Data("first-value".utf8))
        #expect(try secondVault.get(by: first.access)?.rawValue == Data("second-value".utf8))
    }

    @Test
    func `should store and retrieve empty and binary secrets`() throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }
        let binaryAccess = Access(key: "binary-account")
        let binaryValue = Data([0x00, 0xFF, 0x10, 0x80])

        try sut.vault.set(value: Secret(rawValue: Data()), for: sut.access)
        try sut.vault.set(value: Secret(rawValue: binaryValue), for: binaryAccess)

        #expect(try sut.vault.get(by: sut.access)?.rawValue == Data())
        #expect(try sut.vault.get(by: binaryAccess)?.rawValue == binaryValue)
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

    @Test
    func `should preserve other account secrets when deleting`() throws {
        let sut = makeSut()
        defer { cleanup(sut.identifier) }
        let otherAccess = Access(key: "other-account")
        try sut.vault.set(value: "first", for: sut.access)
        try sut.vault.set(value: "second", for: otherAccess)

        try sut.vault.delete(by: sut.access)

        #expect(try sut.vault.get(by: sut.access) == nil)
        #expect(try sut.vault.get(by: otherAccess)?.rawValue == Data("second".utf8))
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

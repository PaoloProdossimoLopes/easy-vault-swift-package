public enum GetSecretError: Error {
    case operationFail
}

public typealias SetSecretError = GenericVaultError

public typealias DeleteSecretError = GenericVaultError

public enum GenericVaultError: Error {
    case notFound
    case operationFail
}

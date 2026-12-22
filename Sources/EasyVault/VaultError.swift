public typealias GetSecretError = GenericVaultError
public typealias SetSecretError = GenericVaultError
public typealias DeleteSecretError = GenericVaultError

public enum GenericVaultError: Error {
    case operationFail
}

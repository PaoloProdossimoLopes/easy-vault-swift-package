## Comandos

- Para validar sempre use o comando `swift test` para compilar e executar os testes do projeto
- Para validar o workflow da CI use o comando `actionlint`

## Estrutura

```md
Sources/
  |_ EasyVault/ <!-- Modulo de interface (shallow) -->
  |_ EasyKeychainVault/ <!-- Modulo de implementacao concreta (deep) -->
Tests/
  |_ EasyKeychainVaultTests/ <!-- Onde os testes do modulo de implementacao concreta vivem e que replicam a mesma estrutura que o modulo de implementacao (como um espelho) -->
```

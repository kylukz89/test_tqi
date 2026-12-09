# Rick & Morty Explorer

Aplicativo iOS em SwiftUI para explorar personagens da API oficial do Rick and Morty, pesquisar, paginar e manter favoritos localmente.

## Requisitos

- Xcode 16 ou superior
- iOS 17.0+
- Swift 5+

## Arquitetura

O projeto usa MVVM-C com uma separação pragmática entre `Core`, `Domain`, `Data` e `Presentation`:

- `App`: composição das dependências e navegação.
- `Core`: networking, erros, logging e tokens visuais compartilhados.
- `Domain`: entidades e contratos utilizados pela apresentação.
- `Data`: DTOs, integração com a API e persistência SwiftData.
- `Presentation`: telas, estados de UI e ViewModels isoladas em `@MainActor`.
- `Presentation/Shared`: componentes reutilizáveis de imagem, favoritos e campos de detalhe.
- `Tests`: doubles determinísticos e testes de comportamento.

As dependências são injetadas por inicialização. A tela não conhece a implementação concreta do repositório, e o `AppCoordinator` concentra as rotas do `NavigationStack`.

## Decisões técnicas

- Forçado loading de 1.5s ao final da paginação pra dar tempo de ver o efeito.
- `URLSession` com `async/await`, timeout, validação de status HTTP e retry limitado para falhas recuperáveis.
- A API retorna HTTP 404 quando uma busca não encontra personagens; isso é convertido em uma página vazia, não em erro de tela.
- Cada carregamento possui um token de geração. Assim, respostas antigas ou canceladas não sobrescrevem uma busca mais recente.
- A paginação mantém os itens atuais visíveis e bloqueia requisições duplicadas.
- Favoritos são persistidos com SwiftData e compartilhados entre listagem, detalhes e aba de favoritos.
- `AsyncImage` fornece carregamento assíncrono e placeholder nativo, sem adicionar dependência externa.
- Textos de interface ficam em `Resources/en.lproj/Localizable.strings` e são acessados por `AppStrings`, mantendo as Views livres de strings hardcoded.
- UIKit não foi usado: não havia uma necessidade funcional que justificasse introduzir interoperabilidade artificial.
- Crashlytics/Firebase não foram adicionados. Em produção, a integração seria feita no target de release, usando configuração segura e um adapter de observabilidade, sem credenciais no repositório.

## Testes

Os testes usam repositórios em memória e spies, sem chamadas HTTP reais ou `sleep` arbitrário. Para executar:

```bash
xcodebuild test -project RickMortyExplorer.xcodeproj -scheme RickMortyExplorer -destination 'platform=iOS Simulator,name=iPhone 16'
```

# test_tqi

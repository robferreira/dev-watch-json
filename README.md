# DevWatch JSON

Dashboard pessoal para o Apple Watch SE 3. A tela mostra um `status.json` em editor, no tema escuro ou no tema claro, com data, hora, passos, temperatura e bateria. O app é somente watchOS, sem aplicativo de iPhone.

Este repositório foi escrito no Windows. Ele ainda não foi aberto no Xcode, não foi compilado e não foi instalado em um Apple Watch.

## 1. Visão geral

O relógio exibe um arquivo JSON, não um painel de fitness. O horário é a linha maior. Os outros valores ficam no tamanho do código. Toque em `···` para alternar entre o tema escuro e o tema claro. A escolha fica gravada no relógio. A prévia tem os botões Escuro e Claro.

```json
{
  "date": "seg, 16 nov",
  "time": "14:01",
  "steps": 8241,
  "weather": {
    "temp": "23°C"
  },
  "battery": "78%"
}
```

Origem de cada campo:

| Campo | Tipo na tela | Origem |
| --- | --- | --- |
| `date` | string curta no idioma do relógio, como `seg, 16 nov` | calendário, fuso e idioma do sistema |
| `time` | string `HH:mm`, em verde | relógio, atualizado a cada minuto |
| `steps` | número inteiro | HealthKit, passos de hoje |
| `weather.temp` | string com `°C` | WeatherKit, quando a conta permitir |
| `battery` | string com `%` | `WKInterfaceDevice` |

Com o relógio em inglês, a mesma data aparece como `mon, 16 nov`. A ordem continua dia da semana, número e mês, para a linha caber igual.

Sem dado, `steps` e `battery` aparecem como `null`. `weather` aparece como `"--"`. Um valor já mostrado não é apagado se a consulta seguinte falhar.

Enquanto `AppConfiguration.usesWeatherKit` estiver `false`, o app instalado não inventa temperatura. A linha fica `"--"`. A prévia web e o preview do Xcode usam `23°C` só para avaliar o layout.

## 2. Requisitos do ambiente Windows

- Windows 10 ou 11
- Cursor, para editar o Swift e a prévia
- Git
- Um navegador (Edge ou Chrome) para `Preview/index.html`

O Windows não compila watchOS. Xcode, simulador e assinatura ficam no Mac.

O Swift não estava instalado nesta máquina. Os testes em `Tests/` foram escritos, mas não executados aqui.

## 3. Estrutura de diretórios

```text
DevWatchJSON/
├── App/DevWatchJSONApp.swift
├── Models/WatchStatus.swift
├── Formatting/
│   ├── StatusFormatting.swift
│   └── StatusJSON.swift
├── ViewModels/WatchStatusViewModel.swift
├── Views/
│   ├── StatusView.swift
│   ├── JSONRowView.swift
│   ├── TimeRowView.swift
│   ├── JSONMetrics.swift
│   └── View+OnValueChange.swift
├── Services/
│   ├── Protocols/ServiceProtocols.swift
│   ├── DateTimeService.swift
│   └── WeatherCache.swift
├── Platform/
│   ├── HealthService.swift
│   ├── WeatherKitService.swift
│   ├── BatteryService.swift
│   └── AppDependencies.swift
├── Mocks/
├── Theme/
└── Resources/
    ├── Info.plist
    ├── DevWatchJSON.entitlements
    ├── PrivacyInfo.xcprivacy
    └── Assets.xcassets
Preview/index.html
Tests/
Package.swift
```

`Package.swift` testa só o que usa Foundation. `Platform/`, `Views/`, `App/` e as cores de SwiftUI ficam de fora desse pacote porque dependem do SDK da Apple.

Não há `.xcodeproj` neste repositório. Gerar um projeto watchOS inválido no Windows seria pior do que criar o projeto pelo modelo do Xcode.

## 4. Como abrir a prévia web no Cursor

1. Abra `Preview/index.html`.
2. Clique com o botão direito e escolha abrir no navegador, ou use o Live Preview do Cursor.
3. A página mostra a tela de 40 mm em escala 2. Dá para alternar para 44 mm.
4. Os botões trocam permissão, zero passos, falta de rede, bateria desconhecida e um número grande de passos.
5. A hora local muda quando o minuto vira. Não há timer de um segundo.
6. O relatório embaixo da página diz se o JSON coube na área útil estimada.

A fonte da prévia é Cascadia Mono ou Consolas. No relógio, o SwiftUI usa a fonte monoespaçada do sistema. O encaixe final é decidido no dispositivo por `ViewThatFits`, com os mesmos três degraus: texto 11/10/9 pt e hora 13/12/11 pt.

Na verificação desta prévia no navegador, a tela de 40 mm coube no degrau do meio (texto 10 pt, hora 12 pt, linha de 154 px numa área útil de 154 px). A de 44 mm coube no degrau maior (texto 11 pt, hora 13 pt, linha de 170 px numa área útil de 176 px). Amostra, `128450` passos e bateria `null` couberam sem rolagem. Isso usa Cascadia Mono, não a fonte do relógio.

A prévia não substitui o app.

## 5. Como versionar o projeto no GitHub

O remoto ainda não foi criado por este trabalho. No Windows, na pasta do projeto:

```powershell
git init
git add .
git status
git commit -m "Adiciona o app watchOS DevWatch JSON e a prévia web."
```

Crie um repositório **privado** e envie:

```powershell
gh repo create DevWatchJSON --private --source=. --remote=origin --push
```

Não coloque no Git certificado, perfil de provisionamento, senha ou chave privada. O `.gitignore` já deixa de fora `xcuserdata` e `DerivedData`.

No Mac, clone o mesmo repositório privado. Edite no Windows, commit, push, e no Mac `git pull` antes de compilar.

## 6. Como preparar o MacBook Neo

1. Atualize o macOS para a versão exigida pelo Xcode que você vai instalar.
2. Instale o Xcode pela App Store. Abra uma vez e aceite a licença.
3. Em Xcode → Settings → Platforms, baixe o simulador do watchOS se ele não vier junto.
4. Entre com o ID Apple em Xcode → Settings → Accounts.
5. Instale o Git se o macOS pedir as command line tools: `xcode-select --install`.
6. Clone o repositório privado.

O Apple Watch SE 3 foi lançado com watchOS 26. Um app com alvo menor instala nesse sistema. O SE 3 não precisa rodar o watchOS 9. O piso 9.0 é o piso das APIs usadas, principalmente o WeatherKit.

## 7. Como instalar e configurar o Xcode

1. Abra o Xcode pelo menos uma vez.
2. Settings → Locations: confirme que a Command Line Tools aponta para esse Xcode.
3. No Terminal do Mac, `swift test` na raiz do repositório roda os testes de lógica. Isso usa o Swift do Xcode e não precisa do simulador do relógio.
4. Se `swift test` falhar por versão do Swift, use o Xcode atual. O pacote pede Swift tools 6.0.

Anote o menor deployment target de watchOS que o Xcode mostra. Se for maior que 9.0, use esse valor no projeto e em `MinimumOSVersion` no `Info.plist`. Não use uma versão maior do que o watchOS do SE 3.

## 8. Como criar ou abrir o projeto watchOS

Crie o projeto no Mac. Não copie um `.xcodeproj` feito à mão.

1. File → New → Project.
2. Plataforma watchOS. Modelo App.
3. Product Name: `DevWatchJSON`.
4. Interface: SwiftUI. Language: Swift.
5. Não marque complication nem notificação, se o assistente oferecer.
6. O modelo deve ser um app só do relógio, sem target de iPhone. Se aparecer "Watch App for Existing iOS App" ou "iOS App with Watch App", não use.
7. Confirme no navegador do projeto que existe um único target de aplicativo watchOS.
8. Apague o `ContentView.swift` gerado, se ele não for usado.
9. Não arraste a pasta `DevWatchJSON` inteira para o target. O pacote `DevWatchCore` já compila Models, Formatting, ViewModels, Services, Mocks e `Theme/DevWatchPalette.swift`. Incluir esses arquivos de novo duplica o módulo.
10. O `project.xcproj` já inclui, como pastas sincronizadas e sem cópia, `DevWatchJSON/App`, `Views` e `Platform`. A pasta `Theme` entra no mesmo target, com `DevWatchPalette.swift` excluído, porque esse arquivo já pertence ao `DevWatchCore`. Não recrie symlinks dessas pastas dentro de `XcodeApp`.

11. Deployment target: o menor valor oferecido que seja pelo menos 9.0.
12. Em Build Settings, Swift Language Version 6 e Strict Concurrency Complete, se o Xcode expuser essas opções.
13. Bundle identifier: um ID seu, por exemplo `com.seunome.devwatchjson`. O mesmo ID entra no App ID do portal se você usar conta de desenvolvedor.
14. Display name: `DevWatch JSON`.
15. Em General, desligue "Supports Running Without iOS App Installation" se o target já for watch-only. Não crie um app de iPhone para "completar" o projeto.
16. Adicione `Assets.xcassets` ao target. O ícone do app ainda não foi desenhado. O Xcode aceita um placeholder para desenvolvimento. Inclua um App Icon de watchOS antes de se importar com a aparência na grade de apps.
17. Compare o `Info.plist` gerado com `DevWatchJSON/Resources/Info.plist`. Mantenha as chaves que o modelo escreveu. Garanta estas:
    - `NSHealthShareUsageDescription`
    - `NSLocationWhenInUseUsageDescription`
    - `WKWatchOnly` = YES
    - `CFBundleDisplayName` = DevWatch JSON
    - `ITSAppUsesNonExemptEncryption` = NO
18. Se o modelo já tiver `GENERATE_INFOPLIST_FILE = YES`, coloque os textos de privacidade na aba Info do target em vez de substituir o plist inteiro às cegas.
19. Aponte Code Signing Entitlements para `DevWatchJSON/Resources/DevWatchJSON.entitlements`, ou deixe o Xcode criar o entitlements ao marcar a capability HealthKit. O conteúdo precisa ter `com.apple.developer.healthkit` = true.
20. Inclua `PrivacyInfo.xcprivacy` no target.

Chaves conferidas em documentação pública: `WKWatchOnly` marca app sem companion iOS. Não ligue `WKRunsIndependentlyOfCompanionApp` junto com um app watch-only. Se o Xcode reclamar de `WKApplication`, fique com a chave que o modelo gerou.

`MinimumOSVersion` deste plist está em 9.0. Altere se o deployment target do projeto for outro.

## 9. Como configurar o HealthKit

1. No target, Signing & Capabilities → + → HealthKit.
2. Não marque background delivery.
3. O texto de uso é o de leitura, não o de escrita. O app não grava dados de saúde.
4. No relógio, o sistema pede autorização na primeira abertura.
5. O HealthKit não diz se a leitura foi aceita. Se a pessoa negar, a consulta parece vazia ou falha. O app trata erro de autorização como `null` em `steps`. Zero passo de verdade aparece como `0`.

A consulta é `HKStatisticsQuery` de `HKQuantityTypeIdentifier.stepCount`, do início do dia local até agora, com `.cumulativeSum` e `.strictStartDate`. A soma acumulada é a forma do HealthKit de não duplicar fontes sobrepostas. Uma amostra que começou ontem e atravessou a meia-noite fica de fora.

O observador (`HKObserverQuery`) só existe com o app aberto. Não há `enableBackgroundDelivery`.

HealthKit em dispositivo físico normalmente exige o Apple Developer Program. A equipe gratuita do Xcode costuma falhar ao assinar essa capability. Confirme isso na aba Signing. Se a capability não puder ser assinada, o app não instala com o entitlements atual.

## 10. Como configurar o WeatherKit

O código real está em `WeatherKitService`. Ele não é usado até você mudar `AppConfiguration.usesWeatherKit` para `true`.

Para ligar:

1. Conta do Apple Developer Program. WeatherKit não entra na equipe pessoal gratuita.
2. No portal, App ID com a capability WeatherKit.
3. No Xcode, Signing & Capabilities → WeatherKit. Isso pede o entitlement `com.apple.developer.weatherkit`.
4. Só então adicione esse entitlement ao arquivo de entitlements. Sem o perfil, a assinatura falha. Por isso ele não está no arquivo hoje.
5. Mantenha `NSLocationWhenInUseUsageDescription`. O app pede localização quando em uso, com precisão de 1 km, uma leitura por consulta. Não pede localização sempre nem background.
6. Mude `usesWeatherKit` para `true`.
7. A Apple exige a atribuição legal do Apple Weather quando o dado é do WeatherKit. O serviço lê `WeatherAttribution.legalAttributionText` e a tela mostra essa linha só quando ela existe. Confirme o nome da propriedade no Xcode. Se o compilador recusar, ajuste só esse acesso. Não troque por um texto inventado.
8. A chamada usada é `WeatherService.shared.weather(for:including: .current)`. Confirme a assinatura no Xcode. O cache dura 30 minutos.

Sem rede, sem permissão ou sem entitlement, a primeira carga mostra `"--"`.

## 11. Como configurar a assinatura com a Conta Apple

1. No target, Signing & Capabilities.
2. Marque Automatically manage signing.
3. Escolha a Team da sua conta.
4. O bundle ID precisa ser único na equipe.
5. Se o Xcode pedir para registrar o App ID, aceite.
6. Conecte o iPhone emparelhado com o Apple Watch. O relógio precisa estar desbloqueado e confiado.
7. Não exporte certificado para este repositório.

Para instalar no SE 3 físico, a conta precisa conseguir assinar HealthKit. Veja a seção 9.

Não há configuração de App Store, TestFlight obrigatório nem distribuição pública neste MVP.

## 12. Como compilar e executar no simulador

1. No esquema, escolha um simulador de Apple Watch. Se existir Apple Watch SE 3, use-o. Se não existir, use um SE de 40 mm ou 44 mm. A resolução do SE 3 é a mesma desses tamanhos: 40 mm é 324×394 pixels e 44 mm é 368×448.
2. Run.
3. O simulador de watchOS abre sem um iPhone quando o app é watch-only.
4. Data e hora devem seguir o Mac.
5. Passos só aparecem se o simulador tiver amostras de Health. Dá para adicionar amostras pelo app Saúde do simulador pareado, quando ele existir.
6. Bateria no simulador muitas vezes volta `-1`. A tela mostra `null`. Isso não prova falha no relógio físico.
7. Clima continua `"--"` até o WeatherKit ser ligado.
8. Rode `swift test` no Terminal para a lógica. Rode também os testes do Xcode se você criar um target de teste e apontar os arquivos de `Tests/` para ele. O caminho previsto é `swift test`, porque o pacote já inclui esses arquivos.

Nada disso foi executado neste Windows.

## 13. Como instalar no Apple Watch físico

1. O SE 3 precisa estar emparelhado com um iPhone compatível. A ficha da Apple pede iPhone 11 ou posterior.
2. O relógio e o Mac precisam estar na mesma conta de desenvolvimento, com o dispositivo registrado se a assinatura exigir.
3. Desbloqueie o relógio e mantenha-o no carregador se a instalação falhar por bateria.
4. No Xcode, escolha o Apple Watch SE 3 como destino e aperte Run.
5. No relógio, aceite o perfil de desenvolvedor se o watchOS pedir: Ajustes → Geral → VPN e gerenciamento de dispositivo, ou o caminho equivalente da versão instalada.
6. Abra DevWatch JSON.
7. Aceite a leitura de passos. A temperatura real só entra depois da seção 10.
8. Confira se o JSON cabe sem rolagem, se o horário é legível e se a bateria mostra o `%`.

Só depois desse teste dá para marcar os dois últimos critérios do MVP.

## 14. Problemas conhecidos

- O projeto Xcode fica em `XcodeApp/DevWatchJSON.xcodeproj`. O primeiro build no Mac ainda pode pedir ajuste de assinatura, ícone ou avisos de concorrência.
- `onChange` antigo, usado para o watchOS 9, pode gerar aviso se o deployment target for maior. O helper está em `View+OnValueChange.swift`.
- O delegate de `CLLocationManager` pode exigir outro isolamento no Swift 6 do seu Xcode. O proxy está em `WeatherKitService.swift`.
- Os casos de `HKError` usados são os estáveis e antigos: autorização negada, restrita, indeterminada e Health indisponível. Se um caso não existir, o compilador aponta a linha.
- O estado da bateria é `WKInterfaceDeviceBatteryState`, sem ponto no nome. `batteryLevel` fica entre 0 e 1 com o monitoramento ligado, e `-1` quando o valor é desconhecido.
- O ícone do app não foi produzido.
- A prévia web mede uma área útil estimada, com Cascadia Mono ou Consolas, não com a fonte do relógio.
- Os testes não rodaram neste Windows.

## 17. Complicação no mostrador

A extensão `DevWatchJSON Complication` desenha `date`, `steps`, `weather` e `battery` no slot retangular do mostrador Modular. A hora não entra nela. A data é `dd/MM/yyyy` no fuso local e muda à meia-noite. Se a altura alcançar, o JSON tem seis linhas. Se não alcançar, ficam as quatro propriedades, sem corte.

O app grava um snapshot no App Group `group.br.com.robinsonferreira.DevWatchJSON` e pede recarga com `WidgetCenter`. A extensão não lê HealthKit, localização nem bateria por conta própria.

No primeiro build, o Xcode pode pedir para registrar o App Group nos dois targets: `DevWatchJSON Watch App` e `DevWatchJSON Complication`. Aceite o ajuste de assinatura. O identificador do grupo é o mesmo nos dois.

Para ver no simulador: abra o app uma vez, depois toque e segure o mostrador, escolha um mostrador Modular ou Infograph Modular, e adicione a complicação `status.json` no slot retangular.

O WidgetKit não atualiza a cada segundo. A complicação muda quando o app grava um valor novo, e também pede outra leitura em cerca de 30 minutos. Com o app fechado, os números podem ficar defasados. Isso é o comportamento público da API.

## 15. Limitações do watchOS

- Um app de terceiro não substitui o mostrador. A complicação retangular entra no slot oficial do watchOS. A hora e a data continuam sendo as do sistema.
- A tela bloqueia quando o sistema decide. Não há sessão estendida para ficar acordado, nem relógio sempre ativo fingido.
- Não existe notificação pública de mudança da bateria no watchOS. O nível é lido quando o app fica ativo e a cada minuto em que a interface está visível.
- HealthKit não revela a permissão de leitura.
- WeatherKit depende de conta paga, entitlement e rede. A localização não fica ligada o tempo todo.
- O app não promete atualização em segundo plano.
- Com o tamanho de texto muito grande do sistema, a fonte do JSON é fixa de propósito, para não estourar a tela. Isso limita a ampliação de acessibilidade.
- `persistentSystemOverlays(.hidden)` pede para esconder sobreposições do sistema. O watchOS pode continuar mostrando o relógio do canto. Confirme no aparelho. Isso não impede o bloqueio da tela.

## 16. Funcionalidades futuras

- Ligar o WeatherKit de verdade e conferir a atribuição na tela de 40 mm.
- Ícone do app.
- Ajuste fino da tipografia depois de ver o SE 3.
- Target de teste dentro do Xcode, se `swift test` não for o fluxo preferido.
- A complicação retangular está no target `DevWatchJSON Complication`. Ela não substitui o mostrador.

## Critérios do MVP

- [x] Há código SwiftUI nativo.
- [x] O visual segue a referência aprovada do editor JSON. Conferido na prévia web, não no relógio.
- [x] O horário é a linha maior.
- [x] Data e hora têm formatação implementada. Não foram vistas no relógio.
- [x] Passos são inteiros no modelo e na tela.
- [x] Bateria disponível é string com `%`.
- [x] Clima tem serviço real desligado por configuração e fallback `"--"`.
- [x] Permissão e falha são tratadas no modelo.
- [x] A prévia web abre no Windows.
- [x] Os fontes estão prontos para serem colocados num projeto Watch App do Xcode.
- [x] Este README descreve a instalação no MacBook Neo.
- [ ] O projeto compilou no Xcode.
- [ ] O app funcionou no Apple Watch SE 3.

## O que falta fazer no Mac

Na raiz do clone, depois de instalar o Xcode:

```bash
swift test
```

Em seguida crie o projeto Watch App como na seção 8 e rode no simulador. O primeiro destino útil é um Apple Watch de 40 mm, que é a tela mais apertada do SE 3.

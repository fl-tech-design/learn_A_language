# Learn A Language

Uma aplicação poderosa de aprendizagem de idiomas, **offline** e **sem anúncios**, otimizada para Android, Linux Desktop e Windows 11.

**[English](README.md) | [Deutsch](README_de.md) | [Français](README_fr.md) | [Español](README_es.md) | [Русский](README_ru.md) | [Ελληνικά](README_el.md) | [Italiano](README_it.md)**

## Offline-First (Requisito fundamental)

Esta aplicação **deve** ser totalmente funcional **sem ligação à Internet** após a instalação. É uma restrição de conceção rígida que rege cada funcionalidade e dependência futura.

- **Online permitido apenas para:** instalação/atualização da app e transferência dos pacotes de idiomas (ZIP de idiomas).
- **Online proibido para:** a utilização da app, sincronização, análises (analytics), serviços na nuvem ou qualquer chamada a servidor/API durante o funcionamento normal.

**Regra:** Nenhuma dependência pode exigir Internet em tempo de execução. Cada nova funcionalidade e dependência **deve** cumprir esta restrição — caso contrário, não será aceite.

> Verificação do `pubspec.yaml` (16.12.2026): sem dependências online ocultas. A única biblioteca de rede (`http`) serve exclusivamente para a transferência autorizada dos pacotes de idiomas; a reprodução de áudio usa apenas ficheiros locais.

## Estado atual

| Componente | Valor |
|---|---|
| Hash do commit (estado do código) | `1789771609742b12ed213759b3c537b22e5210fb` (`1789771`) |
| Ramo | `main` |
| Versão da app | `1.47.0+94` (`pubspec.yaml`) |
| Data | 17.12.2026 |

> Esta secção é atualizada a cada alteração relevante (por exemplo, antes de relatórios de análise) para que o estado documentado do código permaneça reproduzível (Ticket #57). A versão é gerida exclusivamente em `pubspec.yaml` (`<version>+<build>`).

## Funcionalidades principais

- **100% offline e sem anúncios**: Todos os dados são armazenados localmente no dispositivo. Sem rastreadores, sem anúncios, sem dependências externas para o funcionamento principal.
- **Sistema de repetição espaçada**: 9 níveis (0–8) com intervalos de repetição lineares de 1 a 8 dias; a partir do nível 8 a palavra conta como aprendida e continua em circulação (16, 32, 64, 128, 256 dias – limite 256).
- **Exame por curso**: desbloqueado quando todas as palavras estão verdes; 30 tarefas de compreensão de leitura, gramática e vocabulário (60 % para passar, offline, sem limite de tempo).
- **Lógica de sequência diária**: Acompanhamento motivacional e exibição de dias consecutivos de aprendizagem.
- **Modos de aprendizagem**: Por categoria, palavras novas, pendentes e já aprendidas; o tamanho da sessão é selecionável (3, 5 ou 10 palavras).
- **Visão geral do progresso**: Uma tabela de palavras só de leitura por categoria, mostrando o nível atual de cada palavra com etiquetas de nível coloridas (cinzento = nova, verde = aprendida).
- **Modos de jogo**: Um quiz «Turbo» para vocabulário já aprendido, mais palavras cruzadas, forca, preenchimento de lacunas e sopa de letras, cada um com a sua própria seleção de dificuldade.
- **Gramática**: Lista de tópicos com filtro opcional por nível QECR e uma vista de detalhe por tópico.
- **Diálogos**: Os diálogos do curso em lista; cada intervenção pode ser reproduzida como áudio.
- **Textos de leitura**: Textos de leitura agrupados com perguntas de compreensão avaliadas imediatamente (não é guardado progresso).
- **Gestão local de utilizadores**: Registo, início de sessão e gestão de vários perfis diretamente no dispositivo.
- **Gestão de pacotes de idiomas**: Os idiomas são instalados, atualizados e removidos a pedido como ZIP de cursos — nenhum idioma está pré-instalado.
- **Multiplataforma**: Funciona de forma nativa em Android, Linux Desktop e Windows 11 (x64).

## Stack tecnológica

- **Framework**: Flutter (Dart, SDK >= 3.1.0; a CI compila com Flutter 3.47.9)
- **Gestão de estado**: Provider (ChangeNotifier)
- **Navegação**: Tabela de rotas `MaterialApp.routes` com `Navigator.pushNamed` (roteamento declarativo)
- **Persistência de dados**: Armazenamento JSON local via path_provider (com cópia automática de assets no primeiro arranque)
- **Áudio**: `audioplayers`, apenas ficheiros locais
- **Rede**: `http` exclusivamente para a transferência dos pacotes de idiomas; `archive` descomprime os ZIP de cursos
- **Localização**: l10n do Flutter (`lib/l10n/app_<lang>.arb`, `generate: true`); idiomas da interface: de, en, es, fr, ru, el, it, pt
- **UI/Design**: Fontes padrão da plataforma com cadeia de fallback (sem fontes incluídas, Ticket #112) e um AppTheme personalizado para uma aparência consistente.

## Plataformas suportadas

| Plataforma | Estado | Notas |
|---|---|---|
| Android | suportada | ID da aplicação `io.github.fltechdesign.learn_a_language`; instalação via ADB, a depuração sem fios funciona a partir do Android 11 |
| Linux Desktop | suportada | A compilação requer os pacotes de desenvolvimento GTK 3 e GStreamer indicados no fluxo de CI |
| Windows 11 (x64) | suportada | Uma compilação release só é possível no Windows; distribui-se a pasta completa do bundle |

## Arquitetura

- **Arranque**: O `main.dart` apenas liga os serviços e os estados; o `LoadingScreen` (rota `/`) executa a inicialização do sistema de ficheiros, a cópia de assets, o auto-login e exatamente uma passagem de inicialização/migração do vocabulário.
- **Estado (Provider/ChangeNotifier)**: `DataState` (dados base/app, idioma da interface, cores, dicionários instalados), `NavigationState` (modo de palavra, categoria selecionada, curso ativo) e `UserState` (utilizador ativo e progresso). Os problemas de armazenamento são difundidos pelo `StorageErrorBus`.
- **Serviços**: `FileService` (E/S JSON, contenção de caminhos, deteção de layouts de dicionário), `UserManager`, `VocabManager`/`VocabQueries` (níveis e prazos), `PackManager` (manifestos, instalação/desinstalação, recovery), `AudioService`, `GrammarManager`, `DialogueService`, `ReadingService`, `SessionManager` (restauro de sessão) e `StorageSpace` (verificação de espaço livre).
- **Rotas**: `lib/routes.dart` é a única fonte de verdade (constantes `AppRoutes` e tabela `appRoutes`); deliberadamente sem GoRouter.
- **Localização dos dados**: o diretório de documentos da app (resolvido via `path_provider`) contém `data_base/base_data.json`, `data_app/app_data.json`, os perfis em `data_app/files_user/data_<user>.json`, o estado de sessão `data_app/last_session.json`, além de `language_dict/`, `audio/`, `grammar/` e os marcadores dos pacotes.
- **Contexto do curso**: o idioma-alvo segue o curso aberto, não a língua materna; os acessos ao dicionário e o áudio usam o mesmo contexto de curso.
- **Erros**: problemas de E/S lançam `PersistenceException`/`PathRejectedException` e são mostrados pelo `StorageErrorBus`; um `app_data.json` defeituoso é reconstruído no arranque.

## Estrutura do projeto

O projeto segue uma arquitetura limpa e modular dentro do diretório `lib/`, garantindo manutenibilidade e escalabilidade:

```
lib/
├── main.dart                          # Ponto de entrada (serviços + ligação Provider)
├── routes.dart                        # Tabela de rotas central (AppRoutes + appRoutes)
├── managers/                          # DataState, NavigationState, UserState e os managers
│                                      # (user, vocab, vocab_queries, grammar, session)
├── models/                            # Modelos JSON (app, vocab, grammar, dialogue,
│                                      # reading, alphabet, registo de idiomas)
├── screens/                           # Ecrãs e motores de jogo em Dart puro
│   ├── loading_screen.dart            # Carregamento/init, cópia de assets, auto-login, migração de vocabulário
│   ├── start_screen.dart              # Menu principal / página inicial
│   ├── learning_screen.dart           # Seleção de curso e categoria
│   ├── top_category_screen.dart       # Lista de coleções de uma categoria principal
│   ├── collection_screen.dart         # Coleção que lista as suas subcategorias
│   ├── category_screen.dart           # Categoria com modos (Novas/Pendentes/Aprendidas)
│   ├── word_screen.dart               # Cartões de palavras (visualização e verificação da resposta)
│   ├── due_word_screen.dart           # Revisão de palavras pendentes (repetição espaçada)
│   ├── progress_group_screen.dart     # Tabela só de leitura por categoria com etiquetas
│   ├── dialogue_screen.dart           # Diálogos do curso com áudio por intervenção
│   ├── reading_screen.dart            # Textos de leitura com perguntas de compreensão
│   ├── grammar_screen.dart            # Lista de tópicos de gramática (filtro opcional por nível)
│   ├── grammar_detail_screen.dart     # Detalhe de um tópico de gramática
│   ├── game_choose_screen.dart        # Hub «Escolher jogo»
│   ├── game_screen.dart               # Quiz Turbo (vidas, pontos, cronómetro)
│   ├── turbo_lv_select_screen.dart    # Seleção de dificuldade Turbo
│   ├── crossword_screen.dart          # Ecrã do jogo de palavras cruzadas
│   ├── crossword_lv_select_screen.dart# Seleção de dificuldade das palavras cruzadas
│   ├── hangman_screen.dart            # Jogo da forca
│   ├── hangman_lv_select_screen.dart  # Seleção de dificuldade da forca
│   ├── fill_in_screen.dart            # Jogo de preenchimento (frases com lacunas)
│   ├── fill_in_lv_select_screen.dart  # Seleção de dificuldade do preenchimento
│   ├── word_search_screen.dart        # Jogo de sopa de letras
│   ├── word_search_lv_select_screen.dart  # Seleção de dificuldade da sopa de letras
│   ├── crossword_engine.dart          # Lógica das palavras cruzadas (Dart puro, sem Flutter)
│   ├── fill_in_engine.dart            # Lógica de preenchimento (Dart puro, sem Flutter)
│   ├── hangman_engine.dart            # Lógica da forca (Dart puro, sem Flutter)
│   ├── word_search_engine.dart        # Lógica da grelha de sopa de letras (Dart puro, sem Flutter)
│   ├── settings_screen.dart           # Definições (auto-login, palavras por sessão, utilizadores)
│   └── word_labels.dart               # Auxiliares de etiquetas para a interface de palavras
├── services/                          # FileService, PackManager, AudioService, GrammarManager,
│                                      # DialogueService, ReadingService, StorageSpace,
│                                      # StorageErrorBus e as convenções de caminhos dos pacotes
├── widgets/                           # Componentes reutilizáveis da interface (app_widgets, version_label)
├── dialogs/                           # Diálogos de info, login, utilizador, limite, game over,
│                                      # confirmação
├── theme/                             # Paleta de cores central e ThemeData
└── l10n/                              # Ficheiros ARB + AppLocalizations geradas

test/                                  # Testes unitários e de widgets (flutter test)
assets/                                # data_app, data_base, fonts, game_assets, images
```

## Introdução

### Pré-requisitos
- Flutter SDK (>= 3.1.0) instalado
- Um editor à sua escolha (p. ex. VS Code ou Android Studio)

### Instalação e execução

1. Clone o repositório:
   git clone https://github.com/fl-tech-design/learn_A_language.git
   cd learn_A_language

2. Instale as dependências:
   flutter pub get

3. Execute a aplicação (p. ex. no Linux Desktop ou num dispositivo Android/emulador ligado):
   flutter run

### Instalação por depuração sem fios (Android 11+, mantém os dados do utilizador)

> Instalar sobre uma aplicação existente **nunca apaga** os seus dados. Os dados só se
> perdem quando a aplicação é **desinstalada**. Atualizar uma compilação com
> `install -r` mantém todos os dados locais (palavras, níveis, sequências).

**Política de compilação:** use sempre a compilação **release**. Uma compilação **debug**
apenas como exceção, se uma compilação release não puder ser instalada ou se for
necessário depurar explicitamente.

> As compilações release são assinadas com o **keystore release** do projeto, lido
> de `android/key.properties` (nunca versionado; ver
> [RELEASE_SIGNING.md](RELEASE_SIGNING.md) para configuração, cópias de
> segurança e notas de loja). As compilações debug continuam a usar o **keystore
> debug** do Android. Por isso, release e debug têm assinaturas *diferentes*: um
> APK release não pode ser instalado sobre uma compilação debug — nem sobre
> compilações antigas `com.example…` assinadas em debug — sem desinstalar antes
> (desinstalar apaga dados locais). Sem `android/key.properties`, os APK release
> voltam à assinatura debug e as compilações bundle (AAB) são rejeitadas.

Funciona em Android 11+ com **depuração sem fios** ativada. A porta de emparelhamento é
**dinâmica** — use sempre o IP/porta indicados no telemóvel.

1. No telemóvel ative **Opções de programador → Depuração sem fios** e toque em
   **Emparelhar dispositivo com código**. O telemóvel mostra agora um IP, uma porta e um
   código de emparelhamento de 6 dígitos.
2. No computador, efetue o emparelhamento e a ligação:
   adb pair IP:PORTA <código-de-6-dígitos>
   adb connect IP:PORTA              # use a porta indicada no telemóvel
3. Confirme que o dispositivo está ligado (deve aparecer na lista):
   adb devices
4. Compile o **APK release** e instale-o sobre a aplicação atual (mantém todos os
   dados):
   flutter build apk --release
   adb -s IP:PORTA install -r build/app/outputs/flutter-apk/app-release.apk

Apenas como exceção (p. ex. se a instalação release falhar ou para depurar):
   flutter build apk --debug
   adb -s IP:PORTA install -r build/app/outputs/flutter-apk/app-debug.apk

> `-r` substitui a aplicação mantendo os dados. Um erro de "assinatura incompatível"
> significa que a aplicação instalada tem outra assinatura — **não desinstale** (isso
> apaga dados do utilizador); use antes o tipo de compilação/keystore
> correspondente.

## Gestão de utilizadores

- Os perfis são guardados localmente em `data_app/files_user/data_<user>.json`; a lista de utilizadores registados e o início de sessão ativo estão em `data_app/app_data.json`. Nada sai do dispositivo.
- Os perfis são criados, iniciados e eliminados nas definições; vários perfis podem coexistir no mesmo dispositivo.
- O auto-login opcional («manter sessão iniciada») evita a janela de início de sessão no arranque.
- A língua materna e o tamanho da sessão (3, 5 ou 10 palavras) também são definidos nas definições.
- Eliminar um perfil remove o seu ficheiro de progresso (`data_<user>.json` e a cópia de segurança). Os pacotes de idiomas instalados e os dados da app não são afetados.

## Sistema de aprendizagem

- Cada entrada de vocabulário tem um nível a partir de 0: 0 = nova, 1–8 = espera de 1 a 8 dias, a partir de 9 = 16, 32, 64, 128, 256 dias (limite 256); aprendida a partir do nível 8 (visto verde, continua em circulação).
- Uma categoria oferece as palavras novas, as pendentes (repetição espaçada) e as aprendidas; a lista de pendentes resulta do nível e da data `review_due` guardada.
- O tamanho da sessão (3, 5 ou 10 palavras) define-se nas definições e limita quantos cartões uma sessão mostra.
- A sequência diária conta dias consecutivos com atividade e é mostrada na página inicial.
- A tabela de progresso por categoria é só de leitura e mostra cada palavra com a sua etiqueta de nível (cinzento = nova, verde = aprendida).

## Modos de jogo

- O **Turbo** questiona apenas vocabulário já aprendido e funciona com vidas, pontos e cronómetro.
- **Palavras cruzadas**, **Forca**, **Preenchimento de lacunas** e **Sopa de letras** têm cada um a sua própria seleção de dificuldade e usam o vocabulário do curso ativo.
- Toda a lógica de jogo está em motores Dart puros (`crossword_engine.dart`, `fill_in_engine.dart`, `hangman_engine.dart`, `word_search_engine.dart`) e é testada sem Flutter.
- A **Gramática** é independente do SRS: uma lista de tópicos (opcionalmente filtrada por nível QECR) abre uma vista de detalhe.
- Os **Diálogos** listam os diálogos do curso ativo; cada intervenção reproduz o seu áudio.
- Os **Textos de leitura** funcionam em três passos (grupos → textos → texto com perguntas); as respostas são avaliadas imediatamente e não é guardado progresso.

## Gestão de pacotes de idiomas

- Nenhum idioma está pré-instalado (Ticket #68). Um idioma é instalado, atualizado e removido a pedido dentro da app.
- Fonte: um repositório por idioma (`fl-tech-design/learn_A_language_packs_<lang>`). A app carrega o manifesto `main/manifest/manifest.json` de todos os idiomas de curso em paralelo e funde-os num único catálogo; se um repositório não estiver disponível, faltam apenas os seus cursos.
- Um pacote de curso por idioma e nível (ID `<lang>_<level>`). Uma entrada do manifesto contém versão, tamanho, SHA-256, URL de release e `min_app_version`.
- Sequência de instalação: verificação de `min_app_version` → verificação de espaço livre → transferência em streaming → verificação de tamanho e SHA-256 → extração. A instalação é transacional (staging + cópia de segurança + journal) e as operações interrompidas são recuperadas no arranque seguinte.
- Os dicionários instalados usam o layout plano `language_dict/<lang>_<category>/…`; os ficheiros de áudio e gramática ficam ao lado.
- A app compara a versão do manifesto com o marcador instalado e oferece atualizações por curso. A desinstalação é baseada em marcadores: ficheiros partilhados com outros cursos permanecem, o progresso do utilizador não é afetado.
- Após a instalação a app funciona totalmente offline; fontes, formatos e processo de release dos pacotes estão documentados no repositório `learn_A_language_packs`.

## Desenvolvimento e testes

- Requisitos: Flutter SDK (Dart >= 3.1.0); a CI fixa Flutter **3.47.9** para que os resultados locais e de CI coincidam.
- `flutter pub get` instala as dependências; a localização é gerada a partir de `lib/l10n/app_*.arb` (`generate: true` em `pubspec.yaml`, configuração em `l10n.yaml`).
- `flutter analyze` aplica as regras de `analysis_options.yaml` (`flutter_lints` mais regras do projeto).
- `flutter test` executa os testes unitários e de widgets em `test/`. Os serviços aceitam dependências injetadas (`baseDirOverride`, clientes asset/HTTP próprios), pelo que os testes não precisam nem de armazenamento do dispositivo nem de rede.
- `.github/workflows/ci.yml` executa analyze + testes e compila Linux (release), Android (APK debug — a CI não tem keystore) e Windows (release). O job Linux instala GTK 3, CMake/Ninja/Clang e os pacotes de desenvolvimento GStreamer; o job Windows instala `unzip`.
- `CONTRIBUTING.md` exige um `flutter test` bem-sucedido antes de cada pull request.

## Processo de release

- **Versão**: gerida exclusivamente em `pubspec.yaml` como `<version>+<build>`; a parte build é o `versionCode` Android e nunca deve diminuir. O Gradle obtém `versionName`/`versionCode` do Flutter.
- **Android**: ID da aplicação `io.github.fltechdesign.learn_a_language`. A assinatura é lida de `android/key.properties` (nunca versionado). Com esse ficheiro, APK e AAB são assinados com a chave real; sem ele, um APK release fica assinado em debug e uma compilação AAB é rejeitada. Configuração, cópias de segurança e notas de loja: [`RELEASE_SIGNING.md`](RELEASE_SIGNING.md).
- **Compilações**: `flutter build apk --release`, `flutter build appbundle --release` (requer `key.properties`), `flutter build linux --release`, `flutter build windows --release` (apenas num host Windows; distribui-se a pasta completa do bundle).
- **Instalação/atualização no dispositivo**: preferir a compilação release com `adb install -r` (mantém os dados); ver a secção sem fios acima.
- **Pacotes de idiomas** são publicados separadamente nos repositórios de idioma e resumidos em `learn_A_language_packs`; cada pacote declara a `min_app_version` necessária.

## Licença

Este projeto é desenvolvido como uma aplicação sem anúncios, offline-primeiro, focada numa aprendizagem eficaz e sem interrupções.

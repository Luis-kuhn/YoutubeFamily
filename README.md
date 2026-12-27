# SafeYoutube (Burrow na Play Store)

Prateleira de vídeos para crianças em que cada vídeo foi escolhido pelos pais.
Roda no celular, no tablet e na TV (Fire TV e Android TV, com controle remoto).
Na Play Store o app se chama **Burrow: Parent-Picked Videos**.

Os arquivos gerados ficam em:

- APK (instalar direto no aparelho): [build/app/outputs/flutter-apk/](build/app/outputs/flutter-apk/)
- AAB (enviar para a Play): [build/app/outputs/bundle/release/](build/app/outputs/bundle/release/)

A pasta `build/` fica fora do git: os links só abrem nesta máquina, depois do
primeiro build. Todos os comandos abaixo rodam de dentro da pasta do projeto:

```bash
cd /Users/luisaugustokuhn/Developer/personal-projects/safeYoutube
```

O `adb` e o `emulator` não estão no PATH deste Mac, por isso os comandos usam
o caminho completo. O `keytool` de `/usr/bin` também não serve (não há Java no
sistema); use o do JDK 17 do Homebrew, como no fim de
[Publicar na Play Store](#publicar-na-play-store).

## Rodar no computador

Baixar as dependências (uma vez, e sempre que o `pubspec.yaml` mudar):

```bash
flutter pub get
```

Abrir o emulador de teste:

```bash
/opt/homebrew/share/android-commandlinetools/emulator/emulator -avd safeyoutube_test
```

Com o emulador aberto, rodar o app nele:

```bash
flutter run
```

A versão web não abre o banco de dados; use o emulador ou um aparelho.

Rodar os testes:

```bash
flutter test
```

Depois de mexer nas tabelas (`lib/dados/tabelas.dart`) ou no `schemaVersion`,
regerar o `banco.g.dart`. Sem o `--force-jit` o build_runner falha neste Mac
com "Failed to compile build script":

```bash
dart run build_runner build --delete-conflicting-outputs --force-jit
```

### Línguas

O app fala português, inglês, espanhol, hindi e árabe. Começa na língua do
aparelho, ou em inglês se for outra (francês, alemão...); o pai troca nas
bandeirinhas da área dos pais, aba Ajustes, e o app inteiro muda na hora. A
escolha vale só para aquele aparelho e fica no banco
(`AjustesDoAparelho.lingua`); depois dela, a língua do aparelho não conta
mais. As opções, com bandeira e nome, estão no `enum Lingua` de
[lib/l10n/idioma.dart](lib/l10n/idioma.dart). Em árabe as telas viram da
direita para a esquerda; o player e as barras de tempo dos vídeos não.

Os textos ficam em [lib/l10n/](lib/l10n/), um `.arb` por língua. O
`textos_pt.arb` é o modelo: um texto novo entra nele e nos outros quatro (o
`textos_en_US.arb` só troca a ordem de dia e mês). Nas telas, use
`context.textos.<chave>`; fora delas, `Idioma.textos.<chave>`. O código
`Textos` é gerado de novo a cada `flutter run`, `flutter test` e build, ou à
mão:

```bash
flutter gen-l10n
```

O que faltar traduzir aparece em `build/l10n_faltando.json`. Os textos do
"Compartilhar" do Android ficam em `android/app/src/main/res/values*/strings.xml`
(o Flutter conta a língua escolhida ao Android, em `LinguaDoApp.kt`), e o
aviso da galeria do iOS em `ios/Runner/*.lproj/InfoPlist.strings`.

Para ver as telas numa língua (saem em `build/previa/`):

```bash
PREVIA_LINGUA=ar flutter test tool/previa/telas_test.dart
```

## Instalar no celular ou na TV

Gerar o APK:

```bash
flutter build apk --release
```

O APK sai em [build/app/outputs/flutter-apk/app-release.apk](build/app/outputs/flutter-apk/app-release.apk).
Para abrir a pasta no Finder:

```bash
open build/app/outputs/flutter-apk
```

Com o celular ligado no USB (depuração USB ativa):

```bash
/opt/homebrew/share/android-commandlinetools/platform-tools/adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Também dá para copiar o APK para o celular e abrir pelo gerenciador de arquivos.

Não use `flutter install`: ele instala o APK que já estava em `build/` sem
recompilar, e o aparelho fica com código velho sem nenhum aviso. Gere com
`flutter build apk` e instale com `adb install`.

Para investigar um problema, o APK de debug deixa ler o banco do app no
aparelho (`run-as`). Ele sai em
[build/app/outputs/flutter-apk/app-debug.apk](build/app/outputs/flutter-apk/app-debug.apk):

```bash
flutter build apk --debug
```

### Fire TV Stick

Na TV, ligue Configurações → Minha Fire TV → Opções do desenvolvedor →
Depuração via ADB. A Fire OS desliga essa opção ao reiniciar, então pode ser
preciso religar. O IP muda (DHCP); para achar quem está com a porta do ADB
aberta na rede:

```bash
for i in $(seq 1 254); do (nc -z -G 1 192.168.1.$i 5555 && echo $i) & done; wait
```

Conectar, trocando o `7` pelo número que apareceu. Se der "No route to host"
com a porta aberta, repita 3 ou 4 vezes (o Wi-Fi da TV economiza energia):

```bash
/opt/homebrew/share/android-commandlinetools/platform-tools/adb connect 192.168.1.7:5555
```

Instalar:

```bash
/opt/homebrew/share/android-commandlinetools/platform-tools/adb -s 192.168.1.7:5555 install -r build/app/outputs/flutter-apk/app-release.apk
```

Desconectar ao terminar:

```bash
/opt/homebrew/share/android-commandlinetools/platform-tools/adb disconnect
```

O Fire Stick é 32-bit (`armeabi-v7a`). O `flutter build apk` normal já inclui
essa versão; se um dia usar `--split-per-abi`, instale o arquivo `armeabi-v7a`,
não o `arm64-v8a`.

### Aparelhos com o pacote antigo

Até 29/11/2026 o app era `com.safeyoutube.safeyoutube`; agora é
`com.burrowkids.app`. O aparelho trata os dois como apps diferentes: o novo
chega vazio, e o antigo continua instalado com os dados dele. Para passar as
listas, abra o antigo em Área dos pais → Sincronizar → Arquivo de texto
([docs/troca-de-catalogo.md](docs/troca-de-catalogo.md)) e importe no novo.
Depois, desinstale o antigo (isso apaga os dados dele; no Fire Stick, use
`-s 192.168.1.7:5555` como acima):

```bash
/opt/homebrew/share/android-commandlinetools/platform-tools/adb uninstall com.safeyoutube.safeyoutube
```

## Publicar na Play Store

O app já existe no Play Console como **Burrow: Parent-Picked Videos**, com o
pacote `com.burrowkids.app` (o `applicationId` em
[android/app/build.gradle.kts](android/app/build.gradle.kts)), que não muda
mais.

A Play recebe um `.aab` assinado com a chave de upload, que fica fora do git.
Sem o `android/key.properties`, o APK de release sai com a chave de debug
(serve para instalar direto) e o `flutter build appbundle` para com o aviso
"Falta o android/key.properties", em vez de gerar um `.aab` que a Play recusaria.
Uma vez só, crie a chave e o `android/key.properties` com o script, que pede a
senha no terminal sem mostrá-la e no fim imprime o SHA-1 da chave:

```bash
sh tool/loja/criar_chave_de_upload.sh
```

Ou à mão (o `keytool` pergunta as senhas e o nome):

```bash
/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home/bin/keytool -genkey -v -keystore ~/burrow-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

e o arquivo `android/key.properties` (já está no `.gitignore`):

```properties
storeFile=/Users/<você>/burrow-upload.jks
storePassword=<senha>
keyAlias=upload
keyPassword=<senha>
```

Guarde o `.jks` e as senhas num lugar seguro (gerenciador de senhas + cópia
fora do Mac). No Play Console, deixe ligada a Assinatura de apps do Google
Play: se a chave de upload se perder, dá para pedir outra ao Google.

A cada versão, aumente o número depois do `+` em `version:` no
[pubspec.yaml](pubspec.yaml) (a Play não aceita o mesmo número duas vezes;
ex.: `1.0.0+1` → `1.0.1+2`) e gere:

```bash
flutter build appbundle --release
```

O arquivo sai em [build/app/outputs/bundle/release/app-release.aab](build/app/outputs/bundle/release/app-release.aab).
Para abrir a pasta no Finder e arrastar o arquivo para o Play Console:

```bash
open build/app/outputs/bundle/release
```

Cada build sobrescreve o `.aab` anterior; envie o arquivo assim que gerar.
Para conferir quem assinou (tem que aparecer o nome da sua chave, não
"Android Debug"):

```bash
/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home/bin/keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab | grep -m1 Owner
```

O app instalado por APK e o da Play não convivem (as assinaturas são
diferentes). Antes de instalar pela Play, leve as listas por Área dos pais →
Sincronizar → Arquivo de texto, desinstale o app e importe depois.

A conta de desenvolvedor é pessoal: a produção só libera depois de 12
testadores inscritos no teste fechado por 14 dias seguidos.

Textos da loja, respostas do Console e o rascunho da política de privacidade:
[docs/play-console.md](docs/play-console.md).

### Gráficos da loja

O ícone, a imagem de destaque e as capturas saem das telas de verdade do app,
com vídeos inventados. Gerar as imagens (saem em `build/loja/`):

```bash
flutter test tool/loja/capturas_test.dart
```

Converter para os formatos que a Play aceita e copiar para
[docs/loja/](docs/loja/):

```bash
sh tool/loja/converter.sh
```

### Páginas de convite (teste fechado)

A pasta [site/](site/) é estática: `index.html` apresenta o app e
`baixar.html` leva o testador em três passos (entrar no Grupo do Google,
confirmar na Play e instalar), com o lembrete dos 14 dias. As capturas em
`site/telas/` são do `tool/previa` em tamanho tablet, convertidas com
`cwebp -q 82`. O grupo é o do Amamenta, `amamentaapp@googlegroups.com`, renomeado para
"Testadores de apps" (descrição e boas-vindas citam os dois apps), já ligado
em Teste fechado "Alpha" → Testadores → Grupos do Google. Quem já está no
grupo só precisa confirmar na Play (passo 2). Para ver no computador:

```bash
python3 -m http.server 8091 -d site
```

## Documentação

- [docs/compartilhar-do-youtube.md](docs/compartilhar-do-youtube.md): receber links pelo "Compartilhar" do Android
- [docs/rodizio-automatico.md](docs/rodizio-automatico.md): poucos vídeos por vez na prateleira, e os guardados voltam
- [docs/troca-de-catalogo.md](docs/troca-de-catalogo.md): levar o catálogo para outro aparelho
- [docs/play-console.md](docs/play-console.md): cadastro na Play Store

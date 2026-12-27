#!/bin/sh
# Cria, uma vez só, a chave de upload da Play (~/burrow-upload.jks) e o
# android/key.properties que o build de release lê (README, "Publicar na
# Play Store"). Quem digita a senha é você, aqui no terminal: ela não aparece
# na tela e não vai para o git (o android/.gitignore já ignora os dois).
#
#   sh tool/loja/criar_chave_de_upload.sh
#
# A primeira .aab enviada ao Play Console fica registrada como a chave de
# upload do app. Guarde o .jks e a senha no gerenciador de senhas e numa cópia
# fora do Mac. Se perder, a Play troca a chave de upload a pedido (a chave que
# assina o app para os aparelhos é a da Play e não muda).
set -eu

KEYTOOL=/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home/bin/keytool
CHAVE="$HOME/burrow-upload.jks"
RAIZ="$(cd "$(dirname "$0")/../.." && pwd)"
PROPS="$RAIZ/android/key.properties"

if [ ! -x "$KEYTOOL" ]; then
  echo "Não achei o keytool em $KEYTOOL (brew install openjdk@17)."
  exit 1
fi
if [ -e "$CHAVE" ]; then
  echo "Já existe $CHAVE. Não vou sobrescrever uma chave de upload."
  exit 1
fi
if [ -e "$PROPS" ]; then
  echo "Já existe $PROPS. Apague-o antes, se quiser recriar."
  exit 1
fi

pedir_senha() {
  printf '%s' "$1"
  stty -echo
  trap 'stty echo' EXIT INT TERM
  read -r resposta
  stty echo
  trap - EXIT INT TERM
  echo
}

pedir_senha 'Senha da chave de upload (6 caracteres ou mais): '
BURROW_SENHA="$resposta"
pedir_senha 'Repita a senha: '
if [ "$BURROW_SENHA" != "$resposta" ]; then
  echo "As senhas não batem. Nada foi criado."
  exit 1
fi
if [ "${#BURROW_SENHA}" -lt 6 ]; then
  echo "Senha curta demais (o keytool pede 6 ou mais). Nada foi criado."
  exit 1
fi
case "$BURROW_SENHA" in
  *'\'*|' '*|*' ')
    echo "Use uma senha sem \\ e sem espaço nas pontas (o key.properties os lê de outro jeito)."
    exit 1
    ;;
esac
export BURROW_SENHA

# PKCS12: a senha do arquivo é também a da chave.
"$KEYTOOL" -genkeypair -noprompt \
  -keystore "$CHAVE" -storetype PKCS12 \
  -alias upload -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Burrow upload, O=Burrow, C=BR" \
  -storepass:env BURROW_SENHA

umask 077
cat > "$PROPS" <<FIM
storeFile=$CHAVE
storePassword=$BURROW_SENHA
keyAlias=upload
keyPassword=$BURROW_SENHA
FIM
chmod 600 "$CHAVE" "$PROPS"

echo
echo "Chave criada: $CHAVE"
echo "Arquivo criado: $PROPS"
echo
echo "SHA-1 da chave de upload (para o cliente Android de upload no Google Cloud):"
"$KEYTOOL" -list -v -keystore "$CHAVE" -alias upload -storepass:env BURROW_SENHA \
  | grep -m1 'SHA1:' | sed 's/^[[:space:]]*//'
unset BURROW_SENHA
echo
echo "Agora guarde $CHAVE e a senha num lugar seguro, fora do Mac também."

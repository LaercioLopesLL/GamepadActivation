#!/bin/bash

# sudo apt update
# sudo apt install android-tools-adb android-tools-fastboot -y


ADB_PORT=5555
MSG_TITLE="ActiveTool (https://dysquard.github.io/pgpa/)"

# Verifica se adb está instalado
if ! command -v adb &> /dev/null; then
    echo "[ERRO] adb não encontrado. Instale com: sudo apt install adb"
    exit 1
fi

# Reinicia adb
adb kill-server
sleep 1

echo "[INFO] Verificando dispositivos conectados..."
adb start-server
sleep 1

DEVICES=$(adb devices | grep -w "device")
UNAUTHORIZED=$(adb devices | grep -w "unauthorized")

if [ -n "$UNAUTHORIZED" ]; then
    echo "[ERRO] Dispositivo não autorizado!"
    echo "1. Ative a Depuração USB no celular."
    echo "2. Reconecte o cabo USB."
    echo "3. Aceite a permissão no popup do celular."
    exit 1
fi

if [ -z "$DEVICES" ]; then
    echo "[ERRO] Nenhum dispositivo encontrado!"
    exit 1
fi

echo "[OK] Dispositivo conectado."

# Reinicia como root (se suportado)
adb root
if [ $? -ne 0 ]; then
    echo "[AVISO] O dispositivo não permite adb root. Tentando mesmo assim..."
fi

# Cria pasta temporária e envia scripts
echo "[INFO] Enviando scripts para o dispositivo..."
adb shell mkdir -p /data/local/tmp/2
adb push ./scripts/. /data/local/tmp/2/

# Executa o script de injeção no Android
echo "[INFO] Executando injeção..."
adb shell sh /data/local/tmp/2/inject2.sh

echo
echo "[FINALIZADO] Ativação concluída."
echo "Agora abra o app 'Panda Gamepad Pro' ou 'Panda Mouse Pro' no celular e verifique."

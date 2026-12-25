#!/bin/bash
# Gera o programa de Windows em exportado/. Precisa da Godot 4.7.2 e dos modelos de exportação.
set -e
cd "$(dirname "$0")/.."
V=$(grep -oP 'config/version="\K[^"]+' jogo/project.godot)
D="exportado/O Crime de Somar"
rm -rf "$D"; mkdir -p "$D"
godot --headless --path jogo --import > /dev/null 2>&1
godot --headless --path jogo --export-release "Windows" "../$D/O Crime de Somar.exe"
[ "$(stat -c %s "$D/O Crime de Somar.exe" 2> /dev/null || echo 0)" -gt 100000000 ] || { echo "O programa não saiu inteiro."; exit 1; }
cp LICENSE "$D/LICENÇA.txt"; cp docs/CREDITOS-SOM.txt "$D/CRÉDITOS DE SOM.txt"
cat > "$D/LEIA-ME.txt" <<T
O CRIME DE SOMAR, versão $V

Abra "O Crime de Somar.exe". Não instala nada e não usa internet.
Se o Windows avisar que não conhece o programa, clique em "Mais informações" e em "Executar assim mesmo".

Setas ou WASD andam. Z ou Enter confirma. X volta. C abre o caderno. Shift corre. F11 põe em tela cheia.
Na luta: setas desviam, Z atravessa os golpes, e Z na hora em que o anel fecha recupera tinta. Dá para deixar o desvio automático no caderno, em Ajustes.
Mouse e controle também funcionam. O jogo salva sozinho.

Tem palavrão, bebida e assunto de adulto: recomendado para maiores de 16.

Uma ideia de Pedro. Feito com Claude Code e Godot Engine (licença MIT, godotengine.org/license).
T
sed -i 's/$/\r/' "$D/LEIA-ME.txt" "$D/CRÉDITOS DE SOM.txt"
(cd exportado && rm -f "o-crime-de-somar-$V-windows.zip" && zip -qr "o-crime-de-somar-$V-windows.zip" "O Crime de Somar")
ls -la "exportado/o-crime-de-somar-$V-windows.zip"

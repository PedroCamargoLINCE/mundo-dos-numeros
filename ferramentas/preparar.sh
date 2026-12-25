#!/bin/bash
# Deixa uma máquina Linux pronta para trabalhar no jogo: Godot, importação e atalhos de teste.
#   ferramentas/preparar.sh            Godot + importação
#   ferramentas/preparar.sh exportar   também baixa os modelos para gerar o programa de Windows (1 GB)
set -e
V=4.7.2-stable; B=https://github.com/godotengine/godot-builds/releases/download/$V
R=$(cd "$(dirname "$0")/.." && pwd); D=${GODOT_DIR:-$HOME/.godot-$V}; mkdir -p "$D" "$HOME/.local/bin"
baixar() { # confere a soma oficial, porque estes arquivos viram o programa que as pessoas abrem
	curl -fsSL --retry 4 -o "$D/$1" "$B/$1"; curl -fsSL --retry 4 "$B/SHA512-SUMS.txt" | grep -F "  $1" > "$D/soma"; (cd "$D" && sha512sum -c --quiet soma)
}
if ! command -v godot > /dev/null; then
	[ -x "$D/Godot_v${V}_linux.x86_64" ] || { Z="Godot_v${V}_linux.x86_64.zip"; baixar $Z; unzip -qo "$D/$Z" -d "$D"; rm "$D/$Z"; }
	ln -sf "$D/Godot_v${V}_linux.x86_64" "$HOME/.local/bin/godot"; export PATH="$HOME/.local/bin:$PATH"
fi
if [ "$1" = exportar ]; then
	M="$HOME/.local/share/godot/export_templates/4.7.2.stable"; mkdir -p "$(dirname "$M")"
	[ -d "$M" ] || { Z="Godot_v${V}_export_templates.tpz"; baixar $Z; unzip -qjo "$D/$Z" 'templates/windows_release_x86_64*' 'templates/linux_release.x86_64' templates/version.txt -d "$D/m"; mv "$D/m" "$M"; rm "$D/$Z"; }
fi
command -v xvfb-run > /dev/null || echo "Aviso: sem xvfb-run não dá para tirar fotos (apt install xvfb)."
python3 -c "import numpy, PIL" 2> /dev/null || echo "Aviso: a folha de fotos precisa de pillow (pip install numpy pillow)."
{ [ -d /usr/share/sounds/sf2 ] && python3 -c "import scipy, soundfile"; } 2> /dev/null || echo "Aviso: só para regravar música e efeitos: apt install fluidsynth musescore-general-soundfont-lossless fluid-soundfont-gm sonic-pi-samples ffmpeg; pip install numpy scipy soundfile."
godot --headless --path "$R/jogo" --import > /dev/null 2>&1 || true
echo "Pronto: $(godot --version). Ponha os atalhos no caminho: export PATH=\"$R/ferramentas/bin:\$HOME/.local/bin:\$PATH\""

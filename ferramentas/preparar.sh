#!/bin/bash
# Deixa uma máquina Linux pronta para trabalhar no jogo: Godot, importação e atalhos de teste.
#   ferramentas/preparar.sh            Godot + importação
#   ferramentas/preparar.sh exportar   também baixa os modelos para gerar o programa de Windows (1 GB)
set -e
V=4.7.2-stable; B=https://github.com/godotengine/godot-builds/releases/download/$V
R=$(cd "$(dirname "$0")/.." && pwd); D=${GODOT_DIR:-$HOME/.godot-$V}; mkdir -p "$D" "$HOME/.local/bin"
if ! command -v godot > /dev/null; then
	[ -x "$D/Godot_v${V}_linux.x86_64" ] || { curl -fsSL -o "$D/g.zip" "$B/Godot_v${V}_linux.x86_64.zip"; unzip -qo "$D/g.zip" -d "$D"; rm "$D/g.zip"; }
	ln -sf "$D/Godot_v${V}_linux.x86_64" "$HOME/.local/bin/godot"; export PATH="$HOME/.local/bin:$PATH"
fi
if [ "$1" = exportar ]; then
	M="$HOME/.local/share/godot/export_templates/4.7.2.stable"
	[ -d "$M" ] || { curl -fsSL -o "$D/m.tpz" "$B/Godot_v${V}_export_templates.tpz"; unzip -qo "$D/m.tpz" -d "$D"; mkdir -p "$M"; mv "$D"/templates/* "$M"/; rm "$D/m.tpz"; }
fi
command -v xvfb-run > /dev/null || echo "Aviso: sem xvfb-run não dá para tirar fotos (apt install xvfb)."
python3 -c "import numpy, PIL" 2> /dev/null || echo "Aviso: música precisa de numpy, e a folha de fotos precisa de pillow (pip install numpy pillow)."
godot --headless --path "$R/jogo" --import > /dev/null 2>&1 || true
echo "Pronto: $(godot --version). Ponha os atalhos no caminho: export PATH=\"$R/ferramentas/bin:\$HOME/.local/bin:\$PATH\""

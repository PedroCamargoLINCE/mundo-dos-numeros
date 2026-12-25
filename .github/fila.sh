#!/bin/bash
# A fila que junta pull requests na main (.github/workflows/fila.yml). Rode só pelo GitHub.
#   fila.sh montar [quantos]        escolhe os pull requests com a etiqueta "fila", põe um sobre o outro em cima da main e diz o que ficou
#   fila.sh juntar <base> <lista>   refaz a mesma junção (lista: "12:sha 15:sha")
#   fila.sh tira <pr> <motivo>      tira da fila e conta o motivo no pull request
set -euo pipefail
R=$GITHUB_REPOSITORY
git config user.name "github-actions[bot]"; git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
tira() {
	echo "PR $1 sai da fila: $2"
	gh api -X DELETE "repos/$R/issues/$1/labels/fila" > /dev/null || true
	gh api "repos/$R/issues/$1/comments" -f body="Saiu da fila. $2" > /dev/null
}
um() { git fetch -q origin "$2" && git merge -q --no-ff -m "Junta #$1 pela fila" "$2" > /dev/null; }
case $1 in
	tira) tira "$2" "$3" ;;
	juntar)
		git checkout -q --detach "$2"
		for x in $3; do um "${x%%:*}" "${x##*:}"; done
		git rev-parse 'HEAD^{tree}' ;;
	montar)
		base=$(git rev-parse HEAD); lista=""; n=0; max=${2:-0}; [ "$max" -gt 0 ] || max=20
		for pr in $(gh api "repos/$R/issues?labels=fila&state=open&per_page=50&sort=created&direction=asc" --jq '.[] | select(.pull_request) | .number'); do
			[ $n -lt "$max" ] || break
			IFS=$'\t' read -r sha dono rascunho alvo < <(gh api "repos/$R/pulls/$pr" --jq '[.head.sha, (.head.repo.full_name // "nenhum"), .draft, .base.ref] | @tsv')
			if [ "$dono" != "$R" ] || [ "$rascunho" = true ] || [ "$alvo" != main ]; then tira "$pr" "A fila só leva pull request pronto, para a main, de um ramo deste repositório."; continue; fi
			antes=$(git rev-parse HEAD)
			if ! um "$pr" "$sha"; then
				briga=$(git diff --name-only --diff-filter=U | sed 's/^/- `/; s/$/`/'); git merge --abort 2> /dev/null || git reset -q --hard "$antes"
				com="a main"; [ -z "$lista" ] || com="a main e os que estavam na frente ($(sed -E 's/([0-9]+):[0-9a-f]+/#\1/g' <<< "$lista"))"
				tira "$pr" "Mexe nas mesmas linhas que $com:"$'\n'"$briga"$'\n\n'"Rode \`ferramentas/bin/junta\`, resolva, envie e ponha a etiqueta \`fila\` de novo."; continue
			fi
			# o robô do GitHub não tem permissão para mudar os próprios roteiros
			if ! git diff --quiet "$antes" HEAD -- .github/workflows; then git reset -q --hard "$antes"; tira "$pr" "Muda \`.github/workflows\`, e isso a fila não pode juntar. Peça à frente de testes."; continue; fi
			lista="$lista${lista:+ }$pr:$sha"; n=$((n + 1))
		done
		echo "Na vez: ${lista:-ninguém}"
		{ echo "base=$base"; echo "lista=$lista"; echo "quantos=$n"; echo "arvore=$(git rev-parse 'HEAD^{tree}')"; } >> "$GITHUB_OUTPUT" ;;
esac

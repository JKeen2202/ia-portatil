#!/usr/bin/env bash
PREGUNTA="$*"
if [[ -z "$PREGUNTA" ]]; then
    echo "Uso: ./preguntar.sh \"tu pregunta\""
    exit 1
fi

curl -sS http://127.0.0.1:8080/v1/chat/completions \
    -H "Content-Type: application/json" \
    -d "$(jq -n --arg q "$PREGUNTA" '{messages: [{role: "user", content: $q}]}')" \
    | jq -r '.choices[0].message.content'
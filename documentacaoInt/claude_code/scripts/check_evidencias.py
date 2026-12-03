#!/usr/bin/env python3
"""Confere se cada evidência "arquivo:linha" citada existe no repositório da org.

Uso:
  python3 scripts/check_evidencias.py <CAMINHO_ORG> <arquivo.csv|arquivo.json> [saida.csv]

- Procura evidências no formato caminho/relativo.ext:NN em todos os campos.
- Se a linha do CSV tiver a coluna "simbolo", confere se a linha citada contém o símbolo.
- Resultado: ok | arquivo_inexistente | linha_inexistente | simbolo_ausente
"""
import csv
import json
import re
import sys
from pathlib import Path

PAT = re.compile(r"([\w./\-]+\.[A-Za-z0-9\-]+):(\d+)")


def registros(path):
    if path.suffix == ".json":
        data = json.loads(path.read_text(encoding="utf-8"))
        stack, out = [data], []
        while stack:
            x = stack.pop()
            if isinstance(x, dict):
                out.append({k: v for k, v in x.items() if isinstance(v, str)})
                stack += [v for v in x.values() if isinstance(v, (dict, list))]
            elif isinstance(x, list):
                stack += x
        return out
    with path.open(encoding="utf-8", newline="") as fh:
        return list(csv.DictReader(fh))


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)
    raiz, alvo = Path(sys.argv[1]), Path(sys.argv[2])
    saida = Path(sys.argv[3]) if len(sys.argv) > 3 else alvo.with_name(alvo.stem + "_evidencias.csv")
    cache, linhas, cont = {}, [], {}
    for reg in registros(alvo):
        simbolo = (reg.get("simbolo") or "").strip()
        for campo, valor in reg.items():
            for arq, n in PAT.findall(valor or ""):
                n = int(n)
                p = raiz / arq
                if arq not in cache:
                    cache[arq] = p.read_text(encoding="utf-8", errors="replace").splitlines() if p.is_file() else None
                conteudo = cache[arq]
                if conteudo is None:
                    st = "arquivo_inexistente"
                elif n < 1 or n > len(conteudo):
                    st = "linha_inexistente"
                elif simbolo and simbolo.lower() not in conteudo[n - 1].lower():
                    st = "simbolo_ausente"
                else:
                    st = "ok"
                cont[st] = cont.get(st, 0) + 1
                linhas.append({"evidencia": f"{arq}:{n}", "campo": campo, "simbolo": simbolo, "resultado": st,
                               "trecho": (conteudo[n - 1].strip()[:160] if conteudo and 1 <= n <= len(conteudo) else "")})
    with saida.open("w", encoding="utf-8", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=["evidencia", "campo", "simbolo", "resultado", "trecho"])
        w.writeheader()
        w.writerows(sorted(linhas, key=lambda r: (r["resultado"] != "ok", r["evidencia"])))
    total = sum(cont.values())
    if total == 0:
        print("ATENÇÃO: nenhuma evidência no formato arquivo:linha foi encontrada no arquivo.")
        sys.exit(3)
    print(f"evidencias: {total} | " + " | ".join(f"{k}: {v}" for k, v in sorted(cont.items())))
    print(f"detalhe: {saida}")
    sys.exit(0 if cont.get("ok", 0) == total else 2)


if __name__ == "__main__":
    main()

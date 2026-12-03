#!/usr/bin/env python3
"""Estado do pipeline: o que já foi feito e qual é o próximo passo.

Uso:
  python3 scripts/estado.py mostrar
  python3 scripts/estado.py proximo
  python3 scripts/estado.py marcar <chave> <status> [observacao]
  python3 scripts/estado.py adicionar <chave> <descricao>

Status: pendente | em_andamento | produzido | validado | a_corrigir | aprovado
O arquivo fica em estado/pipeline.json (copie de estado/pipeline.exemplo.json na primeira vez).
"""
import json
import sys
from datetime import date
from pathlib import Path

ARQ = Path("estado/pipeline.json")
ORDEM = ["a_corrigir", "em_andamento", "produzido", "pendente"]  # validado/aprovado = concluído


def carregar():
    if not ARQ.exists():
        ex = ARQ.with_name("pipeline.exemplo.json")
        if not ex.exists():
            sys.exit("Rode a partir da pasta de trabalho (DIR_TRABALHO): estado/pipeline.exemplo.json não encontrado.")
        ARQ.write_text(ex.read_text(encoding="utf-8"), encoding="utf-8")
    return json.loads(ARQ.read_text(encoding="utf-8"))


def salvar(d):
    ARQ.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def main():
    a = sys.argv[1:]
    d = carregar()
    passos = d["passos"]
    if not a or a[0] == "mostrar":
        for p in passos:
            print(f"[{p['status']:<12}] {p['chave']:<34} {p['descricao']}" + (f"  ({p['obs']})" if p.get("obs") else ""))
    elif a[0] == "proximo":
        for st in ORDEM:
            for p in passos:
                if p["status"] == st:
                    acao = {"a_corrigir": "corrigir", "em_andamento": "continuar", "produzido": "validar", "pendente": "executar"}[st]
                    print(f"{p['chave']} | {acao} | {p['descricao']}")
                    return
        print("nenhum passo pendente")
    elif a[0] == "marcar" and len(a) >= 3:
        for p in passos:
            if p["chave"] == a[1]:
                p["status"], p["obs"], p["data"] = a[2], " ".join(a[3:]), date.today().isoformat()
                salvar(d)
                print("ok")
                return
        sys.exit(f"chave não encontrada: {a[1]}")
    elif a[0] == "adicionar" and len(a) >= 3:
        if any(p["chave"] == a[1] for p in passos):
            sys.exit(f"chave já existe: {a[1]}")
        passos.append({"chave": a[1], "descricao": " ".join(a[2:]), "status": "pendente"})
        salvar(d)
        print("ok")
    else:
        print(__doc__)
        sys.exit(1)


if __name__ == "__main__":
    main()

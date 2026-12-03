#!/usr/bin/env python3
"""Gera os documentos finais a partir das fichas (fonte única de verdade).

Uso:
  python3 scripts/render_doc.py integracao <ficha.json> <saida.md>
  python3 scripts/render_doc.py sigla <ficha_sigla.json> <pasta_fichas_integracao> <saida.md>

Regras:
- Nunca escreve conteúdo que não esteja na ficha.
- Seção sem dados na ficha sai como "pendente", com o cruzamento que a preenche.
- Escapa "|" nas células das tabelas.
"""
import json
import re
import sys
from pathlib import Path

INDENT = " " * 9  # recuo das linhas internas dos blocos !!!SUCCESS/ABSTRACT/DANGER (igual aos esqueletos)

# seção -> cruzamento que a preenche (mostrado quando a seção está pendente)
ORIGEM = {
    "cartao": "02", "passos": "02", "ciclo_vida": "02", "objetos_workflow": "03",
    "caminho": "02", "flows": "07", "sucesso_falha": "07", "retry": "07",
    "ordem_limites": "09", "componentes": "04", "configuracoes": "05",
    "relacionadas": "10", "evidencias": "todos",
}


def slug(t):
    import unicodedata
    t = unicodedata.normalize("NFD", t.lower())
    t = "".join(ch for ch in t if unicodedata.category(ch) != "Mn")
    t = re.sub(r"[^a-z0-9 _-]", "", t)
    return t.replace(" ", "-")


def esc(v):
    if v is None:
        return ""
    if isinstance(v, list):
        v = "; ".join(str(x) for x in v)
    return str(v).replace("|", "\\|").replace("\n", " ")


def table(headers, rows, keys):
    out = ["| " + " | ".join(headers) + " |", "|" + "|".join(["---"] * len(headers)) + "|"]
    for r in rows:
        out.append("| " + " | ".join(esc(r.get(k)) for k in keys) + " |")
    return "\n".join(out)


def pending(secao):
    return f"> ⏳ Seção pendente — preenchida pelo cruzamento {ORIGEM.get(secao, '?')}."


def status_tag(ficha, secao):
    st = ficha.get("meta", {}).get("status_secoes", {}).get(secao)
    return f"\n<!-- status: {st} -->" if st else ""


def block(marcacao, primeira, linhas):
    out = [f"!!!{marcacao} {primeira}".rstrip()]
    out += [INDENT + l for l in linhas if l]
    return "\n".join(out)


def text_or_pending(ficha, secao):
    v = ficha.get(secao)
    if isinstance(v, dict):
        v = v.get("explicacao")
    return v if v else pending(secao)


def render_integracao(f):
    m = f.get("meta", {})
    sigla, acao = m.get("sigla", "{SIGLA}"), m.get("acao", "{acao}")
    L = [f"# {sigla} - {acao}", ""]

    # 0. Cartão
    L.append("## 0. Cartão" + status_tag(f, "cartao"))
    c = f.get("cartao")
    if c:
        L += ["", "| Informação | Valor |", "|---|---|",
              f"| Objetivo | {esc(c.get('objetivo'))} |",
              f"| Tipo de integração | {esc(c.get('tipo'))} |",
              f"| Sincronismo | {esc(c.get('sincronismo'))} |",
              f"| Dependências | {esc(c.get('dependencias'))} |"]
    else:
        L += ["", pending("cartao")]
    jornadas = m.get("jornadas_sigla", [])
    L += ["", block("SUCCESS", f"Consulta técnica nos artefatos da sigla {sigla}, repositório {m.get('alias_repo', '{ALIAS_REPO}')}",
                    [m.get("comentarios_relevantes", "")] + (["Jornadas aqui detalhadas:"] + [f" - {j}" for j in jornadas] if jornadas else [])
                    + [f"Data revisão:{m.get('data_revisao', 'dd/mm/aaaa')}"]), "", "---", ""]

    titulos = ["Visão geral por passo", "1. Primeiro, os objetos do workflow", "2. Ciclo de vida de execução",
               "3. Integrações dentro do ciclo", "4. Flows e automações declarativas", "5. Ordem, limites e reprocessamento",
               "6. Componentes técnicos", "7. Configurações de integração", "8. Integrações relacionadas", "Anexo A - Evidências"]
    busca = ["Passos do gatilho à saída", "Como ler a dinâmica dos objetos", "Fases e quem atua", "Diagrama do caminho da integração",
             "Flows, sucesso, falha e retry", "Ordem, limites e como reprocessar", "Triggers, Apex, LWC e Custom Metadata",
             "Configurações com SUCCESS/ABSTRACT/DANGER", "Integrações que se conectam a esta", "Arquivo e linha que comprovam cada fato"]
    L += ["## INDICE", "", "| Seção | O que buscar |", "|---|---|"]
    for tit, b in zip(titulos, busca):
        L.append(f"| [{tit}](#{slug(tit)}) | {b} |")
    L += ["", "---", ""]

    L.append("## Visão geral por passo" + status_tag(f, "passos"))
    p = f.get("passos")
    L += ["", table(["Passo", "Gatilho", "Componentes principais", "Saída / situação"],
                    [dict(x, componentes=" → ".join(x.get("componentes", []))) for x in p], ["passo", "gatilho", "componentes", "saida"])
          if p else pending("passos"), "", "---", ""]

    L += ["## 1. Primeiro, os objetos do workflow" + status_tag(f, "objetos_workflow"), "", text_or_pending(f, "objetos_workflow"), "", "---", ""]

    L.append("## 2. Ciclo de vida de execução" + status_tag(f, "ciclo_vida"))
    cv = f.get("ciclo_vida")
    L += ["", table(["Fase", "O que acontece", "Quem atua"], cv, ["fase", "o_que_acontece", "quem_atua"]) if cv else pending("ciclo_vida"), "", "---", ""]

    L.append("## 3. Integrações dentro do ciclo" + status_tag(f, "caminho"))
    cam = f.get("caminho")
    L += ["", f"### 3.1. caminho da integração {m.get('alias_curto', '')}".rstrip(), ""]
    if cam and cam.get("participantes"):
        d = ["```mermaid", "sequenceDiagram", "    autonumber"]
        for i, part in enumerate(cam["participantes"]):
            d.append(f"    participant P{i} as {part}")
        idx = {part: i for i, part in enumerate(cam["participantes"])}
        for msg in cam.get("mensagens", []):
            d.append(f"    P{idx.get(msg['de'], 0)}->>P{idx.get(msg['para'], 0)}: {msg.get('rotulo', '')}")
        d.append("```")
        L += d + ["", cam.get("explicacao") or pending("caminho")]
    else:
        L.append(pending("caminho"))
    L += ["", "---", ""]

    L.append("## 4. Flows e automações declarativas" + status_tag(f, "flows"))
    fl = f.get("flows")
    if fl is None:
        L += ["", pending("flows")]
    elif not fl:
        L += ["", f.get("flows_motivo_ausencia") or "Esta integração não usa Flows."]
    else:
        for i, x in enumerate(fl, 1):
            L += ["", f"### 4.{i}. {x.get('label', '')} - {x.get('explicacao_breve', '')}", "", x.get("explicacao", ""), "",
                  table(["Flow", "Tipo / disparo", "Objeto", "Efeito esperado"], [x], ["label", "tipo_disparo", "objeto", "efeito"])]
    n = len(fl or []) + 1
    L += ["", f"### 4.{n}. Sucesso / Conclusão / Avanço / Tratamentos de falha", "", text_or_pending(f, "sucesso_falha")]
    r = f.get("retry")
    L += ["", f"### 4.{n + 1}. Retry - integração", ""]
    if r:
        L += [r.get("explicacao", ""), ""] + ([table(["Componente", "Regra/efeito"], r["regras"], ["componente", "regra"])] if r.get("regras") else [])
    else:
        L.append(pending("retry"))
    L += ["", "---", ""]

    L += ["## 5. Ordem, limites e reprocessamento" + status_tag(f, "ordem_limites"), "", text_or_pending(f, "ordem_limites"), "", "---", ""]

    L.append("## 6. Componentes técnicos" + status_tag(f, "componentes"))
    comp = f.get("componentes")
    if comp:
        L += ["", "### 6.1. Triggers e Apex", "", table(["Entrada / camada", "Componente", "Papel nesta integração"], comp.get("apex", []), ["camada", "componente", "papel"])]
        L += ["", "### 6.2. LWC, Aura e páginas", ""]
        L.append(table(["Componente", "Onde aparece", "Apex que chama", "Papel nesta integração"], comp["ui"], ["componente", "onde", "apex", "papel"])
                 if comp.get("ui") else (comp.get("ui_motivo_ausencia") or "Esta integração não tem interface própria."))
        L += ["", "### 6.3. Custom Metadata e configurações por ambiente", ""]
        L.append(table(["Tipo (__mdt)", "Registro", "Finalidade", "Campos relevantes"], comp["cmdt"], ["tipo", "registro", "finalidade", "campos"])
                 if comp.get("cmdt") else (comp.get("cmdt_motivo_ausencia") or "Esta integração não usa Custom Metadata."))
    else:
        L += ["", pending("componentes")]
    L += ["", "---", ""]

    L.append("## 7. Configurações de integração" + status_tag(f, "configuracoes"))
    L += render_configuracoes(f.get("configuracoes"))
    L += ["", "---", ""]

    L.append("## 8. Integrações relacionadas" + status_tag(f, "relacionadas"))
    rel = f.get("relacionadas")
    if rel is None:
        L += ["", pending("relacionadas")]
    elif not rel:
        L += ["", "Esta integração é independente: não aciona nem é acionada por outra integração da sigla."]
    else:
        L += ["", table(["Integração", "Relação", "Documento"], rel, ["integracao", "relacao", "documento"])]
    L += ["", "---", ""]

    ev = f.get("evidencias")
    L += ["## Anexo A - Evidências", "", table(["Ref", "Arquivo/linha", "O que comprova"], ev, ["ref", "arquivo_linha", "comprova"]) if ev else pending("evidencias"), ""]
    return "\n".join(L)


TIPOS_CONFIG = ["Connected App / External ClientApp", "Certificado", "Remote Site Settings", "Endpoints", "Named Credential", "External Credential"]


def render_configuracoes(cfgs, nivel="####"):
    if not cfgs:
        return ["", pending("configuracoes")]
    by = {c.get("tipo"): c for c in cfgs}
    out = []
    for t in TIPOS_CONFIG:
        c = by.get(t)
        out += ["", f"{nivel} {t}", ""]
        if not c:
            out.append(pending("configuracoes"))
            continue
        out.append(block(c.get("marcacao", "DANGER"), c.get("titulo", ""), c.get("linhas", [])))
        if c.get("explicacao"):
            out += ["", c["explicacao"]]
    return out


def render_sigla(fs, pasta):
    m = fs.get("meta", {})
    sigla = m.get("sigla", "{SIGLA}")
    fichas = []
    for p in sorted(Path(pasta).glob("*.json")):
        fichas.append(json.loads(p.read_text(encoding="utf-8")))
    nomes = [x.get("meta", {}).get("alias_curto") or x.get("meta", {}).get("id") for x in fichas]

    L = [f"# {sigla} - inventário técnico de integração", "",
         block("SUCCESS", f"Consulta técnica nos artefatos da sigla {sigla}, repositório {m.get('alias_repo', '{ALIAS_REPO}')}",
               [m.get("comentarios_relevantes", ""), "Jornadas aqui detalhadas:"] + [f" - {n}" for n in nomes]
               + [f"Data revisão:{m.get('data_revisao', 'dd/mm/aaaa')}"]), "", "---", "",
         "## INDICE", "", "| Seção | O que buscar |", "|---|---|",
         f"| [1. Resumo executivo e limites da cadeia](#{slug('1. Resumo executivo e limites da cadeia')}) | Caminho, entrada e saída de cada integração |",
         f"| [2. Modelo de dados para consulta rápida](#{slug('2. Modelo de dados para consulta rápida')}) | Objetos e o papel de cada um |",
         f"| [3. Configurações de integração](#{slug('3. Configurações de integração')}) | O que cada integração usa ou não usa |",
         f"| [4. Acesso](#{slug('4. Acesso')}) | Usuário de integração e permissões |",
         f"| [5. Componentes compartilhados entre integrações](#{slug('5. Componentes compartilhados entre integrações')}) | Impacto de uma alteração |",
         f"| [6. Escopo e pontos de validação](#{slug('6. Escopo e pontos de validação')}) | O que verificar na org |",
         "", "| Documento | Integração |", "|---|---|"]
    for x in fichas:
        xm = x.get("meta", {})
        L.append(f"| [{esc(xm.get('arquivo_doc', ''))}]({xm.get('arquivo_doc', '')}) | {esc(xm.get('alias_curto') or xm.get('id'))} |")
    L += ["", "---", "", "## 1. Resumo executivo e limites da cadeia", "",
          table(["Caminho", "Entrada", "Saída"], [dict(x.get("cadeia", {}), caminho=x.get("meta", {}).get("alias_curto")) for x in fichas], ["caminho", "entrada", "saida"])]
    if fs.get("mermaid_sigla"):
        L += ["", "```mermaid", fs["mermaid_sigla"], "```"]
    L += ["", "---", "", "## 2. Modelo de dados para consulta rápida", ""]
    objs = {}
    for x in fichas:
        for o in x.get("objetos", []):
            objs.setdefault(o.get("objeto"), o.get("papel"))
    L.append(table(["objeto", "Papel na sigla"], [{"objeto": k, "papel": v} for k, v in sorted(objs.items())], ["objeto", "papel"]) if objs else pending("objetos_workflow"))
    L += ["", "---", "", "## 3. Configurações de integração"]
    for i, x in enumerate(fichas, 1):
        xm = x.get("meta", {})
        L += ["", f"### 3.{i}. {xm.get('alias_curto') or xm.get('id')}", "", f"[Explicação detalhada]({xm.get('arquivo_doc', '')}#{slug('7. Configurações de integração')})"]
        L += render_configuracoes(x.get("configuracoes"))
    L += ["", "---", "", "## 4. Acesso", ""]
    acessos = [dict(a, integracoes=(x.get("meta", {}).get("alias_curto"))) for x in fichas for a in x.get("acessos", [])]
    L.append(table(["Tipo", "Nome", "Acesso concedido", "Integrações"], acessos, ["tipo", "nome", "acesso", "integracoes"]) if acessos else pending("componentes"))
    L += ["", "---", "", "## 5. Componentes compartilhados entre integrações", ""]
    uso = {}
    for x in fichas:
        al = x.get("meta", {}).get("alias_curto")
        for grupo in (x.get("componentes") or {}).values():
            if isinstance(grupo, list):
                for c in grupo:
                    nome = c.get("componente") or c.get("registro")
                    if nome:
                        uso.setdefault(nome, set()).add(al)
    comp = [{"componente": k, "integracoes": sorted(v)} for k, v in sorted(uso.items()) if len(v) > 1]
    L.append(table(["Componente", "Integrações afetadas"], comp, ["componente", "integracoes"]) if comp else "Nenhum componente é compartilhado entre as integrações desta sigla.")
    L += ["", "---", "", "## 6. Escopo e pontos de validação", "", "### 6.1. Validações que exigem estado vivo da org", ""]
    dang = []
    for x in fichas:
        al = x.get("meta", {}).get("alias_curto")
        for c in x.get("configuracoes") or []:
            if c.get("marcacao") == "DANGER":
                dang.append({"integracao": al, "item": c.get("tipo"), "verificar": " ".join(c.get("linhas", []))})
        for pnd in x.get("pendencias_org", []):
            dang.append({"integracao": al, "item": pnd.get("item"), "verificar": pnd.get("verificar")})
    L.append(table(["Integração", "Item", "O que verificar na org"], dang, ["integracao", "item", "verificar"]) if dang else "Nenhum item depende de verificação na org.")
    L += ["", "### 6.2. Observações técnicas e de configuração", ""]
    obs = fs.get("observacoes", []) + [o for x in fichas for o in x.get("observacoes", [])]
    L += [f"- {o}" for o in obs] if obs else ["Sem observações adicionais."]
    L += ["", "---", "", "## Anexo A - Fontes principais no repositório", ""]
    arqs = sorted({e.get("arquivo_linha", "").split(":")[0] for x in fichas for e in x.get("evidencias", []) if e.get("arquivo_linha")})
    L.append(table(["Arquivo"], [{"a": a} for a in arqs], ["a"]) if arqs else pending("evidencias"))
    return "\n".join(L) + "\n"


def main():
    if len(sys.argv) >= 4 and sys.argv[1] == "integracao":
        ficha = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
        Path(sys.argv[3]).parent.mkdir(parents=True, exist_ok=True)
        Path(sys.argv[3]).write_text(render_integracao(ficha), encoding="utf-8")
    elif len(sys.argv) >= 5 and sys.argv[1] == "sigla":
        fs = json.loads(Path(sys.argv[2]).read_text(encoding="utf-8"))
        Path(sys.argv[4]).parent.mkdir(parents=True, exist_ok=True)
        Path(sys.argv[4]).write_text(render_sigla(fs, sys.argv[3]), encoding="utf-8")
    else:
        print(__doc__)
        sys.exit(1)
    print("ok")


if __name__ == "__main__":
    main()

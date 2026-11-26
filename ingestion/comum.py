"""
Funções usadas por todos os scripts de ingestão.

Em vez de repetir o mesmo código em cada script, ele fica aqui.
Os scripts fazem: from comum import baixar_arquivo, ...
"""

import json
import ssl
import urllib.request
import zipfile
from datetime import datetime, timezone
from pathlib import Path

import certifi

# Pasta do projeto (a pasta acima de "ingestion")
PASTA_DO_PROJETO = Path(__file__).resolve().parent.parent
PASTA_BRONZE = PASTA_DO_PROJETO / "data" / "bronze"

# Alguns sites recusam downloads sem um "nome de navegador"
CABECALHOS = {"User-Agent": "beyond-court-ingestion/1.0"}

# Conexão segura (HTTPS) com a verificação normal de certificados.
# O Python 3.13+ liga por padrão uma checagem extra ("X509 strict") que recusa
# alguns certificados válidos, como o do web.archive.org. Desligamos só ela;
# o certificado continua sendo verificado.
CONTEXTO_SSL = ssl.create_default_context()
CONTEXTO_SSL.verify_flags &= ~ssl.VERIFY_X509_STRICT

# Além das autoridades raiz do Windows, confiamos na lista oficial da Mozilla
# (pacote certifi). Algumas raízes legítimas, como a GlobalSign Root R46 usada
# pelo INEP, podem não estar instaladas no Windows.
CONTEXTO_SSL.load_verify_locations(cafile=certifi.where())

# Alguns servidores (ex.: download.inep.gov.br) não enviam o certificado
# "intermediário" da cadeia. Guardamos esses intermediários na pasta
# ingestion/certificados e os adicionamos aqui.
# Desligamos o "partial chain" para que um intermediário NÃO baste sozinho:
# a cadeia ainda precisa chegar a uma autoridade raiz confiável do sistema.
CONTEXTO_SSL.verify_flags &= ~ssl.VERIFY_X509_PARTIAL_CHAIN
for _certificado in (Path(__file__).parent / "certificados").glob("*.pem"):
    CONTEXTO_SSL.load_verify_locations(cafile=str(_certificado))


def ja_baixado(pasta):
    """Uma versão só conta como baixada se o _metadados.json existe (é gravado por último)."""
    return (pasta / "_metadados.json").exists()


def baixar_texto(url):
    """Baixa uma página (ou resposta de API) e devolve como texto."""
    pedido = urllib.request.Request(url, headers=CABECALHOS)
    with urllib.request.urlopen(pedido, timeout=60, context=CONTEXTO_SSL) as resposta:
        return resposta.read().decode("utf-8", errors="replace")


def data_de_modificacao(url):
    """Pergunta ao servidor quando o arquivo foi modificado (sem baixá-lo)."""
    pedido = urllib.request.Request(url, headers=CABECALHOS, method="HEAD")
    with urllib.request.urlopen(pedido, timeout=60, context=CONTEXTO_SSL) as resposta:
        texto = resposta.headers["Last-Modified"]  # ex.: "Thu, 22 Oct 2026 19:00:13 GMT"
    return datetime.strptime(texto, "%a, %d %b %Y %H:%M:%S GMT").date()


def baixar_arquivo(url, destino):
    """
    Baixa um arquivo grande em pedaços, mostrando o progresso.
    Grava primeiro como "<nome>.parcial" e só renomeia no final:
    se o arquivo com o nome final existe, o download terminou inteiro.
    """
    destino = Path(destino)
    parcial = destino.with_name(destino.name + ".parcial")
    pedido = urllib.request.Request(url, headers=CABECALHOS)
    with urllib.request.urlopen(pedido, timeout=300, context=CONTEXTO_SSL) as resposta:
        tamanho_total = int(resposta.headers.get("Content-Length", 0))
        baixado = 0
        with open(parcial, "wb") as arquivo:
            while True:
                pedaco = resposta.read(1024 * 1024)  # 1 MB por vez
                if not pedaco:
                    break
                arquivo.write(pedaco)
                baixado += len(pedaco)
                if tamanho_total:
                    pct = baixado / tamanho_total * 100
                    print(f"\r  Baixando... {pct:5.1f}%", end="", flush=True)
    print()
    if tamanho_total and baixado != tamanho_total:
        raise RuntimeError(f"Download incompleto: {baixado} de {tamanho_total} bytes.")
    parcial.replace(destino)  # só agora o arquivo ganha o nome final


def descompactar(caminho_zip, pasta_destino, filtro=None):
    """
    Descompacta o zip, ignorando a pasta __MACOSX (lixo criado pelo Mac).
    filtro (opcional): função que recebe o nome do arquivo e diz se deve extrair.
    """
    with zipfile.ZipFile(caminho_zip) as zip_:
        arquivos = [
            n for n in zip_.namelist()
            if not n.startswith("__MACOSX") and not n.endswith("/")
            and (filtro is None or filtro(n))
        ]
        zip_.extractall(pasta_destino, members=arquivos)
    for nome in arquivos:
        print(f"  - {nome}")
    return arquivos


def salvar_metadados(pasta, fonte, url, versao, arquivos):
    """Grava _metadados.json contando de onde veio o dado e quando foi baixado."""
    metadados = {
        "fonte": fonte,
        "url": url,
        "versao": versao,
        "baixado_em": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "arquivos": arquivos,
    }
    (pasta / "_metadados.json").write_text(
        json.dumps(metadados, indent=2, ensure_ascii=False), encoding="utf-8"
    )

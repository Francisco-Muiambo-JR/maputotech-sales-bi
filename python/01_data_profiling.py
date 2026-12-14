import pandas as pd
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = BASE_DIR / "data" / "raw"

ficheiros = [
    "lojas",
    "produtos",
    "vendas",
    "itens_venda",
    "pagamentos"
]

dados = {}

for nome in ficheiros:
    dados[nome] = pd.read_csv(
        RAW_DIR / f"{nome}.csv",
        sep=";",
        encoding="utf-8"
    )

    print(f"\n=== {nome.upper()} ===")
    print(dados[nome].head())
    print(dados[nome].shape)
    dados[nome].info()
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

print("\n=== REGISTOS DUPLICADOS ===")

for nome, df in dados.items():
    duplicados = df.duplicated().sum()

    print(f"{nome}: {duplicados}")


chaves_primarias = {
    "lojas": "id_loja",
    "produtos": "id_produto",
    "vendas": "id_venda",
    "itens_venda": "id_item",
    "pagamentos": "id_pagamento"
}

print("\n=== CHAVES PRIMARIAS DUPLICADAS ===")
for nome, df in dados.items():
    chave = chaves_primarias[nome]

    duplicados = df.duplicated(subset=[chave]).sum()

    print(f"{nome}: {duplicados}")


print("\n=== TEXTOS VAZIOS ===")

for nome, df in dados.items():

    colunas_texto = df.select_dtypes(include=["str", "object"])

    vazios = 0

    for coluna in colunas_texto.columns:
        vazios += colunas_texto[coluna].str.strip().eq("").sum()

    print(f"{nome}: {vazios}")



relacionamentos = [
    ("vendas", "id_loja", "lojas"),
    ("itens_venda", "id_venda", "vendas"),
    ("itens_venda", "id_produto", "produtos"),
    ("pagamentos", "id_venda", "vendas")
]

print("\n=== INTEGRIDADE REFERENCIAL ===")

for origem, chave, destino in relacionamentos:

    invalidos = dados[origem][
        ~dados[origem][chave].isin(
            dados[destino][chave]
        )
    ]

    print(
        f"{origem} -> {destino}: "
        f"{len(invalidos)} referencias invalidas"
    )

print("\n=== VALIDACAO DE DATAS ===")

datas = pd.to_datetime(
    dados["vendas"]["data_venda"],
    format="%Y-%m-%d",
    errors="coerce"
)

datas_invalidas = datas.isna().sum()

print(f"Datas invalidas: {datas_invalidas}")
print(f"Primeira venda: {datas.min()}")
print(f"Ultima venda: {datas.max()}")


print("\n=== VALIDACAO DE VALORES NUMERICOS ===")

validacao_valores_numericos = [
    ("produtos", "preco_referencia_mt"),
    ("produtos", "custo_referencia_mt"),
    ("itens_venda", "preco_unitario"),
    ("itens_venda", "custo_unitario"),
    ("pagamentos", "valor")
]

for origem, atributo in validacao_valores_numericos:

    invalidos = dados[origem][
        dados[origem][atributo] < 0
    ]

    print(
        f"{origem} -> {atributo}: "
        f"{len(invalidos)} valores invalidos"
    )

quantidades_invalidas = dados["itens_venda"][
    dados["itens_venda"]["quantidade"] <= 0
]

print(
    f"itens_venda -> quantidade: "
    f"{len(quantidades_invalidas)} valores invalidos"
)

print("\n=== VALIDACAO DE ESTADOS ===")

estados_permitidos = [
    "concluida",
    "cancelada"
]

estados_invalidos = dados["vendas"][
    ~dados["vendas"]["estado"].isin(estados_permitidos)
]

print(f"Estados invalidos: {len(estados_invalidos)}")

import pandas as pd
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent.parent
RAW_DIR = BASE_DIR / "data" / "raw"

ficheiros = [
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

vendas = dados["vendas"]
itens = dados["itens_venda"]
pagamentos = dados["pagamentos"]

itens["valor_total"] = (
    itens["quantidade"] * itens["preco_unitario"]
)

itens["custo_total"] = (
    itens["quantidade"] * itens["custo_unitario"]
)

itens["lucro_bruto"] = (
    itens["valor_total"] - itens["custo_total"]
)

print("\n=== CALCULOS FINANCEIROS ===")
print(itens.head(10).to_string(index=False))

totais_vendas = (
    itens.groupby("id_venda")["valor_total"]
    .sum()
    .reset_index()
)

print("\n=== TOTAIS POR VENDA ===")

print(totais_vendas.head(10))
print(totais_vendas.shape)

totais_pagamentos = (
    pagamentos.groupby("id_venda")["valor"]
    .sum()
    .reset_index()
    .rename(columns={"valor": "total_pago"})
)

print("\n=== TOTAIS POR VENDA (PAGAMENTOS) ===")
print(totais_pagamentos.head(10))
print(totais_pagamentos.shape)

reconciliacao = vendas.merge(
    totais_vendas,
    on="id_venda",
    how="left",
    validate="one_to_one"
)

reconciliacao = reconciliacao.merge(
    totais_pagamentos,
    on="id_venda",
    how="left",
    validate="one_to_one"
)

print("\n=== RECONCILIACAO FINANCEIRA ===")
print(reconciliacao.head(10))
print(reconciliacao.shape)

print("\n=== VENDAS SEM PAGAMENTOS ===")

sem_pagamentos = reconciliacao[
    reconciliacao["total_pago"].isna()
]

print(f"Total: {len(sem_pagamentos)}")
print(sem_pagamentos.head(10))
print(sem_pagamentos["estado"].value_counts())

concluidas = reconciliacao[
    reconciliacao["estado"] == "concluida"
].copy()

concluidas["divergencia"] = (
    concluidas["total_pago"].fillna(0)
    - concluidas["valor_total"]
)

vendas_reconciliadas = concluidas[
    concluidas["divergencia"] == 0
]

vendas_maior = concluidas[
    concluidas["divergencia"] > 0
]

vendas_menor = concluidas[
    concluidas["divergencia"] < 0
]

print("\n=== RESULTADO DA RECONCILIACAO ===")

print(f"Vendas reconciliadas: {len(vendas_reconciliadas)}")

print(f"Pagamentos excessivos: {len(vendas_maior)}")
print(f"Pagamentos insuficientes: {len(vendas_menor)}")
print(f"Total de vendas concluidas: {len(concluidas)}")

total_insuficiente = vendas_menor["divergencia"].abs().sum()

total_excessivo = vendas_maior["divergencia"].sum()

divergencia_total = concluidas["divergencia"].abs().sum()

print("\n=== MONTANTES DAS DIVERGENCIAS ===")

print(f"Total insuficiente: {total_insuficiente:.2f} MT")
print(f"Total excessivo: {total_excessivo:.2f} MT")
print(f"Divergencia absoluta: {divergencia_total:.2f} MT")

print("\n=== VENDAS CANCELADAS COM PAGAMENTOS ===")

canceladas_com_pagamentos = reconciliacao[
    (reconciliacao["estado"] == "cancelada")
    & (reconciliacao["total_pago"].notna())
]

print(
    f"Vendas canceladas com pagamentos: "
    f"{len(canceladas_com_pagamentos)}"
)

print(
    f"Montante dos pagamentos: "
    f"{canceladas_com_pagamentos['total_pago'].sum():.2f} MT"
)

print("\n=== VERIFICACAO FINAL ===")

print(f"Vendas sem itens: {reconciliacao['valor_total'].isna().sum()}")

print(
    f"Vendas concluidas sem pagamentos: "
    f"{concluidas['total_pago'].isna().sum()}"
)

total_classificadas = (
    len(vendas_reconciliadas)
    + len(vendas_maior)
    + len(vendas_menor)
)

print(f"Vendas classificadas: {total_classificadas}")

print(
    f"Classificacao completa: "
    f"{total_classificadas == len(concluidas)}"
)
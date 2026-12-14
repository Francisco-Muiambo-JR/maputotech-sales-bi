import psycopg
from getpass import getpass

# Configuração da ligação
HOST = "localhost"
PORTA = 5432
BASE_DADOS = "maputotech_db"
UTILIZADOR = "postgres"

# A palavra-passe não fica guardada no código
senha = getpass("Palavra-passe do PostgreSQL: ")

try:
    with psycopg.connect(
        host=HOST,
        port=PORTA,
        dbname=BASE_DADOS,
        user=UTILIZADOR,
        password=senha,
        connect_timeout=5
    ) as conexao:

        with conexao.cursor() as cursor:

            cursor.execute(
                "SELECT current_database(), current_user;"
            )

            resultado = cursor.fetchone()

            print("Ligação estabelecida com sucesso!")
            print("Base de dados:", resultado[0])
            print("Utilizador:", resultado[1])

except psycopg.Error as erro:
    print("Erro ao estabelecer ligação:")
    print(erro)
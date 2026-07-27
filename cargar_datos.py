import pandas as pd
import pyodbc

SQL_SERVER_CONFIG = {
    'driver': '{ODBC Driver 17 for SQL Server}',
    'server': r'LAPTOP-JSFG4MLT\JUAN CARLOS HURTADO',
    'database': 'rachas_db',
    'trusted_connection': 'yes'
}

EXCEL_FILE = r'C:\Users\JUAN CARLOS HURTADO\Desktop\TuyaTesting\Rachas.xlsx'

conn_str = f"DRIVER={SQL_SERVER_CONFIG['driver']};SERVER={SQL_SERVER_CONFIG['server']};DATABASE={SQL_SERVER_CONFIG['database']};Trusted_Connection=yes;"
conn = pyodbc.connect(conn_str)
cursor = conn.cursor()

cursor.execute("DELETE FROM dbo.historia_saldos;")
cursor.execute("DELETE FROM dbo.clientes_retiros;")

historia = pd.read_excel(EXCEL_FILE, sheet_name='historia')
retiros = pd.read_excel(EXCEL_FILE, sheet_name='retiros')

historia['corte_mes'] = pd.to_datetime(historia['corte_mes']).dt.date
historia['saldo'] = pd.to_numeric(historia['saldo'])
historia = historia.dropna()

retiros['fecha_retiro'] = pd.to_datetime(retiros['fecha_retiro']).dt.date
retiros = retiros.dropna()

for _, row in historia.iterrows():
    cursor.execute(
        "IF NOT EXISTS (SELECT 1 FROM dbo.historia_saldos WHERE identificacion=? AND corte_mes=?) INSERT INTO dbo.historia_saldos VALUES (?, ?, ?)",
        (row['identificacion'], row['corte_mes'], row['identificacion'], row['corte_mes'], float(row['saldo']))
    )

for _, row in retiros.iterrows():
    cursor.execute(
        "IF NOT EXISTS (SELECT 1 FROM dbo.clientes_retiros WHERE identificacion=?) INSERT INTO dbo.clientes_retiros VALUES (?, ?)",
        (row['identificacion'], row['identificacion'], row['fecha_retiro'])
    )

conn.commit()
conn.close()

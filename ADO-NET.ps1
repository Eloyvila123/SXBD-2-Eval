# 1. Definición de la conexión con el parámetro de confianza SSL
$SqlConn = New-Object System.Data.SqlClient.SqlConnection("Server=localhost; Database=CoruBombers; Integrated Security=True; TrustServerCertificate=True;")

# 2. Apertura de la conexión
$SqlConn.Open()

# 3. Configuración del comando apuntando a una tabla existente en su esquema
$cmd = $SqlConn.CreateCommand()
$cmd.CommandType = 'Text'
$cmd.CommandText = 'SELECT * FROM dbo.Personal'

# 4. Ejecución de la consulta y volcado de los datos a memoria (DataTable)
$resultado = $cmd.ExecuteReader()
$dt = New-Object System.Data.DataTable
$dt.Load($resultado)

# 5. Cierre ordenado de la conexión (Obligatorio para no saturar el servidor)
$SqlConn.Close()

# 6. Exportación a CSV (Asegúrese de que el directorio C:\Scripts\Reportes\ existe)
$dt | Export-Csv -LiteralPath "C:\Scripts\Reportes\listado_personal.csv" -NoTypeInformation

# 7. Visualización de los resultados directamente en la consola
$dt | Format-Table -AutoSize
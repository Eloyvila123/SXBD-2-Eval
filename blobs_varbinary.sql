USE CoruBombers;
GO

-- PASO 1: Creación de la tabla con la columna VARBINARY(MAX) para el BLOB
CREATE TABLE Fotografias_Vehiculos (
    FotoID INT IDENTITY(1,1) PRIMARY KEY,
    VehiculoID INT,
    NombreArchivo NVARCHAR(100),
    DatosImagen VARBINARY(MAX) -- Columna destinada a almacenar el archivo binario
);
GO

-- PASO 2: Inserción de un archivo (BLOB) desde el sistema de ficheros local
-- Nota: Asegúrese de que la imagen existe en la ruta especificada de su disco duro.
INSERT INTO Fotografias_Vehiculos (VehiculoID, NombreArchivo, DatosImagen)
SELECT 
    1, 
    'bomba_urbana_ligera.jpg', 
    BulkColumn 
FROM OPENROWSET(BULK 'C:\Imágenes\bomba_urbana_ligera.jpg', SINGLE_BLOB) AS Imagen;
GO

-- PASO 3: Verificación de la inserción de los datos
SELECT FotoID, VehiculoID, NombreArchivo, DatosImagen 
FROM Fotografias_Vehiculos;
GO
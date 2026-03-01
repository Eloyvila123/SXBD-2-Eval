USE CoruBombers;
GO
--Creamos un sp
-- 1. Por si acaso quedara algún rastro anterior, lo eliminamos
DROP PROCEDURE IF EXISTS dbo.proBuscarPersonalPorRango;
GO

-- 2. Creamos el procedimiento directamente con la orden de encriptar el código fuente
CREATE PROCEDURE dbo.proBuscarPersonalPorRango
    @Rango NVARCHAR(50)
WITH ENCRYPTION
AS
BEGIN
    SELECT PersonalID, DNI, Nombre, Apellido1, Rango, TurnoID
    FROM dbo.Personal
    WHERE Rango = @Rango;
END
GO

-------------------------
--Encriptacion de sp
USE CoruBombers;
GO

-- Modificamos el procedimiento para encriptarlo
ALTER PROCEDURE dbo.proBuscarPersonalPorRango
    @Rango NVARCHAR(50)
WITH ENCRYPTION
AS
BEGIN
    SELECT PersonalID, DNI, Nombre, Apellido1, Rango, TurnoID
    FROM dbo.Personal
    WHERE Rango = @Rango;
END
GO
---------------------------------
--Encriptación de columnas
USE CoruBombers;
GO

-- 1. Creamos la Clave Maestra de la base de datos
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'PasswordFuerte123!';

-- 2. Creamos un Certificado
CREATE CERTIFICATE CertificadoBomberos WITH SUBJECT = 'Proteccion DNI';

-- 3. Creamos una Clave Simétrica protegida por el certificado
CREATE SYMMETRIC KEY ClaveSimetricaDNI 
WITH ALGORITHM = AES_256 
ENCRYPTION BY CERTIFICATE CertificadoBomberos;
GO

-- 4. Añadimos una columna VARBINARY para guardar el DNI encriptado
ALTER TABLE dbo.Personal ADD DniEncriptado VARBINARY(MAX);
GO

-- 5. Abrimos la clave y encriptamos los datos
OPEN SYMMETRIC KEY ClaveSimetricaDNI DECRYPTION BY CERTIFICATE CertificadoBomberos;

UPDATE dbo.Personal 
SET DniEncriptado = EncryptByKey(Key_GUID('ClaveSimetricaDNI'), DNI);

CLOSE SYMMETRIC KEY ClaveSimetricaDNI;
GO

------------------------
--Encriptación de columnas usando Passphrase

USE CoruBombers;
GO

-- 1. Añadimos la nueva columna binaria para el nombre cifrado
ALTER TABLE dbo.Personal ADD NombreEncriptado VARBINARY(MAX);
GO

-- 2. Encriptamos dinámicamente el contenido de la columna 'Nombre' que ya existe
UPDATE dbo.Personal
SET NombreEncriptado = EncryptByPassPhrase('ClaveSecretaParque', Nombre);
GO

-- 3. Hacemos la consulta para comprobar la magia
SELECT 
    PersonalID,
    Nombre AS NombreOriginal,
    NombreEncriptado,
    CONVERT(VARCHAR(100), DecryptByPassPhrase('ClaveSecretaParque', NombreEncriptado)) AS NombreDesencriptado
FROM dbo.Personal;
GO

-------------------------------------------------
--Encriptación de copias de seguridad

USE master;
GO

-- Creamos la Master Key en master si no existe
CREATE MASTER KEY ENCRYPTION BY PASSWORD = 'MasterPassword123!';

-- Creamos el certificado para los backups
CREATE CERTIFICATE CertBackupCoruBombers WITH SUBJECT = 'Certificado Backups';
GO

-- Realizamos el Backup encriptado de CoruBombers
BACKUP DATABASE CoruBombers 
TO DISK = 'C:\BD\Backups\CoruBombers_Cifrado.bak'
WITH ENCRYPTION (ALGORITHM = AES_256, SERVER CERTIFICATE = CertBackupCoruBombers),
STATS = 10;
GO

----------------------------------
--TDE

USE master;
GO
-- Asumimos que la Master Key y un certificado ya existen en master (creados en el paso anterior)

USE CoruBombers;
GO
-- 1. Creamos la clave de encriptación de la base de datos (DEK)
CREATE DATABASE ENCRYPTION KEY
WITH ALGORITHM = AES_256
ENCRYPTION BY SERVER CERTIFICATE CertBackupCoruBombers;
GO

-- 2. Activamos TDE en nuestra base de datos
ALTER DATABASE CoruBombers SET ENCRYPTION ON;
GO

-----------------------------------
--Always encrypted
--Por interfaz gráfica
USE CoruBombers;
GO

-- Con la conexión configurada correctamente, SSMS desencripta los datos "al vuelo"
USE CoruBombers;
GO
SELECT 
    PersonalID, 
    Nombre, 
    Apellido1, 
    Rango, 
    DNI -- (O la columna que hayas protegido con Always Encrypted)
FROM dbo.Personal;
GO
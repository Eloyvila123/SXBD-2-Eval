USE CoruBombers;
GO

-- Creación del Procedimiento Almacenado
CREATE PROCEDURE dbo.proBuscarPersonalPorRango
    @Rango NVARCHAR(50)
AS
BEGIN
    SELECT PersonalID, DNI, Nombre, Apellido1, Rango, TurnoID
    FROM dbo.Personal
    WHERE Rango = @Rango;
END


----------------------

EXEC dbo.proBuscarPersonalPorRango @Rango = 'Bombero';

GO

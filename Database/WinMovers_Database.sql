-- =====================================================================
-- WinMovers - Script de Creación de Base de Datos
-- Motor: SQL Server
-- Versión: 3.0.0
-- Fecha: 2026-12-11
-- Descripción: Sistema interno de gestión de traslados y mudanzas
-- =====================================================================
-- ESTRUCTURA DE ESTE SCRIPT
--   1. Prólogo          : crea la base de datos WinMoversDB si no existe.
--   2. Esquema (EF Core): tablas, llaves foráneas, índices, restricciones
--                         y el registro de las 5 migraciones en
--                         __EFMigrationsHistory.
--                         >> Esta sección se GENERA con (desde la raíz
--                            del proyecto):
--                            dotnet ef migrations script --idempotent
--                         No editar a mano: regenerarla cada vez que se
--                         agregue una migración. Así el script nunca se
--                         desfasa del modelo y "dotnet ef database update"
--                         no intenta repetir migraciones ya aplicadas.
--   2b. Ajustes         : valores por defecto que el esquema de EF no
--                         define y que los procedimientos necesitan.
--   3. Seeds            : roles de Identity y Catálogo de Documentos
--                         (no están en las migraciones). Se pueden
--                         ejecutar más de una vez sin duplicar datos.
--   4. Procedimientos   : stored procedures, vista e índices de
--                         rendimiento (no están en EF). Usan CREATE OR
--                         ALTER, por lo que el script se puede volver a
--                         ejecutar.
-- =====================================================================
-- Módulos:
--   ORD - Órdenes de Trabajo
--   VIS - Control de Visitas
--   EXP - Exportaciones (Checklist de embarque)
--   IMP - Importaciones (Checklist de embarque)
--   COT - Cotizaciones (HU-COT-001 a 004)
--   INV - Inventario, bienes de mudanza y listas de embalaje
--   AUT - Usuarios, Roles, 2FA y Auditoría (Identity)
-- =====================================================================

-- =====================================================================
-- 1. PRÓLOGO
-- =====================================================================
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'WinMoversDB')
BEGIN
    CREATE DATABASE WinMoversDB;
END
GO

USE WinMoversDB;
GO

-- Requerido para los índices filtrados, la vista y los procedimientos.
-- SSMS y EF Core dejan estas opciones en ON automáticamente, pero sqlcmd
-- las deja en OFF y la creación de índices filtrados fallaría.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- =====================================================================
-- 2. ESQUEMA (generado por EF Core - no editar a mano)
-- =====================================================================
IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE TABLE [ControlVisitas] (
        [IdVisita] int NOT NULL IDENTITY,
        [FechaLlamada] datetime2 NULL,
        [FechaVisita] datetime2 NULL,
        [Hora] nvarchar(10) NULL,
        [NombreCliente] nvarchar(150) NOT NULL,
        [TelefonoHabitacion] nvarchar(30) NULL,
        [TelefonoCelular] nvarchar(30) NULL,
        [Empresa] nvarchar(150) NULL,
        [TelefonoCompania] nvarchar(30) NULL,
        [DireccionOrigen] nvarchar(500) NULL,
        [DireccionDestino] nvarchar(500) NULL,
        [Observaciones] nvarchar(max) NULL,
        [PuertaAPuerta] bit NOT NULL,
        [PuertaAPuerto] bit NOT NULL,
        [Empaque] bit NOT NULL,
        [MudanzaLocal] bit NOT NULL,
        [Origen] nvarchar(150) NULL,
        [TramitesAduana] nvarchar(100) NULL,
        [Flete] nvarchar(100) NULL,
        [Destino] nvarchar(150) NULL,
        [TarifaTotal] nvarchar(100) NULL,
        [CompaniaMaritima] nvarchar(100) NULL,
        [Corresponsal] nvarchar(100) NULL,
        [HechoPor] nvarchar(100) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_ControlVisitas] PRIMARY KEY ([IdVisita])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE TABLE [Exportaciones] (
        [IdExportacion] int NOT NULL IDENTITY,
        [NombreCliente] nvarchar(150) NOT NULL,
        [Referencia] nvarchar(100) NULL,
        [Fecha] datetime2 NULL,
        [Observaciones] nvarchar(max) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Exportaciones] PRIMARY KEY ([IdExportacion])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE TABLE [Importaciones] (
        [IdImportacion] int NOT NULL IDENTITY,
        [NombreCliente] nvarchar(150) NOT NULL,
        [Referencia] nvarchar(100) NULL,
        [Fecha] datetime2 NULL,
        [Observaciones] nvarchar(max) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Importaciones] PRIMARY KEY ([IdImportacion])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE TABLE [OrdenesTrabajo] (
        [IdOrden] int NOT NULL IDENTITY,
        [NumeroOT] nvarchar(20) NOT NULL,
        [FechaServicio] datetime2 NULL,
        [Fecha] datetime2 NULL,
        [Hora] nvarchar(10) NULL,
        [NombreCliente] nvarchar(150) NOT NULL,
        [TelefonoCelular] nvarchar(30) NULL,
        [TelefonoResidencia] nvarchar(30) NULL,
        [Compania] nvarchar(150) NULL,
        [TelefonoEmpresa] nvarchar(30) NULL,
        [Contacto] nvarchar(150) NULL,
        [DireccionOrigen] nvarchar(500) NULL,
        [DireccionDestino] nvarchar(500) NULL,
        [DetalleServicio] nvarchar(max) NULL,
        [Materiales] nvarchar(500) NULL,
        [FacturarA] nvarchar(150) NULL,
        [DireccionCobro] nvarchar(500) NULL,
        [HechoPor] nvarchar(100) NULL,
        [FechaCreacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [FechaActualizacion] datetime2 NULL,
        CONSTRAINT [PK_OrdenesTrabajo] PRIMARY KEY ([IdOrden])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE TABLE [ExportacionesDocumentos] (
        [IdDocumento] int NOT NULL IDENTITY,
        [IdExportacion] int NOT NULL,
        [NombreDocumento] nvarchar(200) NOT NULL,
        [TipoAgente] nvarchar(20) NOT NULL,
        [Completado] bit NOT NULL,
        CONSTRAINT [PK_ExportacionesDocumentos] PRIMARY KEY ([IdDocumento]),
        CONSTRAINT [FK_ExportacionesDocumentos_Exportaciones_IdExportacion] FOREIGN KEY ([IdExportacion]) REFERENCES [Exportaciones] ([IdExportacion]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE TABLE [ImportacionesDocumentos] (
        [IdDocumento] int NOT NULL IDENTITY,
        [IdImportacion] int NOT NULL,
        [NombreDocumento] nvarchar(200) NOT NULL,
        [TipoAgente] nvarchar(20) NOT NULL,
        [Completado] bit NOT NULL,
        CONSTRAINT [PK_ImportacionesDocumentos] PRIMARY KEY ([IdDocumento]),
        CONSTRAINT [FK_ImportacionesDocumentos_Importaciones_IdImportacion] FOREIGN KEY ([IdImportacion]) REFERENCES [Importaciones] ([IdImportacion]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE INDEX [IX_ExportacionesDocumentos_IdExportacion] ON [ExportacionesDocumentos] ([IdExportacion]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    CREATE INDEX [IX_ImportacionesDocumentos_IdImportacion] ON [ImportacionesDocumentos] ([IdImportacion]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260515185930_Initial'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260515185930_Initial', N'9.0.0');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [ExportacionesDocumentos] DROP CONSTRAINT [FK_ExportacionesDocumentos_Exportaciones_IdExportacion];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [ImportacionesDocumentos] DROP CONSTRAINT [FK_ImportacionesDocumentos_Importaciones_IdImportacion];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [OrdenesTrabajo] DROP CONSTRAINT [PK_OrdenesTrabajo];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [ImportacionesDocumentos] DROP CONSTRAINT [PK_ImportacionesDocumentos];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [ExportacionesDocumentos] DROP CONSTRAINT [PK_ExportacionesDocumentos];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [ControlVisitas] DROP CONSTRAINT [PK_ControlVisitas];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var0 sysname;
    SELECT @var0 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ImportacionesDocumentos]') AND [c].[name] = N'NombreDocumento');
    IF @var0 IS NOT NULL EXEC(N'ALTER TABLE [ImportacionesDocumentos] DROP CONSTRAINT [' + @var0 + '];');
    ALTER TABLE [ImportacionesDocumentos] DROP COLUMN [NombreDocumento];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var1 sysname;
    SELECT @var1 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ImportacionesDocumentos]') AND [c].[name] = N'TipoAgente');
    IF @var1 IS NOT NULL EXEC(N'ALTER TABLE [ImportacionesDocumentos] DROP CONSTRAINT [' + @var1 + '];');
    ALTER TABLE [ImportacionesDocumentos] DROP COLUMN [TipoAgente];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var2 sysname;
    SELECT @var2 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ExportacionesDocumentos]') AND [c].[name] = N'NombreDocumento');
    IF @var2 IS NOT NULL EXEC(N'ALTER TABLE [ExportacionesDocumentos] DROP CONSTRAINT [' + @var2 + '];');
    ALTER TABLE [ExportacionesDocumentos] DROP COLUMN [NombreDocumento];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var3 sysname;
    SELECT @var3 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[ExportacionesDocumentos]') AND [c].[name] = N'TipoAgente');
    IF @var3 IS NOT NULL EXEC(N'ALTER TABLE [ExportacionesDocumentos] DROP CONSTRAINT [' + @var3 + '];');
    ALTER TABLE [ExportacionesDocumentos] DROP COLUMN [TipoAgente];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[OrdenesTrabajo]', N'Ordenes_Trabajo', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[ImportacionesDocumentos]', N'Importaciones_Documentos', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[ExportacionesDocumentos]', N'Exportaciones_Documentos', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[ControlVisitas]', N'Control_Visitas', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones].[Referencia]', N'referencia', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones].[Observaciones]', N'observaciones', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones].[Fecha]', N'fecha', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones].[NombreCliente]', N'nombre_cliente', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones].[FechaCreacion]', N'fecha_creacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones].[IdImportacion]', N'id_importacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones].[Referencia]', N'referencia', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones].[Observaciones]', N'observaciones', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones].[Fecha]', N'fecha', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones].[NombreCliente]', N'nombre_cliente', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones].[FechaCreacion]', N'fecha_creacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones].[IdExportacion]', N'id_exportacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[Materiales]', N'materiales', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[Hora]', N'hora', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[Fecha]', N'fecha', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[Contacto]', N'contacto', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[Compania]', N'compania', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[TelefonoResidencia]', N'telefono_residencia', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[TelefonoEmpresa]', N'telefono_empresa', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[TelefonoCelular]', N'telefono_celular', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[NumeroOT]', N'numero_ot', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[NombreCliente]', N'nombre_cliente', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[HechoPor]', N'hecho_por', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[FechaServicio]', N'fecha_servicio', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[FechaCreacion]', N'fecha_creacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[FechaActualizacion]', N'fecha_actualizacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[FacturarA]', N'facturar_a', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[DireccionOrigen]', N'direccion_origen', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[DireccionDestino]', N'direccion_destino', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[DireccionCobro]', N'direccion_cobro', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[DetalleServicio]', N'detalle_servicio', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Ordenes_Trabajo].[IdOrden]', N'id_orden', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones_Documentos].[Completado]', N'completado', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones_Documentos].[IdImportacion]', N'id_importacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones_Documentos].[IdDocumento]', N'id_imp_doc', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Importaciones_Documentos].[IX_ImportacionesDocumentos_IdImportacion]', N'IX_Importaciones_Documentos_id_importacion', 'INDEX';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones_Documentos].[Completado]', N'completado', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones_Documentos].[IdExportacion]', N'id_exportacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones_Documentos].[IdDocumento]', N'id_exp_doc', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Exportaciones_Documentos].[IX_ExportacionesDocumentos_IdExportacion]', N'IX_Exportaciones_Documentos_id_exportacion', 'INDEX';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Origen]', N'origen', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Observaciones]', N'observaciones', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Hora]', N'hora', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Flete]', N'flete', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Empresa]', N'empresa', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Empaque]', N'empaque', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Destino]', N'destino', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[Corresponsal]', N'corresponsal', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[TramitesAduana]', N'tramites_aduana', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[TelefonoHabitacion]', N'telefono_habitacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[TelefonoCompania]', N'telefono_compania', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[TelefonoCelular]', N'telefono_celular', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[TarifaTotal]', N'tarifa_total', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[PuertaAPuerto]', N'puerta_a_puerto', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[PuertaAPuerta]', N'puerta_a_puerta', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[NombreCliente]', N'nombre_cliente', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[MudanzaLocal]', N'mudanza_local', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[HechoPor]', N'hecho_por', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[FechaVisita]', N'fecha_visita', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[FechaLlamada]', N'fecha_llamada', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[FechaCreacion]', N'fecha_creacion', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[DireccionOrigen]', N'direccion_origen', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[DireccionDestino]', N'direccion_destino', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[CompaniaMaritima]', N'compania_maritima', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC sp_rename N'[Control_Visitas].[IdVisita]', N'id_visita', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var4 sysname;
    SELECT @var4 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Importaciones]') AND [c].[name] = N'referencia');
    IF @var4 IS NOT NULL EXEC(N'ALTER TABLE [Importaciones] DROP CONSTRAINT [' + @var4 + '];');
    EXEC(N'UPDATE [Importaciones] SET [referencia] = N'''' WHERE [referencia] IS NULL');
    ALTER TABLE [Importaciones] ALTER COLUMN [referencia] nvarchar(100) NOT NULL;
    ALTER TABLE [Importaciones] ADD DEFAULT N'' FOR [referencia];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var5 sysname;
    SELECT @var5 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Importaciones]') AND [c].[name] = N'fecha');
    IF @var5 IS NOT NULL EXEC(N'ALTER TABLE [Importaciones] DROP CONSTRAINT [' + @var5 + '];');
    EXEC(N'UPDATE [Importaciones] SET [fecha] = ''0001-01-01T00:00:00.0000000'' WHERE [fecha] IS NULL');
    ALTER TABLE [Importaciones] ALTER COLUMN [fecha] datetime2 NOT NULL;
    ALTER TABLE [Importaciones] ADD DEFAULT '0001-01-01T00:00:00.0000000' FOR [fecha];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones] ADD [cajas] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones] ADD [fecha_actualizacion] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones] ADD [id_orden] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones] ADD [kilos] decimal(18,2) NOT NULL DEFAULT 0.0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones] ADD [pais] nvarchar(100) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var6 sysname;
    SELECT @var6 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Exportaciones]') AND [c].[name] = N'referencia');
    IF @var6 IS NOT NULL EXEC(N'ALTER TABLE [Exportaciones] DROP CONSTRAINT [' + @var6 + '];');
    EXEC(N'UPDATE [Exportaciones] SET [referencia] = N'''' WHERE [referencia] IS NULL');
    ALTER TABLE [Exportaciones] ALTER COLUMN [referencia] nvarchar(100) NOT NULL;
    ALTER TABLE [Exportaciones] ADD DEFAULT N'' FOR [referencia];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones] ADD [cajas] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones] ADD [fecha_actualizacion] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones] ADD [id_orden] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones] ADD [kilos] decimal(18,2) NOT NULL DEFAULT 0.0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    DECLARE @var7 sysname;
    SELECT @var7 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Ordenes_Trabajo]') AND [c].[name] = N'materiales');
    IF @var7 IS NOT NULL EXEC(N'ALTER TABLE [Ordenes_Trabajo] DROP CONSTRAINT [' + @var7 + '];');
    ALTER TABLE [Ordenes_Trabajo] ALTER COLUMN [materiales] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Ordenes_Trabajo] ADD [estado] nvarchar(20) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Ordenes_Trabajo] ADD [id_cliente] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD [fecha_completado] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD [id_tipo_documento] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD [observaciones] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD [tipo_checklist] nvarchar(20) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD [fecha_completado] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD [id_tipo_documento] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD [observaciones] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD [tipo_checklist] nvarchar(20) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Control_Visitas] ADD [fecha_actualizacion] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Ordenes_Trabajo] ADD CONSTRAINT [PK_Ordenes_Trabajo] PRIMARY KEY ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD CONSTRAINT [PK_Importaciones_Documentos] PRIMARY KEY ([id_imp_doc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD CONSTRAINT [PK_Exportaciones_Documentos] PRIMARY KEY ([id_exp_doc]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Control_Visitas] ADD CONSTRAINT [PK_Control_Visitas] PRIMARY KEY ([id_visita]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Catalogo_Documentos] (
        [id_tipo_documento] int NOT NULL IDENTITY,
        [nombre] nvarchar(150) NOT NULL,
        [aplica_exportacion] bit NOT NULL,
        [aplica_importacion] bit NOT NULL,
        [aplica_winmovers] bit NOT NULL,
        [aplica_otro_agente] bit NOT NULL,
        [orden_presentacion] int NOT NULL,
        [activo] bit NOT NULL,
        CONSTRAINT [PK_Catalogo_Documentos] PRIMARY KEY ([id_tipo_documento])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Clientes] (
        [id_cliente] int NOT NULL IDENTITY,
        [nombre_cliente] nvarchar(200) NOT NULL,
        [telefono_celular] nvarchar(20) NULL,
        [telefono_residencia] nvarchar(20) NULL,
        [telefono_empresa] nvarchar(20) NULL,
        [empresa] nvarchar(200) NULL,
        [contacto] nvarchar(200) NULL,
        [correo_electronico] nvarchar(200) NULL,
        [direccion] nvarchar(500) NOT NULL,
        [observaciones] nvarchar(max) NULL,
        [activo] bit NOT NULL,
        [fecha_registro] datetime2 NOT NULL,
        [fecha_creacion] datetime2 NOT NULL,
        [fecha_actualizacion] datetime2 NULL,
        CONSTRAINT [PK_Clientes] PRIMARY KEY ([id_cliente])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Exportaciones_Archivos] (
        [id_archivo] int NOT NULL IDENTITY,
        [id_exportacion] int NOT NULL,
        [nombre_original] nvarchar(max) NOT NULL,
        [nombre_guardado] nvarchar(max) NOT NULL,
        [tipo_mime] nvarchar(max) NOT NULL,
        [tamanio_bytes] bigint NOT NULL,
        [fecha_carga] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Exportaciones_Archivos] PRIMARY KEY ([id_archivo]),
        CONSTRAINT [FK_Exportaciones_Archivos_Exportaciones_id_exportacion] FOREIGN KEY ([id_exportacion]) REFERENCES [Exportaciones] ([id_exportacion]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Importaciones_Archivos] (
        [id_archivo] int NOT NULL IDENTITY,
        [id_importacion] int NOT NULL,
        [nombre_original] nvarchar(max) NOT NULL,
        [nombre_guardado] nvarchar(max) NOT NULL,
        [tipo_mime] nvarchar(max) NOT NULL,
        [tamanio_bytes] bigint NOT NULL,
        [fecha_carga] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Importaciones_Archivos] PRIMARY KEY ([id_archivo]),
        CONSTRAINT [FK_Importaciones_Archivos_Importaciones_id_importacion] FOREIGN KEY ([id_importacion]) REFERENCES [Importaciones] ([id_importacion]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [OrdenesTrabajo_Archivos] (
        [id_archivo] int NOT NULL IDENTITY,
        [id_orden] int NOT NULL,
        [nombre_original] nvarchar(max) NOT NULL,
        [nombre_guardado] nvarchar(max) NOT NULL,
        [tipo_mime] nvarchar(max) NOT NULL,
        [tamanio_bytes] bigint NOT NULL,
        [fecha_carga] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_OrdenesTrabajo_Archivos] PRIMARY KEY ([id_archivo]),
        CONSTRAINT [FK_OrdenesTrabajo_Archivos_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Roles] (
        [id_rol] int NOT NULL IDENTITY,
        [descripcion] nvarchar(250) NULL,
        [nombre] nvarchar(256) NULL,
        [nombre_normalizado] nvarchar(256) NULL,
        [ConcurrencyStamp] nvarchar(max) NULL,
        CONSTRAINT [PK_Roles] PRIMARY KEY ([id_rol])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Usuarios] (
        [id_usuario] int NOT NULL IDENTITY,
        [nombre_completo] nvarchar(200) NOT NULL,
        [activo] bit NOT NULL DEFAULT CAST(1 AS bit),
        [fecha_creacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [debe_cambiar_contrasena] bit NOT NULL DEFAULT CAST(0 AS bit),
        [nombre_usuario] nvarchar(256) NULL,
        [nombre_usuario_normalizado] nvarchar(256) NULL,
        [correo] nvarchar(256) NULL,
        [correo_normalizado] nvarchar(256) NULL,
        [correo_confirmado] bit NOT NULL,
        [contrasena_hash] nvarchar(max) NULL,
        [security_stamp] nvarchar(max) NULL,
        [concurrency_stamp] nvarchar(max) NULL,
        [telefono] nvarchar(max) NULL,
        [telefono_confirmado] bit NOT NULL,
        [doble_factor_habilitado] bit NOT NULL,
        [bloqueo_hasta] datetimeoffset NULL,
        [bloqueo_habilitado] bit NOT NULL,
        [intentos_fallidos] int NOT NULL,
        CONSTRAINT [PK_Usuarios] PRIMARY KEY ([id_usuario])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Roles_Claims] (
        [Id] int NOT NULL IDENTITY,
        [RoleId] int NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_Roles_Claims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Roles_Claims_Roles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [Roles] ([id_rol]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Accesos_Auditoria] (
        [id_auditoria] int NOT NULL IDENTITY,
        [id_usuario] int NULL,
        [correo_intentado] nvarchar(256) NOT NULL,
        [exitoso] bit NOT NULL,
        [motivo] nvarchar(200) NULL,
        [ip_address] nvarchar(45) NULL,
        [fecha] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Accesos_Auditoria] PRIMARY KEY ([id_auditoria]),
        CONSTRAINT [FK_Accesos_Auditoria_Usuarios_id_usuario] FOREIGN KEY ([id_usuario]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE SET NULL
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Clientes_Historial] (
        [id_historial] int NOT NULL IDENTITY,
        [id_cliente] int NOT NULL,
        [campo_modificado] nvarchar(100) NOT NULL,
        [valor_anterior] nvarchar(max) NULL,
        [valor_nuevo] nvarchar(max) NULL,
        [id_usuario] int NULL,
        [fecha_cambio] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Clientes_Historial] PRIMARY KEY ([id_historial]),
        CONSTRAINT [FK_Clientes_Historial_Clientes_id_cliente] FOREIGN KEY ([id_cliente]) REFERENCES [Clientes] ([id_cliente]) ON DELETE CASCADE,
        CONSTRAINT [FK_Clientes_Historial_Usuarios_id_usuario] FOREIGN KEY ([id_usuario]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE SET NULL
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Cotizaciones] (
        [id_cotizacion] int NOT NULL IDENTITY,
        [numero_cotizacion] nvarchar(20) NOT NULL,
        [fecha] datetime2 NOT NULL,
        [id_cliente] int NULL,
        [nombre_cliente] nvarchar(200) NOT NULL,
        [compania] nvarchar(200) NULL,
        [contacto] nvarchar(200) NULL,
        [correo_cliente] nvarchar(200) NULL,
        [telefono_celular] nvarchar(30) NULL,
        [tipo_servicio] nvarchar(50) NOT NULL,
        [origen] nvarchar(200) NULL,
        [destino] nvarchar(200) NULL,
        [volumen_m3] decimal(10,2) NULL,
        [tipo_contenedor] nvarchar(30) NULL,
        [compania_maritima] nvarchar(100) NULL,
        [corresponsal] nvarchar(100) NULL,
        [dias_empaque] int NULL,
        [dias_transito] int NULL,
        [dias_desalmacenaje] int NULL,
        [dias_frecuencia_salidas] int NULL,
        [costo_origen] decimal(18,2) NOT NULL,
        [costo_tramites_aduana] decimal(18,2) NOT NULL,
        [costo_flete] decimal(18,2) NOT NULL,
        [costo_destino] decimal(18,2) NOT NULL,
        [incluye_seguro] bit NOT NULL DEFAULT CAST(0 AS bit),
        [valor_declarado] decimal(18,2) NULL,
        [porcentaje_seguro] decimal(5,2) NOT NULL,
        [subtotal] decimal(18,2) NOT NULL,
        [monto_seguro] decimal(18,2) NOT NULL,
        [tarifa_total] decimal(18,2) NOT NULL,
        [moneda] nvarchar(3) NOT NULL,
        [vigencia_dias] int NOT NULL DEFAULT 60,
        [forma_pago] nvarchar(200) NULL,
        [exclusiones] nvarchar(max) NULL,
        [observaciones] nvarchar(max) NULL,
        [estado] nvarchar(20) NOT NULL,
        [fecha_envio] datetime2 NULL,
        [correo_envio] nvarchar(200) NULL,
        [id_orden_generada] int NULL,
        [hecho_por] nvarchar(100) NULL,
        [id_usuario] int NULL,
        [fecha_creacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [fecha_actualizacion] datetime2 NULL,
        CONSTRAINT [PK_Cotizaciones] PRIMARY KEY ([id_cotizacion]),
        CONSTRAINT [FK_Cotizaciones_Clientes_id_cliente] FOREIGN KEY ([id_cliente]) REFERENCES [Clientes] ([id_cliente]) ON DELETE NO ACTION,
        CONSTRAINT [FK_Cotizaciones_Ordenes_Trabajo_id_orden_generada] FOREIGN KEY ([id_orden_generada]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE NO ACTION,
        CONSTRAINT [FK_Cotizaciones_Usuarios_id_usuario] FOREIGN KEY ([id_usuario]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE SET NULL
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Ordenes_Trabajo_Historial] (
        [id_historial] int NOT NULL IDENTITY,
        [id_orden] int NOT NULL,
        [campo_modificado] nvarchar(max) NOT NULL,
        [valor_anterior] nvarchar(max) NULL,
        [valor_nuevo] nvarchar(max) NULL,
        [id_usuario] int NULL,
        [fecha_cambio] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Ordenes_Trabajo_Historial] PRIMARY KEY ([id_historial]),
        CONSTRAINT [FK_Ordenes_Trabajo_Historial_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE CASCADE,
        CONSTRAINT [FK_Ordenes_Trabajo_Historial_Usuarios_id_usuario] FOREIGN KEY ([id_usuario]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE SET NULL
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Ordenes_Trabajo_Notas] (
        [id_nota] int NOT NULL IDENTITY,
        [id_orden] int NOT NULL,
        [contenido] nvarchar(max) NOT NULL,
        [id_usuario] int NULL,
        [fecha_creacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [fecha_actualizacion] datetime2 NULL,
        CONSTRAINT [PK_Ordenes_Trabajo_Notas] PRIMARY KEY ([id_nota]),
        CONSTRAINT [FK_Ordenes_Trabajo_Notas_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE CASCADE,
        CONSTRAINT [FK_Ordenes_Trabajo_Notas_Usuarios_id_usuario] FOREIGN KEY ([id_usuario]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE SET NULL
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Roles_Auditoria] (
        [id_auditoria] int NOT NULL IDENTITY,
        [accion] nvarchar(50) NOT NULL,
        [nombre_rol] nvarchar(256) NOT NULL,
        [id_usuario_afectado] int NULL,
        [id_usuario_responsable] int NULL,
        [detalle] nvarchar(max) NULL,
        [fecha] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_Roles_Auditoria] PRIMARY KEY ([id_auditoria]),
        CONSTRAINT [FK_Roles_Auditoria_Usuarios_id_usuario_afectado] FOREIGN KEY ([id_usuario_afectado]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE SET NULL,
        CONSTRAINT [FK_Roles_Auditoria_Usuarios_id_usuario_responsable] FOREIGN KEY ([id_usuario_responsable]) REFERENCES [Usuarios] ([id_usuario])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Usuarios_Claims] (
        [Id] int NOT NULL IDENTITY,
        [UserId] int NOT NULL,
        [ClaimType] nvarchar(max) NULL,
        [ClaimValue] nvarchar(max) NULL,
        CONSTRAINT [PK_Usuarios_Claims] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Usuarios_Claims_Usuarios_UserId] FOREIGN KEY ([UserId]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Usuarios_Logins] (
        [LoginProvider] nvarchar(450) NOT NULL,
        [ProviderKey] nvarchar(450) NOT NULL,
        [ProviderDisplayName] nvarchar(max) NULL,
        [UserId] int NOT NULL,
        CONSTRAINT [PK_Usuarios_Logins] PRIMARY KEY ([LoginProvider], [ProviderKey]),
        CONSTRAINT [FK_Usuarios_Logins_Usuarios_UserId] FOREIGN KEY ([UserId]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Usuarios_Roles] (
        [UserId] int NOT NULL,
        [RoleId] int NOT NULL,
        CONSTRAINT [PK_Usuarios_Roles] PRIMARY KEY ([UserId], [RoleId]),
        CONSTRAINT [FK_Usuarios_Roles_Roles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [Roles] ([id_rol]) ON DELETE CASCADE,
        CONSTRAINT [FK_Usuarios_Roles_Usuarios_UserId] FOREIGN KEY ([UserId]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE TABLE [Usuarios_Tokens] (
        [UserId] int NOT NULL,
        [LoginProvider] nvarchar(450) NOT NULL,
        [Name] nvarchar(450) NOT NULL,
        [Value] nvarchar(max) NULL,
        CONSTRAINT [PK_Usuarios_Tokens] PRIMARY KEY ([UserId], [LoginProvider], [Name]),
        CONSTRAINT [FK_Usuarios_Tokens_Usuarios_UserId] FOREIGN KEY ([UserId]) REFERENCES [Usuarios] ([id_usuario]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Importaciones_id_orden] ON [Importaciones] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Exportaciones_id_orden] ON [Exportaciones] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Ordenes_Trabajo_id_cliente] ON [Ordenes_Trabajo] ([id_cliente]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Importaciones_Documentos_id_tipo_documento] ON [Importaciones_Documentos] ([id_tipo_documento]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Exportaciones_Documentos_id_tipo_documento] ON [Exportaciones_Documentos] ([id_tipo_documento]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Accesos_Auditoria_id_usuario] ON [Accesos_Auditoria] ([id_usuario]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Clientes_Historial_id_cliente] ON [Clientes_Historial] ([id_cliente]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Clientes_Historial_id_usuario] ON [Clientes_Historial] ([id_usuario]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Cotizaciones_id_cliente] ON [Cotizaciones] ([id_cliente]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Cotizaciones_id_orden_generada] ON [Cotizaciones] ([id_orden_generada]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Cotizaciones_id_usuario] ON [Cotizaciones] ([id_usuario]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE UNIQUE INDEX [IX_Cotizaciones_numero_cotizacion] ON [Cotizaciones] ([numero_cotizacion]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Exportaciones_Archivos_id_exportacion] ON [Exportaciones_Archivos] ([id_exportacion]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Importaciones_Archivos_id_importacion] ON [Importaciones_Archivos] ([id_importacion]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Ordenes_Trabajo_Historial_id_orden] ON [Ordenes_Trabajo_Historial] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Ordenes_Trabajo_Historial_id_usuario] ON [Ordenes_Trabajo_Historial] ([id_usuario]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Ordenes_Trabajo_Notas_id_orden] ON [Ordenes_Trabajo_Notas] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Ordenes_Trabajo_Notas_id_usuario] ON [Ordenes_Trabajo_Notas] ([id_usuario]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_OrdenesTrabajo_Archivos_id_orden] ON [OrdenesTrabajo_Archivos] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [RoleNameIndex] ON [Roles] ([nombre_normalizado]) WHERE [nombre_normalizado] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Roles_Auditoria_id_usuario_afectado] ON [Roles_Auditoria] ([id_usuario_afectado]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Roles_Auditoria_id_usuario_responsable] ON [Roles_Auditoria] ([id_usuario_responsable]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Roles_Claims_RoleId] ON [Roles_Claims] ([RoleId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [EmailIndex] ON [Usuarios] ([correo_normalizado]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UserNameIndex] ON [Usuarios] ([nombre_usuario_normalizado]) WHERE [nombre_usuario_normalizado] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Usuarios_Claims_UserId] ON [Usuarios_Claims] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Usuarios_Logins_UserId] ON [Usuarios_Logins] ([UserId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    CREATE INDEX [IX_Usuarios_Roles_RoleId] ON [Usuarios_Roles] ([RoleId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones] ADD CONSTRAINT [FK_Exportaciones_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD CONSTRAINT [FK_Exportaciones_Documentos_Catalogo_Documentos_id_tipo_documento] FOREIGN KEY ([id_tipo_documento]) REFERENCES [Catalogo_Documentos] ([id_tipo_documento]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Exportaciones_Documentos] ADD CONSTRAINT [FK_Exportaciones_Documentos_Exportaciones_id_exportacion] FOREIGN KEY ([id_exportacion]) REFERENCES [Exportaciones] ([id_exportacion]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones] ADD CONSTRAINT [FK_Importaciones_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD CONSTRAINT [FK_Importaciones_Documentos_Catalogo_Documentos_id_tipo_documento] FOREIGN KEY ([id_tipo_documento]) REFERENCES [Catalogo_Documentos] ([id_tipo_documento]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Importaciones_Documentos] ADD CONSTRAINT [FK_Importaciones_Documentos_Importaciones_id_importacion] FOREIGN KEY ([id_importacion]) REFERENCES [Importaciones] ([id_importacion]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    ALTER TABLE [Ordenes_Trabajo] ADD CONSTRAINT [FK_Ordenes_Trabajo_Clientes_id_cliente] FOREIGN KEY ([id_cliente]) REFERENCES [Clientes] ([id_cliente]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715175341_AgregarModuloCotizaciones'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260715175341_AgregarModuloCotizaciones', N'9.0.0');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    ALTER TABLE [Usuarios] ADD [clave_autenticador] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    CREATE TABLE [Inventario] (
        [id_material] int NOT NULL IDENTITY,
        [nombre_material] nvarchar(100) NOT NULL,
        [descripcion] nvarchar(250) NULL,
        [categoria] nvarchar(50) NOT NULL,
        [unidad] nvarchar(30) NOT NULL,
        [existencias] int NOT NULL,
        [stock_minimo] int NOT NULL DEFAULT 0,
        [fecha_creacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [fecha_actualizacion] datetime2 NULL,
        CONSTRAINT [PK_Inventario] PRIMARY KEY ([id_material])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    CREATE TABLE [OrdenTrabajoMaterial] (
        [id_orden_material] int NOT NULL IDENTITY,
        [id_orden] int NOT NULL,
        [id_material] int NOT NULL,
        [cantidad] int NOT NULL,
        [fecha_asignacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_OrdenTrabajoMaterial] PRIMARY KEY ([id_orden_material]),
        CONSTRAINT [FK_OrdenTrabajoMaterial_Inventario_id_material] FOREIGN KEY ([id_material]) REFERENCES [Inventario] ([id_material]) ON DELETE CASCADE,
        CONSTRAINT [FK_OrdenTrabajoMaterial_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    CREATE INDEX [IX_OrdenTrabajoMaterial_id_material] ON [OrdenTrabajoMaterial] ([id_material]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    CREATE INDEX [IX_OrdenTrabajoMaterial_id_orden] ON [OrdenTrabajoMaterial] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    ALTER TABLE Inventario ADD CONSTRAINT CK_Inventario_Existencias CHECK (existencias >= 0);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    ALTER TABLE OrdenTrabajoMaterial ADD CONSTRAINT CK_OrdenTrabajoMaterial_Cantidad CHECK (cantidad > 0);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805164807_Agregar2FAEInventario'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260805164807_Agregar2FAEInventario', N'9.0.0');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805184244_AgregarBienesMudanza'
)
BEGIN
    CREATE TABLE [BienesMudanza] (
        [id_bien] int NOT NULL IDENTITY,
        [id_orden] int NOT NULL,
        [nombre_bien] nvarchar(150) NOT NULL,
        [descripcion] nvarchar(250) NULL,
        [cantidad] int NOT NULL,
        [condicion] nvarchar(50) NOT NULL,
        [observaciones] nvarchar(500) NULL,
        [fecha_registro] datetime2 NOT NULL DEFAULT (GETDATE()),
        CONSTRAINT [PK_BienesMudanza] PRIMARY KEY ([id_bien]),
        CONSTRAINT [FK_BienesMudanza_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805184244_AgregarBienesMudanza'
)
BEGIN
    CREATE UNIQUE INDEX [UX_BienesMudanza_Orden_Nombre] ON [BienesMudanza] ([id_orden], [nombre_bien]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805184244_AgregarBienesMudanza'
)
BEGIN
    ALTER TABLE BienesMudanza ADD CONSTRAINT CK_BienesMudanza_Cantidad CHECK (cantidad > 0);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805184244_AgregarBienesMudanza'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260805184244_AgregarBienesMudanza', N'9.0.0');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    CREATE TABLE [ListasEmbalaje] (
        [id_lista] int NOT NULL IDENTITY,
        [id_orden] int NOT NULL,
        [numero_lista] nvarchar(30) NOT NULL,
        [responsable] nvarchar(150) NOT NULL,
        [observaciones] nvarchar(500) NULL,
        [estado] nvarchar(20) NOT NULL,
        [fecha_generacion] datetime2 NOT NULL DEFAULT (GETDATE()),
        [fecha_actualizacion] datetime2 NULL,
        CONSTRAINT [PK_ListasEmbalaje] PRIMARY KEY ([id_lista]),
        CONSTRAINT [FK_ListasEmbalaje_Ordenes_Trabajo_id_orden] FOREIGN KEY ([id_orden]) REFERENCES [Ordenes_Trabajo] ([id_orden]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    CREATE TABLE [ListasEmbalajeDetalle] (
        [id_detalle] int NOT NULL IDENTITY,
        [id_lista] int NOT NULL,
        [id_bien] int NOT NULL,
        [cantidad] int NOT NULL,
        CONSTRAINT [PK_ListasEmbalajeDetalle] PRIMARY KEY ([id_detalle]),
        CONSTRAINT [FK_ListasEmbalajeDetalle_BienesMudanza_id_bien] FOREIGN KEY ([id_bien]) REFERENCES [BienesMudanza] ([id_bien]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ListasEmbalajeDetalle_ListasEmbalaje_id_lista] FOREIGN KEY ([id_lista]) REFERENCES [ListasEmbalaje] ([id_lista]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    CREATE UNIQUE INDEX [UX_ListasEmbalaje_Orden] ON [ListasEmbalaje] ([id_orden]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    CREATE INDEX [IX_ListasEmbalajeDetalle_id_bien] ON [ListasEmbalajeDetalle] ([id_bien]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    CREATE UNIQUE INDEX [UX_ListasEmbalajeDetalle_Lista_Bien] ON [ListasEmbalajeDetalle] ([id_lista], [id_bien]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    ALTER TABLE ListasEmbalajeDetalle ADD CONSTRAINT CK_ListasEmbalajeDetalle_Cantidad CHECK (cantidad > 0);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260805194549_AgregarListasEmbalaje'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260805194549_AgregarListasEmbalaje', N'9.0.0');
END;

COMMIT;
GO

-- =====================================================================
-- 2b. AJUSTES AL ESQUEMA
--     Los procedimientos sp_Importacion_Insertar y sp_Exportacion_Insertar
--     crean las filas del checklist sin indicar "completado". EF genera esa
--     columna como bit NOT NULL sin valor por defecto, así que sin este
--     ajuste registrar una importación o exportación falla.
-- =====================================================================
IF NOT EXISTS (SELECT 1 FROM sys.default_constraints dc
               JOIN sys.columns c ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
               WHERE dc.parent_object_id = OBJECT_ID(N'Importaciones_Documentos') AND c.name = N'completado')
    ALTER TABLE Importaciones_Documentos ADD CONSTRAINT DF_Importaciones_Documentos_completado DEFAULT 0 FOR completado;
GO

IF NOT EXISTS (SELECT 1 FROM sys.default_constraints dc
               JOIN sys.columns c ON c.object_id = dc.parent_object_id AND c.column_id = dc.parent_column_id
               WHERE dc.parent_object_id = OBJECT_ID(N'Exportaciones_Documentos') AND c.name = N'completado')
    ALTER TABLE Exportaciones_Documentos ADD CONSTRAINT DF_Exportaciones_Documentos_completado DEFAULT 0 FOR completado;
GO

-- =====================================================================
-- 3. SEEDS  (no forman parte de las migraciones EF; se mantienen a mano)
--    Cada seed comprueba si el dato ya existe, así que se puede repetir.
-- =====================================================================

-- Roles iniciales de Identity
IF NOT EXISTS (SELECT 1 FROM Roles WHERE nombre_normalizado = N'ADMINISTRADOR')
    INSERT INTO Roles (nombre, nombre_normalizado, descripcion, ConcurrencyStamp)
    VALUES (N'Administrador', N'ADMINISTRADOR', N'Acceso total al sistema', NEWID());

IF NOT EXISTS (SELECT 1 FROM Roles WHERE nombre_normalizado = N'EMPLEADO')
    INSERT INTO Roles (nombre, nombre_normalizado, descripcion, ConcurrencyStamp)
    VALUES (N'Empleado', N'EMPLEADO', N'Acceso operativo a órdenes, clientes e importaciones/exportaciones', NEWID());

IF NOT EXISTS (SELECT 1 FROM Roles WHERE nombre_normalizado = N'SINROL')
    INSERT INTO Roles (nombre, nombre_normalizado, descripcion, ConcurrencyStamp)
    VALUES (N'SinRol', N'SINROL', N'Rol temporal para usuarios sin un rol asignado (por eliminación de su rol anterior)', NEWID());
GO

-- Catálogo de documentos de los checklists. Se incluye 'activo' de forma
-- explícita: el esquema generado por EF no define un DEFAULT para esa columna.
INSERT INTO Catalogo_Documentos (nombre, aplica_exportacion, aplica_importacion, aplica_winmovers, aplica_otro_agente, orden_presentacion, activo)
SELECT v.nombre, v.aplica_exportacion, v.aplica_importacion, v.aplica_winmovers, v.aplica_otro_agente, v.orden_presentacion, v.activo
FROM (VALUES
    (N'Reporte de Visita Previa',            1, 0, 1, 1, 1,  1),
    (N'Cotización',                          1, 1, 1, 0, 2,  1),
    (N'Lista de inventario para el seguro',  1, 1, 1, 1, 3,  1),
    (N'Cotización con firma de aceptación',  1, 1, 1, 0, 4,  1),
    (N'Hoja de Trabajo',                     1, 1, 1, 1, 5,  1),
    (N'Pre-Aviso al agente de destino',      1, 0, 1, 1, 6,  1),
    (N'Instrucciones del Embarque',          1, 1, 1, 1, 7,  1),
    (N'Carte de porte, AWA o B-L',           1, 1, 1, 1, 8,  1),
    (N'Certificado del seguro',              1, 1, 1, 1, 9,  1),
    (N'Lista de empaque firmada',            1, 1, 1, 1, 10, 1),
    (N'Factura',                             1, 1, 1, 1, 11, 1),
    (N'Confirmación de Entrega',             1, 1, 1, 1, 12, 1)
) AS v(nombre, aplica_exportacion, aplica_importacion, aplica_winmovers, aplica_otro_agente, orden_presentacion, activo)
WHERE NOT EXISTS (SELECT 1 FROM Catalogo_Documentos c WHERE c.nombre = v.nombre);
GO

-- =====================================================================
-- 4. PROCEDIMIENTOS ALMACENADOS, VISTA E ÍNDICES
-- (no forman parte de las migraciones EF; se mantienen a mano)
-- =====================================================================
-- Procedimientos almacenados para subir archivos a importaciones
-- Insertar archivo
CREATE OR ALTER PROCEDURE sp_ImportacionArchivo_Insertar
    @id_importacion     INT,
    @nombre_original    NVARCHAR(255),
    @nombre_guardado    NVARCHAR(255),
    @tipo_mime          NVARCHAR(100),
    @tamanio_bytes      BIGINT
AS
BEGIN
    INSERT INTO Importaciones_Archivos 
        (id_importacion, nombre_original, nombre_guardado, tipo_mime, tamanio_bytes)
    VALUES 
        (@id_importacion, @nombre_original, @nombre_guardado, @tipo_mime, @tamanio_bytes);

    SELECT SCOPE_IDENTITY() AS id_archivo;
END
GO

-- Obtener archivos por importación
CREATE OR ALTER PROCEDURE sp_ImportacionArchivo_ObtenerPorImportacion
    @id_importacion INT
AS
BEGIN
    SELECT id_archivo, id_importacion, nombre_original, nombre_guardado,
           tipo_mime, tamanio_bytes, fecha_carga
    FROM Importaciones_Archivos
    WHERE id_importacion = @id_importacion
    ORDER BY fecha_carga DESC;
END
GO

-- Obtener un archivo por ID (para descarga)
CREATE OR ALTER PROCEDURE sp_ImportacionArchivo_ObtenerPorId
    @id_archivo INT
AS
BEGIN
    SELECT id_archivo, id_importacion, nombre_original, nombre_guardado,
           tipo_mime, tamanio_bytes, fecha_carga
    FROM Importaciones_Archivos
    WHERE id_archivo = @id_archivo;
END
GO

-- Eliminar archivo
CREATE OR ALTER PROCEDURE sp_ImportacionArchivo_Eliminar
    @id_archivo INT
AS
BEGIN
    SELECT nombre_guardado FROM Importaciones_Archivos WHERE id_archivo = @id_archivo;
    DELETE FROM Importaciones_Archivos WHERE id_archivo = @id_archivo;
END
GO

-- Procedimientos almacenados para subir archivos a exportaciones
CREATE OR ALTER PROCEDURE sp_ExportacionArchivo_Insertar
    @id_exportacion INT, @nombre_original NVARCHAR(255),
    @nombre_guardado NVARCHAR(255), @tipo_mime NVARCHAR(100), @tamanio_bytes BIGINT
AS
BEGIN
    INSERT INTO Exportaciones_Archivos
        (id_exportacion, nombre_original, nombre_guardado, tipo_mime, tamanio_bytes)
    VALUES (@id_exportacion, @nombre_original, @nombre_guardado, @tipo_mime, @tamanio_bytes);
    SELECT SCOPE_IDENTITY() AS id_archivo;
END
GO

CREATE OR ALTER PROCEDURE sp_ExportacionArchivo_Eliminar
    @id_archivo INT
AS
BEGIN
    SELECT nombre_guardado FROM Exportaciones_Archivos WHERE id_archivo = @id_archivo;
    DELETE FROM Exportaciones_Archivos WHERE id_archivo = @id_archivo;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_Insertar
    @numero_ot              NVARCHAR(20),
    @fecha_servicio         DATE = NULL,
    @fecha                  DATE = NULL,
    @hora                   NVARCHAR(10) = NULL,
    @nombre_cliente         NVARCHAR(150),
    @telefono_celular       NVARCHAR(30) = NULL,
    @telefono_residencia    NVARCHAR(30) = NULL,
    @compania               NVARCHAR(150) = NULL,
    @telefono_empresa       NVARCHAR(30) = NULL,
    @contacto               NVARCHAR(150) = NULL,
    @direccion_origen       NVARCHAR(500) = NULL,
    @direccion_destino      NVARCHAR(500) = NULL,
    @detalle_servicio       NVARCHAR(MAX) = NULL,
    @materiales             NVARCHAR(MAX) = NULL,
    @facturar_a             NVARCHAR(150) = NULL,
    @direccion_cobro        NVARCHAR(500) = NULL,
    @hecho_por              NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Ordenes_Trabajo (numero_ot, fecha_servicio, fecha, hora, nombre_cliente,
        telefono_celular, telefono_residencia, compania, telefono_empresa, contacto,
        direccion_origen, direccion_destino, detalle_servicio, materiales,
        facturar_a, direccion_cobro, hecho_por)
    VALUES (@numero_ot, @fecha_servicio, @fecha, @hora, @nombre_cliente,
        @telefono_celular, @telefono_residencia, @compania, @telefono_empresa, @contacto,
        @direccion_origen, @direccion_destino, @detalle_servicio, @materiales,
        @facturar_a, @direccion_cobro, @hecho_por);

    SELECT SCOPE_IDENTITY() AS id_orden;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_Actualizar
    @id_orden               INT,
    @numero_ot              NVARCHAR(20),
    @fecha_servicio         DATE = NULL,
    @fecha                  DATE = NULL,
    @hora                   NVARCHAR(10) = NULL,
    @nombre_cliente         NVARCHAR(150),
    @telefono_celular       NVARCHAR(30) = NULL,
    @telefono_residencia    NVARCHAR(30) = NULL,
    @compania               NVARCHAR(150) = NULL,
    @telefono_empresa       NVARCHAR(30) = NULL,
    @contacto               NVARCHAR(150) = NULL,
    @direccion_origen       NVARCHAR(500) = NULL,
    @direccion_destino      NVARCHAR(500) = NULL,
    @detalle_servicio       NVARCHAR(MAX) = NULL,
    @materiales             NVARCHAR(MAX) = NULL,
    @facturar_a             NVARCHAR(150) = NULL,
    @direccion_cobro        NVARCHAR(500) = NULL,
    @hecho_por              NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Ordenes_Trabajo SET
        numero_ot = @numero_ot,
        fecha_servicio = @fecha_servicio,
        fecha = @fecha,
        hora = @hora,
        nombre_cliente = @nombre_cliente,
        telefono_celular = @telefono_celular,
        telefono_residencia = @telefono_residencia,
        compania = @compania,
        telefono_empresa = @telefono_empresa,
        contacto = @contacto,
        direccion_origen = @direccion_origen,
        direccion_destino = @direccion_destino,
        detalle_servicio = @detalle_servicio,
        materiales = @materiales,
        facturar_a = @facturar_a,
        direccion_cobro = @direccion_cobro,
        hecho_por = @hecho_por,
        fecha_actualizacion = GETDATE()
    WHERE id_orden = @id_orden;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_ObtenerTodos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Ordenes_Trabajo ORDER BY fecha_creacion DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_ObtenerPorId
    @id_orden INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Ordenes_Trabajo WHERE id_orden = @id_orden;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_Eliminar
    @id_orden INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Ordenes_Trabajo WHERE id_orden = @id_orden;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_Conteo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS total FROM Ordenes_Trabajo;
END
GO

-- Procedimientos almacenados para el historial
CREATE OR ALTER PROCEDURE sp_OrdenHistorial_Insertar
    @id_orden          INT,
    @campo_modificado  NVARCHAR(50),
    @valor_anterior    NVARCHAR(100) = NULL,
    @valor_nuevo       NVARCHAR(100) = NULL,
    @id_usuario        INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Ordenes_Trabajo_Historial
        (id_orden, campo_modificado, valor_anterior, valor_nuevo, id_usuario)
    VALUES
        (@id_orden, @campo_modificado, @valor_anterior, @valor_nuevo, @id_usuario);
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenHistorial_ObtenerPorOrden
    @id_orden INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Ordenes_Trabajo_Historial
    WHERE id_orden = @id_orden
    ORDER BY fecha_cambio DESC;
END
GO

-- Procedimientos almacenados para validar conflicto de fecha/hora
CREATE OR ALTER PROCEDURE sp_OrdenTrabajo_ValidarConflicto
    @id_orden        INT,           -- la orden actual (para excluirla)
    @fecha_servicio  DATE,
    @hora            NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT id_orden, numero_ot, nombre_cliente
    FROM Ordenes_Trabajo
    WHERE fecha_servicio = @fecha_servicio
      AND hora = @hora
      AND id_orden <> @id_orden;
END
GO

-- Procedimientos almacenados para las notas
CREATE OR ALTER PROCEDURE sp_OrdenNota_Insertar
    @id_orden    INT,
    @contenido   NVARCHAR(MAX),
    @id_usuario  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Ordenes_Trabajo_Notas (id_orden, contenido, id_usuario)
    VALUES (@id_orden, @contenido, @id_usuario);

    SELECT SCOPE_IDENTITY() AS id_nota;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenNota_Actualizar
    @id_nota     INT,
    @contenido   NVARCHAR(MAX),
    @id_usuario  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Ordenes_Trabajo_Notas SET
        contenido = @contenido,
        id_usuario = @id_usuario,
        fecha_actualizacion = GETDATE()
    WHERE id_nota = @id_nota;
END
GO

CREATE OR ALTER PROCEDURE sp_OrdenNota_ObtenerPorOrden
    @id_orden INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Ordenes_Trabajo_Notas
    WHERE id_orden = @id_orden
    ORDER BY fecha_creacion DESC;
END
GO

-- ═══════════════════════════════════════════════════════════════
-- CRUD: Control_Visitas (ControlVisitas.model.js)
-- ═══════════════════════════════════════════════════════════════

CREATE OR ALTER PROCEDURE sp_ControlVisita_Insertar
    @fecha_llamada          DATE = NULL,
    @fecha_visita           DATE = NULL,
    @hora                   NVARCHAR(10) = NULL,
    @nombre_cliente         NVARCHAR(150),
    @telefono_habitacion    NVARCHAR(30) = NULL,
    @telefono_celular       NVARCHAR(30) = NULL,
    @empresa                NVARCHAR(150) = NULL,
    @telefono_compania      NVARCHAR(30) = NULL,
    @direccion_origen       NVARCHAR(500) = NULL,
    @direccion_destino      NVARCHAR(500) = NULL,
    @observaciones          NVARCHAR(MAX) = NULL,
    @puerta_a_puerta        BIT = 0,
    @puerta_a_puerto        BIT = 0,
    @empaque                BIT = 0,
    @mudanza_local          BIT = 0,
    @origen                 NVARCHAR(150) = NULL,
    @tramites_aduana        NVARCHAR(100) = NULL,
    @flete                  NVARCHAR(100) = NULL,
    @destino                NVARCHAR(150) = NULL,
    @tarifa_total           NVARCHAR(100) = NULL,
    @compania_maritima      NVARCHAR(100) = NULL,
    @corresponsal           NVARCHAR(100) = NULL,
    @hecho_por              NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Control_Visitas (fecha_llamada, fecha_visita, hora, nombre_cliente,
        telefono_habitacion, telefono_celular, empresa, telefono_compania,
        direccion_origen, direccion_destino, observaciones,
        puerta_a_puerta, puerta_a_puerto, empaque, mudanza_local,
        origen, tramites_aduana, flete, destino, tarifa_total,
        compania_maritima, corresponsal, hecho_por)
    VALUES (@fecha_llamada, @fecha_visita, @hora, @nombre_cliente,
        @telefono_habitacion, @telefono_celular, @empresa, @telefono_compania,
        @direccion_origen, @direccion_destino, @observaciones,
        @puerta_a_puerta, @puerta_a_puerto, @empaque, @mudanza_local,
        @origen, @tramites_aduana, @flete, @destino, @tarifa_total,
        @compania_maritima, @corresponsal, @hecho_por);

    SELECT SCOPE_IDENTITY() AS id_visita;
END
GO

CREATE OR ALTER PROCEDURE sp_ControlVisita_Actualizar
    @id_visita              INT,
    @fecha_llamada          DATE = NULL,
    @fecha_visita           DATE = NULL,
    @hora                   NVARCHAR(10) = NULL,
    @nombre_cliente         NVARCHAR(150),
    @telefono_habitacion    NVARCHAR(30) = NULL,
    @telefono_celular       NVARCHAR(30) = NULL,
    @empresa                NVARCHAR(150) = NULL,
    @telefono_compania      NVARCHAR(30) = NULL,
    @direccion_origen       NVARCHAR(500) = NULL,
    @direccion_destino      NVARCHAR(500) = NULL,
    @observaciones          NVARCHAR(MAX) = NULL,
    @puerta_a_puerta        BIT = 0,
    @puerta_a_puerto        BIT = 0,
    @empaque                BIT = 0,
    @mudanza_local          BIT = 0,
    @origen                 NVARCHAR(150) = NULL,
    @tramites_aduana        NVARCHAR(100) = NULL,
    @flete                  NVARCHAR(100) = NULL,
    @destino                NVARCHAR(150) = NULL,
    @tarifa_total           NVARCHAR(100) = NULL,
    @compania_maritima      NVARCHAR(100) = NULL,
    @corresponsal           NVARCHAR(100) = NULL,
    @hecho_por              NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Control_Visitas SET
        fecha_llamada = @fecha_llamada,
        fecha_visita = @fecha_visita,
        hora = @hora,
        nombre_cliente = @nombre_cliente,
        telefono_habitacion = @telefono_habitacion,
        telefono_celular = @telefono_celular,
        empresa = @empresa,
        telefono_compania = @telefono_compania,
        direccion_origen = @direccion_origen,
        direccion_destino = @direccion_destino,
        observaciones = @observaciones,
        puerta_a_puerta = @puerta_a_puerta,
        puerta_a_puerto = @puerta_a_puerto,
        empaque = @empaque,
        mudanza_local = @mudanza_local,
        origen = @origen,
        tramites_aduana = @tramites_aduana,
        flete = @flete,
        destino = @destino,
        tarifa_total = @tarifa_total,
        compania_maritima = @compania_maritima,
        corresponsal = @corresponsal,
        hecho_por = @hecho_por,
        fecha_actualizacion = GETDATE()
    WHERE id_visita = @id_visita;
END
GO

CREATE OR ALTER PROCEDURE sp_ControlVisita_ObtenerTodos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Control_Visitas ORDER BY fecha_creacion DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_ControlVisita_ObtenerPorId
    @id_visita INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Control_Visitas WHERE id_visita = @id_visita;
END
GO

CREATE OR ALTER PROCEDURE sp_ControlVisita_Eliminar
    @id_visita INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Control_Visitas WHERE id_visita = @id_visita;
END
GO

CREATE OR ALTER PROCEDURE sp_ControlVisita_Conteo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS total FROM Control_Visitas;
END
GO


-- ═══════════════════════════════════════════════════════════════
-- CRUD: Exportaciones (Exportacion.model.js)
-- ═══════════════════════════════════════════════════════════════

CREATE OR ALTER PROCEDURE sp_Exportacion_Insertar
    @nombre_cliente     NVARCHAR(150),
    @cajas              INT,
    @kilos              DECIMAL(18,2),
    @referencia         NVARCHAR(50) = NULL,
    @fecha              DATE = NULL,
    @observaciones      NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Exportaciones
    (
        nombre_cliente,
        cajas,
        kilos,
        referencia,
        fecha,
        observaciones,
        fecha_creacion
    )
    VALUES
    (
        @nombre_cliente,
        @cajas,
        @kilos,
        @referencia,
        @fecha,
        @observaciones,
        GETDATE()
    );

    DECLARE @id_exportacion INT = SCOPE_IDENTITY();

    INSERT INTO Exportaciones_Documentos
        (id_exportacion, id_tipo_documento, tipo_checklist)
    SELECT @id_exportacion, id_tipo_documento, 'WinMovers'
    FROM Catalogo_Documentos
    WHERE aplica_exportacion = 1
      AND aplica_winmovers = 1
      AND activo = 1;

    INSERT INTO Exportaciones_Documentos
        (id_exportacion, id_tipo_documento, tipo_checklist)
    SELECT @id_exportacion, id_tipo_documento, 'OtroAgente'
    FROM Catalogo_Documentos
    WHERE aplica_exportacion = 1
      AND aplica_otro_agente = 1
      AND activo = 1;
END
GO

CREATE OR ALTER PROCEDURE sp_Exportacion_Actualizar
    @id_exportacion     INT,
    @nombre_cliente     NVARCHAR(150),
    @referencia         NVARCHAR(50) = NULL,
    @fecha              DATE = NULL,
    @observaciones      NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Exportaciones SET
        nombre_cliente = @nombre_cliente,
        referencia = @referencia,
        fecha = @fecha,
        observaciones = @observaciones,
        fecha_actualizacion = GETDATE()
    WHERE id_exportacion = @id_exportacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Exportacion_ObtenerTodos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Exportaciones ORDER BY fecha_creacion DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_Exportacion_ObtenerPorId
    @id_exportacion INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Datos generales
    SELECT * FROM Exportaciones WHERE id_exportacion = @id_exportacion;
    -- Checklist de documentos con nombre del documento
    SELECT ed.id_exp_doc, ed.tipo_checklist, cd.nombre AS nombre_documento,
           ed.completado, ed.fecha_completado, ed.observaciones
    FROM Exportaciones_Documentos ed
    INNER JOIN Catalogo_Documentos cd ON ed.id_tipo_documento = cd.id_tipo_documento
    WHERE ed.id_exportacion = @id_exportacion
    ORDER BY ed.tipo_checklist, cd.orden_presentacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Exportacion_Eliminar
    @id_exportacion INT
AS
BEGIN
    SET NOCOUNT ON;
    -- CASCADE elimina los documentos automáticamente
    DELETE FROM Exportaciones WHERE id_exportacion = @id_exportacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Exportacion_Conteo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS total FROM Exportaciones;
END
GO

-- Marcar/desmarcar un documento del checklist
CREATE OR ALTER PROCEDURE sp_Exportacion_MarcarDocumento
    @id_exp_doc     INT,
    @completado     BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Exportaciones_Documentos SET
        completado = @completado,
        fecha_completado = CASE WHEN @completado = 1 THEN GETDATE() ELSE NULL END
    WHERE id_exp_doc = @id_exp_doc;
END
GO


-- ═══════════════════════════════════════════════════════════════
-- CRUD: Importaciones (Importacion.model.js)
-- ═══════════════════════════════════════════════════════════════

CREATE OR ALTER PROCEDURE sp_Importacion_Insertar
    @nombre_cliente     NVARCHAR(150),
    @pais               NVARCHAR(100),
    @cajas              INT,
    @kilos              DECIMAL(18,2),
    @referencia         NVARCHAR(50) = NULL,
    @fecha              DATE = NULL,
    @observaciones      NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Importaciones
    (
        nombre_cliente,
        pais,
        cajas,
        kilos,
        referencia,
        fecha,
        observaciones,
        fecha_creacion
    )
    VALUES
    (
        @nombre_cliente,
        @pais,
        @cajas,
        @kilos,
        @referencia,
        @fecha,
        @observaciones,
        GETDATE()
    );

    DECLARE @id_importacion INT = SCOPE_IDENTITY();

    -- Checklist WinMovers
    INSERT INTO Importaciones_Documentos
        (id_importacion, id_tipo_documento, tipo_checklist)
    SELECT
        @id_importacion,
        id_tipo_documento,
        'WinMovers'
    FROM Catalogo_Documentos
    WHERE aplica_importacion = 1
      AND aplica_winmovers = 1
      AND activo = 1;

    -- Checklist Otro Agente
    INSERT INTO Importaciones_Documentos
        (id_importacion, id_tipo_documento, tipo_checklist)
    SELECT
        @id_importacion,
        id_tipo_documento,
        'OtroAgente'
    FROM Catalogo_Documentos
    WHERE aplica_importacion = 1
      AND aplica_otro_agente = 1
      AND activo = 1;

    SELECT @id_importacion AS id_importacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Importacion_Actualizar
    @id_importacion     INT,
    @nombre_cliente     NVARCHAR(150),
    @referencia         NVARCHAR(50) = NULL,
    @fecha              DATE = NULL,
    @observaciones      NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Importaciones SET
        nombre_cliente = @nombre_cliente,
        referencia = @referencia,
        fecha = @fecha,
        observaciones = @observaciones,
        fecha_actualizacion = GETDATE()
    WHERE id_importacion = @id_importacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Importacion_ObtenerTodos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Importaciones ORDER BY fecha_creacion DESC;
END
GO

CREATE OR ALTER PROCEDURE sp_Importacion_ObtenerPorId
    @id_importacion INT
AS
BEGIN
    SET NOCOUNT ON;
    -- Datos generales
    SELECT * FROM Importaciones WHERE id_importacion = @id_importacion;
    -- Checklist de documentos con nombre del documento
    SELECT id2.id_imp_doc, id2.tipo_checklist, cd.nombre AS nombre_documento,
           id2.completado, id2.fecha_completado, id2.observaciones
    FROM Importaciones_Documentos id2
    INNER JOIN Catalogo_Documentos cd ON id2.id_tipo_documento = cd.id_tipo_documento
    WHERE id2.id_importacion = @id_importacion
    ORDER BY id2.tipo_checklist, cd.orden_presentacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Importacion_Eliminar
    @id_importacion INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Importaciones WHERE id_importacion = @id_importacion;
END
GO

CREATE OR ALTER PROCEDURE sp_Importacion_Conteo
AS
BEGIN
    SET NOCOUNT ON;
    SELECT COUNT(*) AS total FROM Importaciones;
END
GO

-- Marcar/desmarcar un documento del checklist
CREATE OR ALTER PROCEDURE sp_Importacion_MarcarDocumento
    @id_imp_doc     INT,
    @completado     BIT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Importaciones_Documentos SET
        completado = @completado,
        fecha_completado = CASE WHEN @completado = 1 THEN GETDATE() ELSE NULL END
    WHERE id_imp_doc = @id_imp_doc;
END
GO


-- =====================================================================
-- ██████  VISTA: DASHBOARD (estadísticas para app.js)
-- =====================================================================

CREATE OR ALTER VIEW vw_Dashboard_Estadisticas AS
SELECT
    (SELECT COUNT(*) FROM Ordenes_Trabajo)  AS total_ordenes,
    (SELECT COUNT(*) FROM Control_Visitas)  AS total_visitas,
    (SELECT COUNT(*) FROM Exportaciones)    AS total_exportaciones,
    (SELECT COUNT(*) FROM Importaciones)    AS total_importaciones;
GO


-- =====================================================================
-- ██████  ÍNDICES PARA RENDIMIENTO
-- =====================================================================

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Ordenes_NumeroOT' AND object_id = OBJECT_ID(N'Ordenes_Trabajo'))
    CREATE NONCLUSTERED INDEX IX_Ordenes_NumeroOT ON Ordenes_Trabajo(numero_ot);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Ordenes_NombreCliente' AND object_id = OBJECT_ID(N'Ordenes_Trabajo'))
    CREATE NONCLUSTERED INDEX IX_Ordenes_NombreCliente ON Ordenes_Trabajo(nombre_cliente);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Ordenes_FechaServicio' AND object_id = OBJECT_ID(N'Ordenes_Trabajo'))
    CREATE NONCLUSTERED INDEX IX_Ordenes_FechaServicio ON Ordenes_Trabajo(fecha_servicio);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Visitas_NombreCliente' AND object_id = OBJECT_ID(N'Control_Visitas'))
    CREATE NONCLUSTERED INDEX IX_Visitas_NombreCliente ON Control_Visitas(nombre_cliente);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Visitas_FechaVisita' AND object_id = OBJECT_ID(N'Control_Visitas'))
    CREATE NONCLUSTERED INDEX IX_Visitas_FechaVisita ON Control_Visitas(fecha_visita);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Exportaciones_NombreCliente' AND object_id = OBJECT_ID(N'Exportaciones'))
    CREATE NONCLUSTERED INDEX IX_Exportaciones_NombreCliente ON Exportaciones(nombre_cliente);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Importaciones_NombreCliente' AND object_id = OBJECT_ID(N'Importaciones'))
    CREATE NONCLUSTERED INDEX IX_Importaciones_NombreCliente ON Importaciones(nombre_cliente);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ExpDocs_Exportacion' AND object_id = OBJECT_ID(N'Exportaciones_Documentos'))
    CREATE NONCLUSTERED INDEX IX_ExpDocs_Exportacion ON Exportaciones_Documentos(id_exportacion);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_ImpDocs_Importacion' AND object_id = OBJECT_ID(N'Importaciones_Documentos'))
    CREATE NONCLUSTERED INDEX IX_ImpDocs_Importacion ON Importaciones_Documentos(id_importacion);
GO

-- =====================================================================
-- FIN DEL SCRIPT
-- =====================================================================
-- Para ejecutar:
--   * SSMS: abrir este archivo, conectarse a la instancia y ejecutar (F5).
--   * sqlcmd (se detiene al primer error y lee acentos en UTF-8):
--       sqlcmd -S localhost -C -U sa -b -f 65001 -i WinMovers_Database.sql
--     (en Windows con autenticación integrada: sqlcmd -S localhost -E -C -b -f 65001 -i ...)
--
-- Después de crear la base con este script, "dotnet ef migrations list"
-- debe mostrar las 5 migraciones como aplicadas (ninguna Pending).
--
-- Para agregar o quitar documentos del checklist:
--   INSERT/UPDATE/DELETE en Catalogo_Documentos
--   Los nuevos registros se asignarán automáticamente
--   a futuras exportaciones/importaciones.
-- =====================================================================

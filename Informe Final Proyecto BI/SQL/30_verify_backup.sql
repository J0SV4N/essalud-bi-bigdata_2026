SELECT TOP 1
    B.database_name AS BaseDatos,
    B.backup_start_date AS FechaInicio,
    B.backup_finish_date AS FechaFin,
    CAST(B.backup_size / 1048576.0
        AS DECIMAL(10,2)) AS TamanoOriginalMB,
    CAST(B.compressed_backup_size / 1048576.0
        AS DECIMAL(10,2)) AS TamanoBackupMB,
    M.physical_device_name AS RutaArchivo,
    B.has_backup_checksums AS TieneChecksum
FROM msdb.dbo.backupset B
INNER JOIN msdb.dbo.backupmediafamily M
    ON B.media_set_id = M.media_set_id
WHERE B.database_name = 'DB_EsSalud_BI'
    AND B.type = 'D'
ORDER BY B.backup_finish_date DESC;
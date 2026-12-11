-- Completa el esquema inicial de Unidad01 sin borrar registros.
USE db_test;
DROP PROCEDURE IF EXISTS sp_bdn_add_column;
DELIMITER $$
CREATE PROCEDURE sp_bdn_add_column(IN p_table VARCHAR(64), IN p_column VARCHAR(64), IN p_definition TEXT)
BEGIN
 IF NOT EXISTS (
   SELECT 1 FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=p_table AND COLUMN_NAME=p_column
 ) THEN
   SET @bdn_ddl=CONCAT('ALTER TABLE `',p_table,'` ADD COLUMN `',p_column,'` ',p_definition);
   PREPARE bdn_stmt FROM @bdn_ddl;
   EXECUTE bdn_stmt;
   DEALLOCATE PREPARE bdn_stmt;
 END IF;
END$$
DELIMITER ;
CALL sp_bdn_add_column('tb_products','sku','VARCHAR(80) NULL');
CALL sp_bdn_add_column('tb_products','status','TINYINT(1) NOT NULL DEFAULT 1');
CALL sp_bdn_add_column('tb_products','last_update','DATETIME NULL');
CALL sp_bdn_add_column('tbc_categories','description','TEXT NULL');
CALL sp_bdn_add_column('tbc_categories','parent_category_id','BIGINT UNSIGNED NULL');
CALL sp_bdn_add_column('tbc_categories','status','TINYINT(1) NOT NULL DEFAULT 1');
CALL sp_bdn_add_column('tbc_categories','created_at','DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP');
CALL sp_bdn_add_column('tbc_categories','last_update','DATETIME NULL');
CALL sp_bdn_add_column('tbd_products_categories','status','TINYINT(1) NOT NULL DEFAULT 1');
CALL sp_bdn_add_column('tbd_products_categories','created_at','DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP');
CALL sp_bdn_add_column('tbd_products_categories','last_update','DATETIME NULL');
DROP PROCEDURE sp_bdn_add_column;
SET @bdn_ddl=IF(
 EXISTS(SELECT 1 FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='tb_products' AND COLUMN_NAME='sku' AND NON_UNIQUE=0),
 'DO 0','ALTER TABLE tb_products ADD UNIQUE KEY uq_tb_products_sku (sku)'
);
PREPARE bdn_stmt FROM @bdn_ddl;
EXECUTE bdn_stmt;
DEALLOCATE PREPARE bdn_stmt;
SET @bdn_ddl=IF(
 EXISTS(SELECT 1 FROM information_schema.KEY_COLUMN_USAGE WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='tbc_categories' AND COLUMN_NAME='parent_category_id' AND REFERENCED_TABLE_NAME IS NOT NULL),
 'DO 0','ALTER TABLE tbc_categories ADD CONSTRAINT fk_bdn_category_parent FOREIGN KEY (parent_category_id) REFERENCES tbc_categories(id)'
);
PREPARE bdn_stmt FROM @bdn_ddl;
EXECUTE bdn_stmt;
DEALLOCATE PREPARE bdn_stmt;

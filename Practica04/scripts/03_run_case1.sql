START TRANSACTION;
SELECT USER(),CURRENT_ROLE();
CALL sp_practica04_case1_prepare('bryan240078-01');
SET ROLE 'buyer';
SELECT USER(),CURRENT_ROLE();
CALL sp_practica04_case1_pay_deliver('bryan240078-01');
COMMIT;

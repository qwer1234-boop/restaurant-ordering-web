-- ============================================================
-- 已有数据库升级：删除菜品/订单明细的 emoji 字段
-- 执行方式：
--   mysql ... restaurant < sql/migration-remove-emoji.sql
-- 注意：会永久删除历史订单明细中的 emoji 快照，执行前先备份。
-- ============================================================

USE restaurant;

ALTER TABLE dish
  DROP COLUMN emoji;

ALTER TABLE order_item
  DROP COLUMN emoji;

SELECT 'emoji columns removed' AS result;

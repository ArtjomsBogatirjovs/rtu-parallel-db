-- Administratīvais konteksts: yugabyte, datu bāze pd4.
-- Darba objektiem ir sava shēma; public nav kopīga DDL darba vieta.
revoke create on schema public from public;
create schema pd4 authorization pd4_lab;

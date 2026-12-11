-- Inicializacion de Bryan Javier Gonzalez Paredes, matricula 240078. Claves mediante configuracion privada.
\connect db_test
CREATE TABLE IF NOT EXISTS public.tb_users (
  id BIGSERIAL PRIMARY KEY, email VARCHAR(160) NOT NULL UNIQUE, nickname VARCHAR(100) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL DEFAULT 'demo-hash-not-for-login', rol VARCHAR(32) NOT NULL DEFAULT 'unregistered',
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS public.tb_products (
  id BIGSERIAL PRIMARY KEY, sku VARCHAR(80), name VARCHAR(140) NOT NULL, description TEXT, price NUMERIC(10,2) NOT NULL CHECK(price>=0),
  stock INTEGER NOT NULL DEFAULT 0 CHECK(stock>=0), seller_nickname VARCHAR(100) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP, status BOOLEAN NOT NULL DEFAULT TRUE, last_update TIMESTAMPTZ
);
ALTER TABLE public.tb_products ADD COLUMN IF NOT EXISTS sku VARCHAR(80);
ALTER TABLE public.tb_products ADD COLUMN IF NOT EXISTS status BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE public.tb_products ADD COLUMN IF NOT EXISTS last_update TIMESTAMPTZ;
CREATE UNIQUE INDEX IF NOT EXISTS uq_tb_products_sku ON public.tb_products(sku) WHERE sku IS NOT NULL;
CREATE TABLE IF NOT EXISTS public.tbc_categories (id BIGSERIAL PRIMARY KEY, name VARCHAR(100) NOT NULL UNIQUE);
CREATE TABLE IF NOT EXISTS public.tbd_products_categories (
  product_id BIGINT NOT NULL REFERENCES public.tb_products(id) ON DELETE CASCADE,
  category_id BIGINT NOT NULL REFERENCES public.tbc_categories(id) ON DELETE CASCADE,
  PRIMARY KEY(product_id,category_id)
);
CREATE TABLE IF NOT EXISTS public.tb_logs (
  id BIGSERIAL PRIMARY KEY, table_name VARCHAR(64) NOT NULL, operation VARCHAR(10) NOT NULL CHECK(operation IN ('Create','Read','Update','Delete')),
  db_user VARCHAR(100) NOT NULL, description TEXT NOT NULL, operation_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  operation_status BOOLEAN NOT NULL DEFAULT TRUE
);
CREATE INDEX IF NOT EXISTS idx_tb_logs_date ON public.tb_logs(operation_date);
CREATE TABLE IF NOT EXISTS public.usuarios (usuario VARCHAR(64) PRIMARY KEY, rol VARCHAR(32) NOT NULL);
INSERT INTO public.usuarios(usuario,rol) VALUES ('bryan.javier','super_admin') ON CONFLICT(usuario) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.tb_users(email,nickname,password_hash,rol) VALUES ('bryan.javier@bryan240078.local','bryan.javier','demo-hash-not-for-login','super_admin') ON CONFLICT(nickname) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.usuarios(usuario,rol) VALUES ('marco.ramirez','admin') ON CONFLICT(usuario) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.tb_users(email,nickname,password_hash,rol) VALUES ('marco.ramirez@utxicotepec.edu.mx','marco.ramirez','demo-hash-not-for-login','admin') ON CONFLICT(nickname) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.usuarios(usuario,rol) VALUES ('luis.david','support') ON CONFLICT(usuario) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.tb_users(email,nickname,password_hash,rol) VALUES ('luis.david@bryan240078.local','luis.david','demo-hash-not-for-login','support') ON CONFLICT(nickname) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.usuarios(usuario,rol) VALUES ('alan.cruz','saler') ON CONFLICT(usuario) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.tb_users(email,nickname,password_hash,rol) VALUES ('alan.cruz@bryan240078.local','alan.cruz','demo-hash-not-for-login','saler') ON CONFLICT(nickname) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.usuarios(usuario,rol) VALUES ('emigdio.aguirre','saler') ON CONFLICT(usuario) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.tb_users(email,nickname,password_hash,rol) VALUES ('emigdio.aguirre@bryan240078.local','emigdio.aguirre','demo-hash-not-for-login','saler') ON CONFLICT(nickname) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.usuarios(usuario,rol) VALUES ('angel.gutierrez','unregistered') ON CONFLICT(usuario) DO UPDATE SET rol=EXCLUDED.rol;
INSERT INTO public.tb_users(email,nickname,password_hash,rol) VALUES ('angel.gutierrez@bryan240078.local','angel.gutierrez','demo-hash-not-for-login','unregistered') ON CONFLICT(nickname) DO UPDATE SET rol=EXCLUDED.rol;

INSERT INTO public.tbc_categories(name) VALUES ('Accesorios'),('Ropa') ON CONFLICT(name) DO NOTHING;
INSERT INTO public.tb_products(name,description,price,stock,seller_nickname) VALUES
('Producto de demostración','Registro de ejemplo para validar la conexión',199.90,10,'alan.cruz'),
('Producto de prueba','Registro de ejemplo para validar consultas',249.00,5,'emigdio.aguirre');
CREATE OR REPLACE FUNCTION public.trg_log_row() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,public AS $$
DECLARE op text; rowid text; rowname text;
BEGIN
  op := CASE WHEN TG_OP='INSERT' THEN 'Create' WHEN TG_OP='UPDATE' THEN 'Update' ELSE 'Delete' END;
  IF TG_TABLE_NAME='tb_users' THEN
    rowid := CASE WHEN TG_OP='DELETE' THEN OLD.id::text ELSE NEW.id::text END;
    rowname := CASE WHEN TG_OP='DELETE' THEN OLD.nickname ELSE NEW.nickname END;
  ELSE
    rowid := CASE WHEN TG_OP='DELETE' THEN OLD.id::text ELSE NEW.id::text END;
    rowname := CASE WHEN TG_OP='DELETE' THEN OLD.name ELSE NEW.name END;
  END IF;
  INSERT INTO public.tb_logs(table_name,operation,db_user,description)
  VALUES(TG_TABLE_NAME,op,session_user,format('%s en %s id=%s nombre=%s',op,TG_TABLE_NAME,rowid,rowname));
  IF TG_OP='DELETE' THEN RETURN OLD; ELSE RETURN NEW; END IF;
END; $$;
DROP TRIGGER IF EXISTS trg_users_log ON public.tb_users;
CREATE TRIGGER trg_users_log AFTER INSERT OR UPDATE OR DELETE ON public.tb_users FOR EACH ROW EXECUTE FUNCTION public.trg_log_row();
DROP TRIGGER IF EXISTS trg_products_log ON public.tb_products;
CREATE TRIGGER trg_products_log AFTER INSERT OR UPDATE OR DELETE ON public.tb_products FOR EACH ROW EXECUTE FUNCTION public.trg_log_row();
CREATE OR REPLACE VIEW public.vw_trazabilidad_usuarios AS
  SELECT id,table_name,operation,db_user,description,operation_date,operation_status FROM public.tb_logs WHERE table_name='tb_users';
CREATE OR REPLACE VIEW public.vw_trazabilidad_productos AS
  SELECT id,table_name,operation,db_user,description,operation_date,operation_status FROM public.tb_logs WHERE table_name='tb_products';
CREATE OR REPLACE VIEW public.vw_total_products_by_category AS
  SELECT c.id AS category_id,c.name AS category_name,COUNT(pc.product_id)::bigint AS product_count
  FROM public.tbc_categories AS c LEFT JOIN public.tbd_products_categories AS pc ON pc.category_id=c.id
  GROUP BY c.id,c.name;
DO $$ DECLARE r text; BEGIN
  FOREACH r IN ARRAY ARRAY['super_admin','admin','support','saler','unregistered','superadmin','seller','buyer','common','not_registered'] LOOP
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname=r) THEN EXECUTE format('CREATE ROLE %I NOLOGIN',r); END IF;
  END LOOP;
END $$;

GRANT CONNECT ON DATABASE db_test TO super_admin,admin,support,saler,unregistered,superadmin,seller,buyer,common,not_registered;
GRANT USAGE ON SCHEMA public TO super_admin,admin,support,saler,unregistered,superadmin,seller,buyer,common,not_registered;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO super_admin,superadmin,admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO super_admin,superadmin,admin;
GRANT USAGE,SELECT ON ALL SEQUENCES IN SCHEMA public TO support,saler,seller;
GRANT SELECT,INSERT,UPDATE ON public.tb_users TO support;
GRANT SELECT,UPDATE ON public.tb_products TO support;
GRANT SELECT ON public.tbc_categories,public.vw_trazabilidad_usuarios,public.vw_trazabilidad_productos TO support;
GRANT SELECT,INSERT,UPDATE ON public.tb_products TO saler,seller;
GRANT SELECT ON public.tbc_categories TO saler,seller;
GRANT SELECT ON public.tb_products,public.tbc_categories,public.vw_total_products_by_category TO buyer,common;
GRANT SELECT ON public.vw_total_products_by_category TO seller;
GRANT SELECT ON public.usuarios TO super_admin,superadmin,admin,support,saler,seller,buyer,common;

DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='bryan.javier') THEN CREATE ROLE "bryan.javier" LOGIN PASSWORD '__BRYAN_DB_PASSWORD__'; ELSE ALTER ROLE "bryan.javier" WITH LOGIN PASSWORD '__BRYAN_DB_PASSWORD__'; END IF; END $$;
GRANT super_admin,superadmin TO "bryan.javier";
ALTER ROLE "bryan.javier" SET role TO 'super_admin';
DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='marco.ramirez') THEN CREATE ROLE "marco.ramirez" LOGIN PASSWORD 'qwerty123'; ELSE ALTER ROLE "marco.ramirez" WITH LOGIN PASSWORD 'qwerty123'; END IF; END $$;
GRANT admin TO "marco.ramirez";
ALTER ROLE "marco.ramirez" SET role TO 'admin';
DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='luis.david') THEN CREATE ROLE "luis.david" LOGIN PASSWORD '__LUIS_DB_PASSWORD__'; ELSE ALTER ROLE "luis.david" WITH LOGIN PASSWORD '__LUIS_DB_PASSWORD__'; END IF; END $$;
GRANT support TO "luis.david";
ALTER ROLE "luis.david" SET role TO 'support';
DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='alan.cruz') THEN CREATE ROLE "alan.cruz" LOGIN PASSWORD '__ALAN_DB_PASSWORD__'; ELSE ALTER ROLE "alan.cruz" WITH LOGIN PASSWORD '__ALAN_DB_PASSWORD__'; END IF; END $$;
GRANT saler,seller TO "alan.cruz";
ALTER ROLE "alan.cruz" SET role TO 'saler';
DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='emigdio.aguirre') THEN CREATE ROLE "emigdio.aguirre" LOGIN PASSWORD '__EMIGDIO_DB_PASSWORD__'; ELSE ALTER ROLE "emigdio.aguirre" WITH LOGIN PASSWORD '__EMIGDIO_DB_PASSWORD__'; END IF; END $$;
GRANT saler,seller TO "emigdio.aguirre";
ALTER ROLE "emigdio.aguirre" SET role TO 'saler';
DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname='angel.gutierrez') THEN CREATE ROLE "angel.gutierrez" LOGIN PASSWORD '__ANGEL_DB_PASSWORD__'; ELSE ALTER ROLE "angel.gutierrez" WITH LOGIN PASSWORD '__ANGEL_DB_PASSWORD__'; END IF; END $$;
GRANT unregistered,not_registered TO "angel.gutierrez";
ALTER ROLE "angel.gutierrez" SET role TO 'unregistered';


-- Inicializacion de Bryan Javier Gonzalez Paredes, matricula 240078. Generar copia privada antes de ejecutar.

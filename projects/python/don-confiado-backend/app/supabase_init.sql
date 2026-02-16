-- Supabase / Postgres init SQL for don-confiado
-- Ejecuta esto en el SQL Editor de Supabase (o psql) para crear extensiones, tablas y tablas de embeddings.

-- 1) Habilitar extensión pgvector (en Supabase: vector)
CREATE EXTENSION IF NOT EXISTS vector;

-- 2) Tabla 'terceros'
create table if not exists public.terceros (
  id serial not null,
  tipo_documento character varying(5) not null,
  numero_documento character varying(30) not null,
  razon_social character varying(200),
  nombres character varying(100),
  apellidos character varying(100),
  telefono_fijo character varying(20),
  telefono_celular character varying(20),
  tipo_tercero character varying(20) not null,
  direccion text,
  email character varying(150),
  email_facturacion character varying(150),
  fecha_creacion timestamp without time zone default CURRENT_TIMESTAMP,
  constraint terceros_pkey primary key (id),
  constraint uq_documento unique (tipo_documento, numero_documento),
  constraint terceros_tipo_documento_check check (
    (tipo_documento)::text = any ( array['CC'::character varying,'NIT'::character varying,'CE'::character varying]::text[] )
  ),
  constraint terceros_tipo_tercero_check check (
    (tipo_tercero)::text = any ( array['cliente'::character varying,'proveedor'::character varying,'empleado'::character varying]::text[] )
  )
) TABLESPACE pg_default;

-- 3) Tabla 'productos'
create table if not exists public.productos (
  id serial not null,
  sku character varying(50) not null,
  nombre character varying(200) not null,
  precio_venta numeric(15, 2) not null,
  cantidad integer not null default 0,
  proveedor_id integer,
  fecha_creacion timestamp without time zone default CURRENT_TIMESTAMP,
  presentacion character varying(300),
  descripcion text,
  constraint productos_pkey primary key (id),
  constraint productos_sku_key unique (sku),
  constraint productos_proveedor_id_fkey foreign KEY (proveedor_id) references public.terceros (id),
  constraint productos_cantidad_check check ((cantidad >= 0)),
  constraint productos_precio_venta_check check ((precio_venta >= (0)::numeric))
) TABLESPACE pg_default;

-- 4) Tablas para embeddings / RAG (EMBEDDING_DIM = 768)
create table if not exists public.productos_vec (
  id serial primary key,
  producto_id integer not null references public.productos(id) on delete cascade,
  source_text text,
  embedding vector(768),
  fecha_creacion timestamp without time zone default CURRENT_TIMESTAMP
);

create index if not exists idx_productos_vec_embedding
  on public.productos_vec using ivfflat (embedding vector_l2_ops) with (lists = 100);

create table if not exists public.proveedores_vec (
  id serial primary key,
  tercero_id integer not null references public.terceros(id) on delete cascade,
  source_text text,
  embedding vector(768),
  fecha_creacion timestamp without time zone default CURRENT_TIMESTAMP
);

create index if not exists idx_proveedores_vec_embedding
  on public.proveedores_vec using ivfflat (embedding vector_l2_ops) with (lists = 100);

-- FIN

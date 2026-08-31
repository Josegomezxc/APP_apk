-- ============================================
-- NachoPOS - Esquema de Base de Datos
-- Ejecutar en Supabase SQL Editor
-- ============================================

-- Habilitar extensiones necesarias
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- TABLA: profiles (Administradores)
-- ============================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  pin_hash TEXT NOT NULL,
  nombre TEXT NOT NULL,
  negocio_nombre TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLA: productos
-- ============================================
CREATE TABLE IF NOT EXISTS productos (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nombre TEXT NOT NULL,
  precio DECIMAL(10,2) NOT NULL DEFAULT 0,
  stock INTEGER NOT NULL DEFAULT 0,
  categoria TEXT DEFAULT 'General',
  activo BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLA: clientes
-- ============================================
CREATE TABLE IF NOT EXISTS clientes (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nombre TEXT NOT NULL,
  telefono TEXT DEFAULT '',
  direccion TEXT DEFAULT '',
  total_fiado DECIMAL(10,2) DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLA: ventas
-- ============================================
CREATE TABLE IF NOT EXISTS ventas (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  cliente_id UUID REFERENCES clientes(id) ON DELETE SET NULL,
  tipo TEXT NOT NULL CHECK (tipo IN ('contado', 'fiado')),
  total DECIMAL(10,2) NOT NULL DEFAULT 0,
  pagado DECIMAL(10,2) DEFAULT 0,
  vuelto DECIMAL(10,2) DEFAULT 0,
  fecha TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- TABLA: venta_detalles
-- ============================================
CREATE TABLE IF NOT EXISTS venta_detalles (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  venta_id UUID REFERENCES ventas(id) ON DELETE CASCADE,
  producto_id UUID REFERENCES productos(id) ON DELETE RESTRICT,
  cantidad INTEGER NOT NULL DEFAULT 1,
  precio_unit DECIMAL(10,2) NOT NULL DEFAULT 0,
  subtotal DECIMAL(10,2) NOT NULL DEFAULT 0
);

-- ============================================
-- TABLA: pagos
-- ============================================
CREATE TABLE IF NOT EXISTS pagos (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  cliente_id UUID REFERENCES clientes(id) ON DELETE RESTRICT,
  venta_id UUID REFERENCES ventas(id) ON DELETE SET NULL,
  monto DECIMAL(10,2) NOT NULL DEFAULT 0,
  notas TEXT DEFAULT '',
  fecha TIMESTAMPTZ DEFAULT NOW()
);

-- ============================================
-- FUNCIONES RPC
-- ============================================

-- Función para decrementar stock
CREATE OR REPLACE FUNCTION decrementar_stock(producto_id UUID, cantidad INTEGER)
RETURNS VOID AS $$
BEGIN
  UPDATE productos
  SET stock = stock - cantidad
  WHERE id = producto_id AND stock >= cantidad;
END;
$$ LANGUAGE plpgsql;

-- Función para incrementar fiado
CREATE OR REPLACE FUNCTION incrementar_fiado(cliente_id UUID, monto DECIMAL)
RETURNS VOID AS $$
BEGIN
  UPDATE clientes
  SET total_fiado = total_fiado + monto
  WHERE id = cliente_id;
END;
$$ LANGUAGE plpgsql;

-- Función para decrementar fiado
CREATE OR REPLACE FUNCTION decrementar_fiado(cliente_id UUID, monto DECIMAL)
RETURNS VOID AS $$
BEGIN
  UPDATE clientes
  SET total_fiado = GREATEST(0, total_fiado - monto)
  WHERE id = cliente_id;
END;
$$ LANGUAGE plpgsql;

-- Función para obtener productos más vendidos
CREATE OR REPLACE FUNCTION productos_mas_vendidos(limite INTEGER DEFAULT 10)
RETURNS TABLE(nombre TEXT, total_vendidos BIGINT) AS $$
BEGIN
  RETURN QUERY
  SELECT
    p.nombre,
    SUM(vd.cantidad) as total_vendidos
  FROM venta_detalles vd
  JOIN productos p ON p.id = vd.producto_id
  JOIN ventas v ON v.id = vd.venta_id
  WHERE v.fecha >= NOW() - INTERVAL '30 days'
  GROUP BY p.nombre
  ORDER BY total_vendidos DESC
  LIMIT limite;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- ÍNDICES para mejorar rendimiento
-- ============================================
CREATE INDEX IF NOT EXISTS idx_ventas_fecha ON ventas(fecha);
CREATE INDEX IF NOT EXISTS idx_ventas_cliente ON ventas(cliente_id);
CREATE INDEX IF NOT EXISTS idx_ventas_tipo ON ventas(tipo);
CREATE INDEX IF NOT EXISTS idx_venta_detalles_venta ON venta_detalles(venta_id);
CREATE INDEX IF NOT EXISTS idx_pagos_cliente ON pagos(cliente_id);
CREATE INDEX IF NOT EXISTS idx_pagos_fecha ON pagos(fecha);
CREATE INDEX IF NOT EXISTS idx_productos_activo ON productos(activo);
CREATE INDEX IF NOT EXISTS idx_productos_categoria ON productos(categoria);

-- ============================================
-- POLÍTICAS RLS (Row Level Security)
-- ============================================
-- Habilitar RLS en todas las tablas
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE clientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE ventas ENABLE ROW LEVEL SECURITY;
ALTER TABLE venta_detalles ENABLE ROW LEVEL SECURITY;
ALTER TABLE pagos ENABLE ROW LEVEL SECURITY;

-- Políticas permisivas (para uso con anon key)
-- En producción, debería usar authenticated role
CREATE POLICY "Allow all for anon" ON profiles FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON productos FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON clientes FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON ventas FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON venta_detalles FOR ALL USING (true);
CREATE POLICY "Allow all for anon" ON pagos FOR ALL USING (true);

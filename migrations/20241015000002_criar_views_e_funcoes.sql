-- Habilita a extensão para gerar UUIDs, caso não esteja habilitada.
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Tabela para Clientes
-- Vincula os perfis de usuário à autenticação do Supabase.
CREATE TABLE public.clientes (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID UNIQUE REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  nome TEXT,
  email TEXT UNIQUE NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.clientes IS 'Armazena dados de perfil dos clientes, vinculados à autenticação do Supabase.';

-- 2. Tabela para Produtos
CREATE TABLE public.produtos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  nome TEXT NOT NULL,
  descricao TEXT,
  preco NUMERIC(10, 2) NOT NULL CHECK (preco >= 0),
  estoque INTEGER NOT NULL DEFAULT 0 CHECK (estoque >= 0),
  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.produtos IS 'Armazena os produtos disponíveis para venda no e-commerce.';

-- 3. Tabela para Pedidos
CREATE TYPE public.status_pedido AS ENUM ('pendente', 'pago', 'enviado', 'cancelado');
CREATE TABLE public.pedidos (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  cliente_id UUID REFERENCES public.clientes(id) ON DELETE SET NULL,
  status status_pedido NOT NULL DEFAULT 'pendente',
  total NUMERIC(10, 2) DEFAULT 0.00,
  created_at TIMESTAMPTZ DEFAULT NOW()
);
COMMENT ON TABLE public.pedidos IS 'Registra cada pedido feito no sistema.';

-- 4. Tabela de Junção: Itens do Pedido
CREATE TABLE public.itens_pedido (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  pedido_id UUID REFERENCES public.pedidos(id) ON DELETE CASCADE NOT NULL,
  produto_id UUID REFERENCES public.produtos(id) ON DELETE RESTRICT,
  quantidade INTEGER NOT NULL CHECK (quantidade > 0),
  preco_unitario NUMERIC(10, 2) NOT NULL,
  UNIQUE (pedido_id, produto_id)
);
COMMENT ON TABLE public.itens_pedido IS 'Tabela de junção para a relação N:M entre pedidos e produtos.';
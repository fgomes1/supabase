-- Ativa o Row-Level Security (RLS) para todas as tabelas
ALTER TABLE public.clientes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.produtos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pedidos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.itens_pedido ENABLE ROW LEVEL SECURITY;

-- POLÍTICAS PARA A TABELA 'clientes'
CREATE POLICY "Usuários podem ver seu próprio perfil" ON public.clientes
  FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Usuários podem atualizar seu próprio perfil" ON public.clientes
  FOR UPDATE USING (auth.uid() = user_id);

-- POLÍTICAS PARA A TABELA 'produtos'
-- Permite que qualquer usuário (autenticado ou não) veja os produtos.
CREATE POLICY "Qualquer pessoa pode visualizar produtos" ON public.produtos
  FOR SELECT USING (true);

-- POLÍTICAS PARA A TABELA 'pedidos'
CREATE POLICY "Usuários podem ver seus próprios pedidos" ON public.pedidos
  FOR SELECT USING (auth.uid() = (SELECT user_id FROM public.clientes WHERE id = cliente_id));
CREATE POLICY "Usuários podem criar pedidos para si mesmos" ON public.pedidos
  FOR INSERT WITH CHECK (auth.uid() = (SELECT user_id FROM public.clientes WHERE id = cliente_id));
CREATE POLICY "Usuários podem atualizar o status de seus próprios pedidos para 'cancelado'" ON public.pedidos
  FOR UPDATE USING (auth.uid() = (SELECT user_id FROM public.clientes WHERE id = cliente_id))
  WITH CHECK (status = 'cancelado');

-- POLÍTICAS PARA A TABELA 'itens_pedido'
CREATE POLICY "Usuários podem ver itens de seus próprios pedidos" ON public.itens_pedido
  FOR SELECT USING (
    auth.uid() = (
      SELECT c.user_id FROM public.pedidos p JOIN public.clientes c ON p.cliente_id = c.id WHERE p.id = pedido_id
    )
  );
CREATE POLICY "Usuários podem adicionar itens aos seus próprios pedidos" ON public.itens_pedido
  FOR INSERT WITH CHECK (
    auth.uid() = (
      SELECT c.user_id FROM public.pedidos p JOIN public.clientes c ON p.cliente_id = c.id WHERE p.id = pedido_id
    )
  );
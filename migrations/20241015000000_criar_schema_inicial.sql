-- 1. VIEW PARA CONSULTA EFICIENTE DE PEDIDOS
CREATE OR REPLACE VIEW public.detalhes_pedidos AS
SELECT
  p.id AS pedido_id,
  p.status,
  p.total,
  p.created_at,
  c.nome AS cliente_nome,
  c.email AS cliente_email,
  pr.nome AS produto_nome,
  ip.quantidade,
  ip.preco_unitario
FROM
  pedidos p
JOIN
  clientes c ON p.cliente_id = c.id
JOIN
  itens_pedido ip ON p.id = ip.pedido_id
JOIN
  produtos pr ON ip.produto_id = pr.id;

-- 2. FUNÇÃO PARA CALCULAR E ATUALIZAR O TOTAL DO PEDIDO
CREATE OR REPLACE FUNCTION public.atualizar_total_pedido()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  UPDATE public.pedidos
  SET total = (
    SELECT SUM(quantidade * preco_unitario)
    FROM public.itens_pedido
    WHERE pedido_id = NEW.pedido_id
  )
  WHERE id = NEW.pedido_id;
  RETURN NEW;
END;
$$;

-- 3. TRIGGER QUE ACIONA A FUNÇÃO AUTOMATICAMENTE
CREATE TRIGGER on_itens_pedido_change
  AFTER INSERT OR UPDATE OR DELETE ON public.itens_pedido
  FOR EACH ROW
  EXECUTE PROCEDURE public.atualizar_total_pedido();
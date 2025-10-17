import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { serve } from 'https://deno.land/std@0.177.0/http/server.ts'

serve(async (req) => {
  if (req.method !== 'POST') {
    return new Response(JSON.stringify({ error: 'Método não permitido' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    const { pedido_id, novo_status } = await req.json();

    // Validação dos dados de entrada
    if (!pedido_id || !novo_status) {
      throw new Error("Os campos 'pedido_id' e 'novo_status' são obrigatórios.");
    }

    const statusValidos = ['pendente', 'pago', 'enviado', 'cancelado'];
    if (!statusValidos.includes(novo_status)) {
      throw new Error(`Status '${novo_status}' não é válido.`);
    }

    // Usamos a 'service_role_key' para ter permissão de alterar qualquer pedido,
    // já que esta é uma ação administrativa que ignora o RLS.
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    );

    // Atualiza o status do pedido na tabela 'pedidos'
    const { data, error } = await supabaseClient
      .from('pedidos')
      .update({ status: novo_status })
      .eq('id', pedido_id)
      .select() // .select() retorna o registro atualizado para confirmação
      .single(); // .single() garante que apenas um registro foi atualizado

    if (error) throw error;
    if (!data) throw new Error("Pedido não encontrado ou nenhuma alteração realizada.");


    return new Response(JSON.stringify({ message: `Pedido ${pedido_id} atualizado para '${novo_status}' com sucesso!`, data }), {
      headers: { 'Content-Type': 'application/json' },
      status: 200,
    });

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 400,
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
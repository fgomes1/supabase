import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { serve } from 'https://deno.land/std@0.177.0/http/server.ts'

serve(async (req) => {
  // Esta função deve ser chamada com o método GET, pois estamos apenas buscando dados.
  if (req.method !== 'GET') {
    return new Response(JSON.stringify({ error: 'Método não permitido' }), {
      status: 405,
      headers: { 'Content-Type': 'application/json' },
    });
  }

  try {
    // Usamos a 'service_role_key' para garantir acesso de administrador a todos os pedidos.
    // Isso é necessário porque um administrador precisa ver os pedidos de todos os clientes.
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    );

    // Consulta a tabela 'pedidos', selecionando colunas úteis e ordenando pelos mais recentes.
    const { data, error } = await supabaseClient
      .from('pedidos')
      .select('id, created_at, status, total, cliente_id')
      .order('created_at', { ascending: false }); // Lista os pedidos mais novos primeiro

    if (error) throw error;

    return new Response(JSON.stringify(data), {
      headers: { 'Content-Type': 'application/json' },
      status: 200,
    });

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      status: 500, // Usamos 500 para erros inesperados do servidor
      headers: { 'Content-Type': 'application/json' },
    });
  }
});
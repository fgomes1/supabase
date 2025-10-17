import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
// Função para converter JSON para CSV
function jsonToCsv(items) {
  const header = Object.keys(items[0]);
  const headerString = header.join(',');
  const replacer = (key, value)=>value ?? '';
  const rowItems = items.map((row)=>header.map((fieldName)=>JSON.stringify(row[fieldName], replacer)).join(','));
  return [
    headerString,
    ...rowItems
  ].join('\r\n');
}
serve(async (req)=>{
  try {
    const { pedido_id } = await req.json();
    if (!pedido_id) {
      throw new Error("O 'pedido_id' é obrigatório.");
    }
    // Crie o cliente do Supabase com as variáveis de ambiente do projeto
    const supabaseClient = createClient(Deno.env.get('SUPABASE_URL') ?? '', Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '' // Use a service_role key para ignorar o RLS
    );
    // Consulta a view 'detalhes_pedidos'
    const { data, error } = await supabaseClient.from('detalhes_pedidos').select('*').eq('pedido_id', pedido_id);
    if (error) throw error;
    if (!data || data.length === 0) {
      return new Response("Pedido não encontrado", {
        status: 404
      });
    }
    const csvData = jsonToCsv(data);
    return new Response(csvData, {
      headers: {
        'Content-Type': 'text/csv',
        'Content-Disposition': `attachment; filename="pedido-${pedido_id}.csv"`
      }
    });
  } catch (error) {
    return new Response(JSON.stringify({
      error: error.message
    }), {
      status: 400,
      headers: {
        'Content-Type': 'application/json'
      }
    });
  }
});

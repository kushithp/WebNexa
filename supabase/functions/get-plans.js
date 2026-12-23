// Edge Function: Get all available subscription plans
// This function returns the plans configured in the database

export const handler = async (req) => {
  const { supabaseAdmin } = req;

  // Fetch all active plans
  const { data, error } = await supabaseAdmin
    .from('plans')
    .select('*')
    .eq('is_active', true);

  if (error) {
    return { statusCode: 500, body: JSON.stringify({ error: error.message }) };
  }

  return {
    statusCode: 200,
    body: JSON.stringify({ plans: data })
  };
};
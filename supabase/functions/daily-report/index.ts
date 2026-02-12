import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Get today's date range
    const today = new Date()
    today.setHours(0, 0, 0, 0)
    const tomorrow = new Date(today)
    tomorrow.setDate(tomorrow.getDate() + 1)

    // Fetch all orders for today
    const { data: orders, error: ordersError } = await supabaseClient
      .from('orders')
      .select(`
        *,
        order_items (
          *,
          menu_items (name, price)
        )
      `)
      .gte('created_at', today.toISOString())
      .lt('created_at', tomorrow.toISOString())
      .order('created_at', { ascending: false })

    if (ordersError) throw ordersError

    // Fetch all service bookings for today
    const { data: bookings, error: bookingsError } = await supabaseClient
      .from('service_bookings')
      .select('*')
      .gte('created_at', today.toISOString())
      .lt('created_at', tomorrow.toISOString())
      .order('created_at', { ascending: false })

    if (bookingsError) throw bookingsError

    // Calculate statistics
    const orderStats = {
      total: orders?.length || 0,
      totalRevenue: orders?.reduce((sum, order) => sum + (parseFloat(order.total_amount) || 0), 0) || 0,
      byStatus: {} as Record<string, number>,
      byPaymentMethod: {} as Record<string, number>,
    }

    orders?.forEach(order => {
      orderStats.byStatus[order.status] = (orderStats.byStatus[order.status] || 0) + 1
      if (order.payment_method) {
        orderStats.byPaymentMethod[order.payment_method] = (orderStats.byPaymentMethod[order.payment_method] || 0) + 1
      }
    })

    const bookingStats = {
      total: bookings?.length || 0,
      totalRevenue: bookings?.reduce((sum, booking) => sum + (parseFloat(booking.total_amount) || 0), 0) || 0,
      byStatus: {} as Record<string, number>,
      byServiceType: {} as Record<string, number>,
    }

    bookings?.forEach(booking => {
      bookingStats.byStatus[booking.status] = (bookingStats.byStatus[booking.status] || 0) + 1
      bookingStats.byServiceType[booking.service_type] = (bookingStats.byServiceType[booking.service_type] || 0) + 1
    })

    // Generate HTML email
    const emailHtml = generateEmailHtml(today, orders || [], bookings || [], orderStats, bookingStats)

    // Get recipient email from request or environment
    const { email } = await req.json()
    const recipientEmail = email || Deno.env.get('REPORT_EMAIL')

    if (!recipientEmail) {
      throw new Error('No recipient email provided')
    }

    // Send email using Supabase Auth (built-in email service)
    const { error: emailError } = await supabaseClient.auth.admin.inviteUserByEmail(
      recipientEmail,
      {
        data: {
          daily_report: true,
          report_date: today.toISOString()
        }
      }
    )

    // Alternative: Use a custom email service or Resend
    // For production, you should use Resend API or similar
    const RESEND_API_KEY = Deno.env.get('RESEND_API_KEY')
    
    if (RESEND_API_KEY) {
      const res = await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${RESEND_API_KEY}`,
        },
        body: JSON.stringify({
          from: Deno.env.get('REPORT_FROM_EMAIL') || 'reports@yourdomain.com',
          to: [recipientEmail],
          subject: `Daily Business Report - ${today.toLocaleDateString()}`,
          html: emailHtml,
        }),
      })

      const data = await res.json()
      
      if (!res.ok) {
        throw new Error(`Email sending failed: ${JSON.stringify(data)}`)
      }

      return new Response(
        JSON.stringify({
          success: true,
          message: 'Daily report sent successfully',
          stats: { orderStats, bookingStats }
        }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
      )
    }

    return new Response(
      JSON.stringify({
        success: true,
        message: 'Report generated (email service not configured)',
        stats: { orderStats, bookingStats },
        html: emailHtml
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' } }
    )

  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
    )
  }
})

function generateEmailHtml(
  date: Date,
  orders: any[],
  bookings: any[],
  orderStats: any,
  bookingStats: any
): string {
  const formatCurrency = (amount: number) => `₦${amount.toLocaleString('en-NG', { minimumFractionDigits: 2 })}`
  
  return `
<!DOCTYPE html>
<html>
<head>
  <style>
    body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
    .container { max-width: 800px; margin: 0 auto; padding: 20px; }
    .header { background: #4F46E5; color: white; padding: 20px; border-radius: 8px; margin-bottom: 20px; }
    .section { background: #f9fafb; padding: 20px; border-radius: 8px; margin-bottom: 20px; }
    .stats { display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px; margin: 20px 0; }
    .stat-card { background: white; padding: 15px; border-radius: 6px; border-left: 4px solid #4F46E5; }
    .stat-label { font-size: 14px; color: #6b7280; }
    .stat-value { font-size: 24px; font-weight: bold; color: #111827; }
    table { width: 100%; border-collapse: collapse; margin: 15px 0; }
    th { background: #4F46E5; color: white; padding: 12px; text-align: left; }
    td { padding: 10px; border-bottom: 1px solid #e5e7eb; }
    tr:hover { background: #f3f4f6; }
    .total-row { font-weight: bold; background: #fef3c7; }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>📊 Daily Business Report</h1>
      <p>${date.toLocaleDateString('en-US', { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' })}</p>
    </div>

    <div class="section">
      <h2>🍽️ Orders Summary</h2>
      <div class="stats">
        <div class="stat-card">
          <div class="stat-label">Total Orders</div>
          <div class="stat-value">${orderStats.total}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">Total Revenue</div>
          <div class="stat-value">${formatCurrency(orderStats.totalRevenue)}</div>
        </div>
      </div>
      
      ${orderStats.total > 0 ? `
      <h3>Orders by Status</h3>
      <table>
        <tr><th>Status</th><th>Count</th></tr>
        ${Object.entries(orderStats.byStatus).map(([status, count]) => 
          `<tr><td>${status}</td><td>${count}</td></tr>`
        ).join('')}
      </table>

      <h3>Recent Orders</h3>
      <table>
        <tr>
          <th>Time</th>
          <th>Seat</th>
          <th>Status</th>
          <th>Amount</th>
        </tr>
        ${orders.slice(0, 10).map(order => `
          <tr>
            <td>${new Date(order.created_at).toLocaleTimeString()}</td>
            <td>${order.seat_label}</td>
            <td>${order.status}</td>
            <td>${formatCurrency(parseFloat(order.total_amount))}</td>
          </tr>
        `).join('')}
      </table>
      ` : '<p>No orders today</p>'}
    </div>

    <div class="section">
      <h2>📅 Service Bookings Summary</h2>
      <div class="stats">
        <div class="stat-card">
          <div class="stat-label">Total Bookings</div>
          <div class="stat-value">${bookingStats.total}</div>
        </div>
        <div class="stat-card">
          <div class="stat-label">Total Revenue</div>
          <div class="stat-value">${formatCurrency(bookingStats.totalRevenue)}</div>
        </div>
      </div>

      ${bookingStats.total > 0 ? `
      <h3>Bookings by Type</h3>
      <table>
        <tr><th>Service Type</th><th>Count</th></tr>
        ${Object.entries(bookingStats.byServiceType).map(([type, count]) => 
          `<tr><td>${type}</td><td>${count}</td></tr>`
        ).join('')}
      </table>

      <h3>Recent Bookings</h3>
      <table>
        <tr>
          <th>Time</th>
          <th>Customer</th>
          <th>Service</th>
          <th>Event Date</th>
          <th>Amount</th>
        </tr>
        ${bookings.slice(0, 10).map(booking => `
          <tr>
            <td>${new Date(booking.created_at).toLocaleTimeString()}</td>
            <td>${booking.customer_name}</td>
            <td>${booking.service_type}</td>
            <td>${new Date(booking.event_date).toLocaleDateString()}</td>
            <td>${formatCurrency(parseFloat(booking.total_amount))}</td>
          </tr>
        `).join('')}
      </table>
      ` : '<p>No bookings today</p>'}
    </div>

    <div class="section total-row">
      <h2>💰 Total Daily Revenue</h2>
      <div class="stat-value">${formatCurrency(orderStats.totalRevenue + bookingStats.totalRevenue)}</div>
    </div>
  </div>
</body>
</html>
  `
}

# Daily Report Email Setup Guide

## Overview
Your daily report system is ready! It will automatically send an email with all orders and bookings details every day.

## What You Need to Do

### 1. Set Up Resend (Free Email Service)

Resend offers 3,000 free emails per month, perfect for daily reports.

1. **Sign up for Resend**
   - Go to https://resend.com/signup
   - Create a free account

2. **Get Your API Key**
   - After signing in, go to https://resend.com/api-keys
   - Click "Create API Key"
   - Give it a name like "Daily Reports"
   - Copy the API key (starts with `re_`)

3. **Add Your Domain (Optional but Recommended)**
   - Go to https://resend.com/domains
   - Add your domain (e.g., yourbusiness.com)
   - Follow DNS setup instructions
   - OR use Resend's test domain: `onboarding@resend.dev`

### 2. Configure Environment Variables

Update your `.env` file with:

```env
REPORT_EMAIL=your-email@example.com
RESEND_API_KEY=re_your_actual_api_key_here
REPORT_FROM_EMAIL=reports@yourdomain.com
```

Replace:
- `your-email@example.com` - Your email where reports will be sent
- `re_your_actual_api_key_here` - Your Resend API key
- `reports@yourdomain.com` - Sender email (use your domain or `onboarding@resend.dev` for testing)

### 3. Deploy the Edge Function to Supabase

```bash
# Install Supabase CLI if you haven't
npm install -g supabase

# Login to Supabase
supabase login

# Link your project
supabase link --project-ref idvrnrvqvdzppvzbbtgj

# Deploy the function
supabase functions deploy daily-report

# Set the secrets (environment variables)
supabase secrets set RESEND_API_KEY=re_your_actual_api_key_here
supabase secrets set REPORT_EMAIL=your-email@example.com
supabase secrets set REPORT_FROM_EMAIL=reports@yourdomain.com
```

### 4. Set Up Daily Scheduling

You have two options:

#### Option A: GitHub Actions (Recommended - Free)

1. Create `.github/workflows/daily-report.yml` in your repository
2. Add a GitHub secret with your Supabase service role key
3. The workflow will run automatically every day

#### Option B: Cron Job Service (e.g., cron-job.org)

1. Go to https://cron-job.org (free)
2. Create an account
3. Add a new cron job:
   - URL: `https://idvrnrvqvdzppvzbbtgj.supabase.co/functions/v1/daily-report`
   - Schedule: Daily at your preferred time (e.g., 6:00 PM)
   - Method: POST
   - Headers: 
     - `Authorization: Bearer YOUR_SUPABASE_ANON_KEY`
     - `Content-Type: application/json`
   - Body: `{"email": "your-email@example.com"}`

### 5. Test the Function

Test manually first:

```bash
# Using curl
curl -X POST https://idvrnrvqvdzppvzbbtgj.supabase.co/functions/v1/daily-report \
  -H "Authorization: Bearer YOUR_SUPABASE_ANON_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email": "your-email@example.com"}'
```

Or test from Supabase Dashboard:
1. Go to Edge Functions in your Supabase dashboard
2. Find `daily-report` function
3. Click "Invoke" and add: `{"email": "your-email@example.com"}`

## What the Report Includes

The daily email report contains:

### Orders Section
- Total number of orders
- Total revenue from orders
- Breakdown by order status
- Breakdown by payment method
- List of recent orders with details

### Bookings Section
- Total number of service bookings
- Total revenue from bookings
- Breakdown by service type
- Breakdown by booking status
- List of recent bookings with details

### Summary
- Combined total daily revenue
- Professional HTML formatting
- Easy-to-read tables and statistics

## Troubleshooting

### Email Not Sending
- Check your Resend API key is correct
- Verify the sender email is verified in Resend
- Check Supabase function logs for errors

### No Data in Report
- Ensure orders and bookings exist in your database
- Check the date range logic in the function
- Verify database table names match your schema

### Function Deployment Issues
- Make sure Supabase CLI is installed and updated
- Verify you're linked to the correct project
- Check you have proper permissions

## Cost
- **Resend**: FREE for up to 3,000 emails/month (1 email per day = 30/month)
- **Supabase Edge Functions**: FREE for up to 500,000 invocations/month
- **GitHub Actions**: FREE for public repos, 2,000 minutes/month for private

## Next Steps

1. Sign up for Resend and get your API key
2. Update your `.env` file
3. Deploy the function to Supabase
4. Set up scheduling (GitHub Actions or cron-job.org)
5. Test it!

Let me know if you need help with any step!

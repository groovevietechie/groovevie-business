@echo off
echo Testing Daily Report Email...
echo.

curl -X POST https://idvrnrvqvdzppvzbbtgj.supabase.co/functions/v1/daily-report ^
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlkdnJucnZxdmR6cHB2emJidGdqIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQ4MzIzMTksImV4cCI6MjA4MDQwODMxOX0.JNi8HXhzk6UP9e32p1zaFi03NSy4zKdMTyZgHP8Hcuc" ^
  -H "Content-Type: application/json" ^
  -d "{\"email\": \"cifotifo@gmail.com\"}"

echo.
echo.
echo Check your email at cifotifo@gmail.com for the daily report!
pause

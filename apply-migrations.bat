@echo off
cd /d "D:\Project\ManagementApp\supabase"

echo Applying database migrations...
echo.
echo Using Supabase project: ebbxvguziftrpmreiqnu
echo.

:: Method 1: Using supabase CLI
echo Option 1: Using supabase CLI
echo  supabase db push
echo.
echo Option 2: Using the SQL editor
echo 1. Go to https://supabase.com/dashboard
echo 2. Navigate to your project: ebbxvguziftrpmreiqnu
echo 3. Click "SQL Editor" on the left
echo 4. Copy the contents of supabase/schema.sql
echo 5. Paste and run
echo.
echo Option 3: Using migrations folder
echo  supabase db reset

echo.
echo To use supabase CLI, ensure it's installed:
echo npm install -g supabase
echo
echo To run db reset:
cd /d "D:\Project\ManagementApp\supabase"
supabase db reset

pause
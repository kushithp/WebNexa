@echo off
cd /d "D:\Project\ManagementApp"

echo Initializing git repository...
git init

echo Adding all files...
git add .

echo Creating initial commit...
git commit -m "WebNexa monorepo initial setup"

echo Setting up GitHub remote...
echo "Please enter your GitHub personal access token when prompted:"
set /p GITHUB_TOKEN=

echo Adding GitHub remote...
git remote add origin https://github.com/kushithp/WebNexa.git

echo Setting up main branch...
git branch -M main

echo Pushing to GitHub...
git push -u origin main

echo Done!
pause
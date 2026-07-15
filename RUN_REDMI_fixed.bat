@echo off
title PhoneStock POS - Redmi Note 11
color 0A

echo ==========================================
echo 📱 PhoneStock POS - Redmi Note 11
echo ==========================================
echo.

echo 📁 Vérification du chemin Flutter...
set "FLUTTER_ROOT=C:\projet flutter\flutter"
set "PATH=%FLUTTER_ROOT%\bin;%PATH%"

echo.
echo ✅ Flutter configuré
echo 📁 Chemin : %FLUTTER_ROOT%
echo.

echo 🧹 Nettoyage du projet...
"%FLUTTER_ROOT%\bin\flutter.bat" clean

echo.
echo 🗑️ Suppression des caches...
rmdir /s /q .dart_tool 2>nul
rmdir /s /q build 2>nul
rmdir /s /q android\.gradle 2>nul
rmdir /s /q android\app\build 2>nul

echo.
echo 🗑️ Suppression du cache objective_c...
rmdir /s /q "C:\Users\Manaf de Fally\AppData\Local\Pub\Cache\hosted\pub.dev\objective_c-9.4.1" 2>nul

echo.
echo 📦 Installation des dépendances...
"%FLUTTER_ROOT%\bin\flutter.bat" pub get

echo.
echo 📱 Lancement sur Redmi Note 11...
echo ⏳ Veuillez patienter, la première compilation peut prendre 2-5 minutes...
echo.

"%FLUTTER_ROOT%\bin\flutter.bat" run -d 52567101

pause
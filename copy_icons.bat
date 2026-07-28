@echo off
echo Copying icons...

xcopy /Y /I "assets\icons\mipmap-hdpi\*" "android\app\src\main\res\mipmap-hdpi\"
xcopy /Y /I "assets\icons\mipmap-mdpi\*" "android\app\src\main\res\mipmap-mdpi\"
xcopy /Y /I "assets\icons\mipmap-xhdpi\*" "android\app\src\main\res\mipmap-xhdpi\"
xcopy /Y /I "assets\icons\mipmap-xxhdpi\*" "android\app\src\main\res\mipmap-xxhdpi\"
xcopy /Y /I "assets\icons\mipmap-xxxhdpi\*" "android\app\src\main\res\mipmap-xxxhdpi\"
xcopy /Y /I "assets\icons\mipmap-ldpi\*" "android\app\src\main\res\mipmap-ldpi\"

echo Done!





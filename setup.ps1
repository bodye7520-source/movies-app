# One-time setup for Windows (PowerShell): .\setup.ps1
$ErrorActionPreference = "Stop"

flutter create . --org com.example --project-name movies_app --platforms=android,ios
Remove-Item -Force -ErrorAction SilentlyContinue test\widget_test.dart

$manifest = "android\app\src\main\AndroidManifest.xml"
$text = Get-Content $manifest -Raw
if ($text -notmatch "android.permission.INTERNET") {
  $text = $text -replace "<application", "<uses-permission android:name=`"android.permission.INTERNET`"/>`n    <application"
  Set-Content -Path $manifest -Value $text
}

flutter pub get
dart run flutter_launcher_icons
Write-Host "Done. Run: flutter run"

Unicode true
!include "MUI2.nsh"
!define APPNAME "가디언즈 웹 품질 검사"
!define VER "6.23"
!define STAMP "20261204"
!define REGKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Guardians"
Name "${APPNAME} 업데이트"
OutFile "Guardians-Update-v${VER}-${STAMP}.exe"
InstallDir "$LOCALAPPDATA\Programs\Guardians"
InstallDirRegKey HKCU "Software\Guardians" "InstallDir"
RequestExecutionLevel user
SetCompressor /SOLID lzma
BrandingText "(주)솔리데오 · 가디언즈 업데이트 ${STAMP}"
VIProductVersion "6.23.0.0"
VIAddVersionKey "ProductName" "${APPNAME}"
VIAddVersionKey "FileVersion" "6.23.0"
VIAddVersionKey "CompanyName" "Solideo"
VIAddVersionKey "FileDescription" "${APPNAME} 업데이트"
!define MUI_ICON "setup_icon.ico"
!define MUI_ABORTWARNING
!define MUI_WELCOMEPAGE_TITLE "가디언즈 업데이트 (${STAMP})"
!define MUI_WELCOMEPAGE_TEXT "이미 설치한 가디언즈를 최신으로 바꿉니다.$\r$\n$\r$\n· 프로그램 · 크롬 확장 · KRDS 기준 파일만 바꿉니다.$\r$\n· 검사 기록 · 설정 · 예약 검사는 그대로 둡니다.$\r$\n· 실행 중인 가디언즈는 잠시 종료됩니다.$\r$\n$\r$\n이번 업데이트: 보안 정책(CSP)이 걸린 사이트 검사, 느린 사이트 대기, 접근성 검사가 막혀도 나머지 결과 제공."
!define MUI_DIRECTORYPAGE_TEXT_TOP "가디언즈가 설치된 폴더입니다. 보통은 그대로 [설치]를 누르면 됩니다.$\r$\nZIP판을 쓰신다면 압축을 푼 폴더(server.cjs가 있는 곳)를 고르세요. 맞는 폴더가 아니면 [설치] 버튼이 눌리지 않습니다."
!define MUI_FINISHPAGE_RUN
!define MUI_FINISHPAGE_RUN_TEXT "지금 가디언즈 실행"
!define MUI_FINISHPAGE_RUN_FUNCTION RunApp
!define MUI_FINISHPAGE_TEXT "업데이트를 마쳤습니다.$\r$\n$\r$\n크롬 확장을 쓰신다면 크롬을 완전히 껐다가 다시 켜 주세요."
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_LANGUAGE "Korean"

Function .onInit
  ReadRegStr $0 HKCU "${REGKEY}" "InstallLocation"
  StrCmp $0 "" +2 0
  StrCpy $INSTDIR $0
FunctionEnd

Function .onVerifyInstDir
  IfFileExists "$INSTDIR\server.cjs" +2 0
  Abort
FunctionEnd

Function RunApp
  ExecShell "" "$INSTDIR\START.bat"
FunctionEnd

Section "업데이트"
  ; 실행 중이면 먼저 종료
  IfFileExists "$INSTDIR\STOP.bat" 0 +2
  nsExec::Exec '"$INSTDIR\STOP.bat"'
  Sleep 2000
  SetOutPath "$INSTDIR"
  Delete "$INSTDIR\update-stamp.txt"
  File "app-update.zip"
  DetailPrint "프로그램 파일을 바꾸는 중…"
  StrCpy $1 "$SYSDIR\tar.exe"
  IfFileExists "$WINDIR\Sysnative\tar.exe" 0 +2
  StrCpy $1 "$WINDIR\Sysnative\tar.exe"
  nsExec::ExecToLog '"$1" -xf "$INSTDIR\app-update.zip" -C "$INSTDIR"'
  Pop $0
  IfFileExists "$INSTDIR\update-stamp.txt" unpacked 0
  DetailPrint "tar로 풀지 못해 PowerShell로 다시 시도합니다 (코드 $0)"
  nsExec::ExecToLog 'powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath \"$INSTDIR\app-update.zip\" -DestinationPath \"$INSTDIR\" -Force"'
  Pop $0
  IfFileExists "$INSTDIR\update-stamp.txt" unpacked 0
  MessageBox MB_ICONEXCLAMATION "프로그램 파일을 풀지 못했습니다. 기존 프로그램은 그대로입니다.$\r$\n설치 폴더의 app-update.zip을 마우스 오른쪽 › [압축 풀기]로 같은 폴더에 덮어써 풀어 주세요.$\r$\n$\r$\n$INSTDIR"
  Goto done
  unpacked:
  Delete "$INSTDIR\app-update.zip"
  ; 한글 이름 파일은 묶음 밖에서 직접
  SetOutPath "$INSTDIR\extension"
  File "설치안내.txt"
  SetOutPath "$INSTDIR"
  DetailPrint "업데이트 완료 (${STAMP})"
  done:
SectionEnd

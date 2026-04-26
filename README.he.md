# Claude Desktop RTL

Claude Desktop RTL הוא MVP ל־Windows שמפעיל את Claude Desktop עם תיקון RTL/BiDi לטקסט עברי שמשולב עם אנגלית.

זה לא מוצר של Anthropic ולא קשור רשמית ל־Anthropic. הכלי לא כולל את Claude Desktop עצמו ולא משנה את ההתקנה הרשמית ב־`C:\Program Files\WindowsApps`.

## מה הכלי עושה

- מוצא את ההתקנה המקומית הרשמית של Claude Desktop.
- מעתיק את תיקיית האפליקציה אל `%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected`.
- מזריק תיקון CSS לתוך העותק של `resources\app.asar`.
- מעדכן את מנגנון ה־integrity של Electron בתוך העותק של `Claude.exe`.
- מפעיל את העותק המוזרק.
- יוצר קיצור דרך בשולחן העבודה בשם `Claude Desktop RTL`.
- אם Claude הרשמי מתעדכן, הכלי מזהה את זה ובונה מחדש את העותק המוזרק.

## התקנה והרצה

הדרך הפשוטה:

```powershell
.\dist\ClaudeDesktopRTL.exe
```

הארטיפקט הנוכחי:

```text
dist/ClaudeDesktopRTL.exe
SHA256: B60C47129F1573B3F3BC6D2324B75F908EFF38051239A77920D8C2B6C5B9130C
```

ייתכן ש־Windows יציג אזהרת SmartScreen כי הקובץ עדיין לא חתום בחתימת קוד.

## שימוש דרך NPM

התקנה מה־tarball המקומי:

```powershell
npm install -g .\dist\claude-desktop-rtl-0.1.0.tgz
claude-rtl run
```

אחרי פרסום ל־npm:

```powershell
npx claude-desktop-rtl run
```

פקודות:

```powershell
claude-rtl run
claude-rtl install
claude-rtl status
claude-rtl reset
```

## בנייה

דרישות:

- Windows.
- Claude Desktop מותקן מקומית.
- Visual Studio Build Tools 2019 עם `ml64.exe`, `link.exe`, ו־Windows SDK `rc.exe`.
- PowerShell 7 מומלץ. Windows PowerShell משמש fallback.
- 7-Zip/tar נדרש רק לבניית חבילת NPM.

בניית כל הארטיפקטים:

```powershell
.\Build-ClaudeDesktopRTL-All.ps1
```

בניית EXE בלבד:

```powershell
.\Build-ClaudeDesktopRTL-NativeLauncher.ps1
```

בניית NPM tarball בלבד:

```powershell
.\Build-ClaudeDesktopRTL-Npm.ps1
```

## איך זה עובד

ה־EXE הוא launcher native קטן שמכיל בתוכו את סקריפטי ה־PowerShell והאייקון כ־Windows resources. בזמן הרצה הוא מחלץ אותם אל:

```text
%LOCALAPPDATA%\ClaudeDesktopRTL\Payload
```

אחר כך הוא מריץ את `ClaudeDesktopRTL-Portable.ps1`, שעושה את הפעולות הבאות:

1. מאתר את Claude Desktop הרשמי דרך Windows AppModel package registry.
2. מעתיק את תיקיית האפליקציה ל־`%LOCALAPPDATA%\ClaudeDesktopRTL\Claude-Injected`.
3. מזריק את תיקון ה־RTL לתוך העותק של `resources\app.asar`.
4. מעדכן את ה־Electron ASAR integrity resource בעותק של `Claude.exe`.
5. יוצר או מעדכן shortcut בשולחן העבודה.
6. מפעיל את Claude המוזרק דרך scheduled task של המשתמש הנוכחי.

ההתקנה הרשמית של Claude לא משתנה.

## מסמכים נוספים

- English README: [README.md](README.md)
- ארכיטקטורה: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- בדיקות: [docs/TESTING.md](docs/TESTING.md)
- אבטחה: [docs/SECURITY.md](docs/SECURITY.md)
- מודל איומים: [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md)
- תהליך Release: [docs/RELEASE.md](docs/RELEASE.md)

## מגבלות כרגע

- כרגע זה MVP ל־Windows בלבד.
- ה־EXE עדיין לא חתום.
- MSI עדיין לא נבנה.
- macOS דורש מימוש נפרד בגלל Gatekeeper, signing, quarantine ומבנה `.app`.
- התיקון תלוי במבנה הפנימי הנוכחי של Claude Desktop. אם Claude ישנו את ה־ASAR/build הפנימי, ייתכן שיהיה צריך לעדכן את הפאצ׳.

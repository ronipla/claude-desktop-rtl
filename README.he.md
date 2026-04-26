# Claude Desktop RTL

Claude Desktop RTL מפעיל את Claude Desktop עם תיקון RTL/BiDi לטקסט עברי שמשולב עם אנגלית.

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
SHA256: F17A52740B1C313382484A61220BA25D73EA6C2DACD5DC1A23F999E0BFCB0BF9
```

ייתכן ש־Windows יציג אזהרת SmartScreen כי הקובץ עדיין לא חתום בחתימת קוד.

## שימוש דרך NPM

התקנה מה־tarball המקומי:

```powershell
npm install -g .\dist\claude-desktop-rtl-0.1.0.tgz
claude-rtl run
```

אחרי פרסום ל־npm:

```bash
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
- Visual Studio Build Tools 2019 ומעלה עם `ml64.exe`, `link.exe`, ו־Windows SDK `rc.exe`.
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

## MVP ניסיוני ל־macOS

חבילת ה־NPM כוללת עכשיו runner ניסיוני ל־macOS:

```bash
npx claude-desktop-rtl run
```

ב־macOS הוא מנסה להעתיק את `Claude.app` אל `~/Applications/Claude Desktop RTL.app`, להזריק תיקון ל־`Contents/Resources/app.asar`, לבצע ad-hoc signing, ואז לפתוח את העותק.

זה עדיין לא נבדק על Mac אמיתי. פרטים: [docs/MACOS.md](docs/MACOS.md).

## מסמכים נוספים

- English README: [README.md](README.md)
- ארכיטקטורה: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- הפצה: [docs/DISTRIBUTION.md](docs/DISTRIBUTION.md)
- macOS: [docs/MACOS.md](docs/MACOS.md)
- בדיקות: [docs/TESTING.md](docs/TESTING.md)
- אבטחה: [docs/SECURITY.md](docs/SECURITY.md)
- מודל איומים: [docs/THREAT_MODEL.md](docs/THREAT_MODEL.md)
- תהליך Release: [docs/RELEASE.md](docs/RELEASE.md)

## מגבלות כרגע

- גרסת Windows EXE נבדקה. מסלול macOS דרך NPM הוא ניסיוני ועדיין לא נבדק על Mac אמיתי.
- ה־EXE עדיין לא חתום.
- MSI עדיין לא נבנה.
- גרסת macOS מסודרת כ־`.app`/`.dmg` עדיין תדרוש Developer ID signing ו־notarization.
- התיקון תלוי במבנה הפנימי הנוכחי של Claude Desktop. אם Claude ישנו את ה־ASAR/build הפנימי, ייתכן שיהיה צריך לעדכן את הפאצ׳.

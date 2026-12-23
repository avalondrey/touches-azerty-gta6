/*
  ZQSD VI | SafeBinds - ASI stub (VISE/Jaxe/Tequila mod folder)
  ----------------------------------------------------------------
  This ASI is a harmless marker: it logs that ZQSD SafeBinds is installed.
  It does NOT remap keys at runtime because GTA 6 PC forks (Jaxe/Vodka/Tequila/
  VictoryX/MiniXS) read key bindings from bindings.ini / controls.ini before play.
  The actual AZERTY remap is applied by Touches-AZERTY.cmd (choice 1) which patches
  those config files safely (backup + merge).

  Build (MinGW-w64):  x86_64-w64-mingw32-gcc -shared -Os -s -o ZQSD-SafeBinds.asi zqsd_safebinds_asi.c
  Build (MSVC):       cl /LD /O2 /Fe:ZQSD-SafeBinds.asi zqsd_safebinds_asi.c /link /EXPORT:DllMain

  Install: copy ZQSD-SafeBinds.asi into the fork's mods\ folder (Jaxe/Tequila load .asi/.dll from mods\).
  Source:  https://github.com/avalondrey/touches-azerty-gta6
*/
#include <windows.h>
#include <stdio.h>

static void log_line(const char *msg) {
    char path[MAX_PATH];
    DWORD n = GetModuleFileNameA(NULL, path, MAX_PATH);
    /* write log next to the game exe */
    char logpath[MAX_PATH];
    strcpy(logpath, path);
    char *slash = strrchr(logpath, '\\');
    if (!slash) slash = strrchr(logpath, '/');
    if (slash) { strcpy(slash + 1, "zqsd-safebinds.log"); }
    else { strcpy(logpath, "zqsd-safebinds.log"); }
    FILE *f = fopen(logpath, "a");
    if (f) { fputs(msg, f); fputs("\n", f); fclose(f); }
}

BOOL WINAPI DllMain(HINSTANCE hinst, DWORD reason, LPVOID reserved) {
    (void)hinst; (void)reserved;
    if (reason == DLL_PROCESS_ATTACH) {
        DisableThreadLibraryCalls(hinst);
        log_line("[ZQSD SafeBinds] v1.0.0 ASI loaded. AZERTY remap = apply via Touches-AZERTY.cmd (choice 1). https://github.com/avalondrey/touches-azerty-gta6");
    }
    return TRUE;
}

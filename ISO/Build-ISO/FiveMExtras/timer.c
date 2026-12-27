/* FivemOS-Timer.exe - asks Windows for the 0.5 ms timer and holds it for as long as it is open (by request).
 *
 * A program that is waiting only wakes up on a tick of Windows: one every 15.6 ms by default. A program can ask for
 * more, and FiveM already asks for 1 ms by itself. Since Windows 10 2004 only the programs that asked get faster ticks,
 * but those get the fastest value that any open program asked for (Microsoft, timeBeginPeriod). So this one asks for
 * 0.5 ms and then sleeps: the waits of FiveM, and of any other program that asks, get closer to the time they wanted.
 * It does not open, read or change any other program.
 *
 * 5070 (0.507 ms) and not 5000: at exactly 0.5 the second tick comes a hair too early, and a wait of 1 ms becomes
 * 1.5 ms; at 0.507 it becomes about 1.01 ms on most PCs (public measurements: valleyofdoom, PC-Tuning).
 *
 * The task "FiveM OS Timer" (tasks.ps1) opens it with Windows, as SYSTEM and without a window. When it is closed,
 * Windows goes back to the default right away.
 *
 * How it was built (Ubuntu, gcc-mingw-w64-x86-64-win32 13.2; the same two lines give the same file):
 *   x86_64-w64-mingw32-windres timer.rc timer-res.o
 *   x86_64-w64-mingw32-gcc -Os -s -nostdlib -mwindows -Wl,-e,Start -Wl,--no-insert-timestamp \
 *     -Wl,--disable-dynamicbase timer.c timer-res.o -lntdll -lkernel32 -o FivemOS-Timer.exe
 */
#include <windows.h>

NTSYSAPI LONG NTAPI NtSetTimerResolution(ULONG wanted, BOOLEAN set, PULONG current);   /* in units of 100 ns */

void Start(void)
{
    ULONG current;
    LONG status = NtSetTimerResolution(5070, TRUE, &current);
    if (status < 0) ExitProcess(status);   /* shows up as the last result of the task */
    for (;;) Sleep(INFINITE);
}

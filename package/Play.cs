using System;
using System.Diagnostics;
using System.IO;

// VIctory 8GB build launcher: a small menu that starts Play.ps1 (next to this exe, in the game folder).
class Play
{
    static int Run(string dir, string script, string extra)
    {
        var p = new ProcessStartInfo("powershell.exe",
            "-NoProfile -ExecutionPolicy Bypass -File \"" + Path.Combine(dir, script) + "\" " + extra);
        p.UseShellExecute = false;
        p.WorkingDirectory = dir;
        using (var x = Process.Start(p)) { x.WaitForExit(); return x.ExitCode; }
    }

    static int Main(string[] args)
    {
        string dir = AppDomain.CurrentDomain.BaseDirectory.TrimEnd((char)92);
        if (!File.Exists(Path.Combine(dir, "game_scarlett_master.exe")))
        {
            Console.WriteLine("Put Play.exe, Play.ps1 and victory.exe in the same folder as game_scarlett_master.exe.");
            Console.WriteLine("This folder: " + dir);
            Console.ReadKey();
            return 1;
        }
        string pick = args.Length > 0 ? args[0].ToLowerInvariant() : "";
        while (true)
        {
            if (pick == "")
            {
                Console.Clear();
                Console.WriteLine("VIctory 8GB build");
                Console.WriteLine();
                Console.WriteLine("  1  Play (fast: DLSS + frame generation if the NVIDIA files are installed)");
                Console.WriteLine("  2  Opening cutscene (faces and interiors load; no DLSS or frame generation)");
                Console.WriteLine("  3  Get NVIDIA's DLSS files (once, about 70 MB)");
                Console.WriteLine("  Q  Quit");
                Console.WriteLine();
                Console.Write("Choose: ");
                pick = (Console.ReadLine() ?? "q").Trim().ToLowerInvariant();
            }
            int code = 0;
            if (pick == "1" || pick == "play") code = Run(dir, "Play.ps1", "");
            else if (pick == "2" || pick == "cutscene") code = Run(dir, "Play.ps1", "-Cutscene");
            else if (pick == "3" || pick == "dlss") code = Run(dir, Path.Combine("scripts", "get-nvidia-sdks.ps1"), "");
            else return 0;
            Console.WriteLine();
            Console.WriteLine(code == 0 ? "Done. Press a key." : "Stopped with code " + code + ". Press a key.");
            Console.ReadKey();
            if (args.Length > 0) return code;
            pick = "";
        }
    }
}

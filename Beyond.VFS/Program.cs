using System;
using System.Collections.Generic;
using System.Text;

namespace Beyond.VFS
{
    class Program
    {
        static void Main(string[] args)
        {
            if (args.Length == 0)
            {
                Console.WriteLine("Usage: Beyond.VFS.dll <file> [outputDir]");
                Console.WriteLine("  file: .blc or .chk file to process");
                Console.WriteLine("  outputDir: optional output directory for extracted files");
                return;
            }

            var infile = args[0];
            var outfile = Path.ChangeExtension(infile, ".json");
            var ext = Path.GetExtension(infile);
            var outputDir = args.Length > 1 ? args[1] : null;
            var dump = new DumpRes();
            
            if (ext == ".blc")
            {
                dump.DumpBlc(infile, outfile);
            }
            else if (ext == ".chk")
            {
                dump.DumpChk(infile, outputDir);
            }
        }
    }
}

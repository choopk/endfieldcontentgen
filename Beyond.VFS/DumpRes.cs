using System;
using System.Collections.Generic;
using System.Text;
using Newtonsoft.Json;

namespace Beyond.VFS
{
    public class DumpRes
    {
        public void DumpBlc(string inFile, string outFile)
        {
            var indata = File.ReadAllBytes(inFile);
            var info = VFSUtils.DecryptCreateBlockGroupInfo(indata);
            var json = JsonConvert.SerializeObject(info, Formatting.Indented);

            File.WriteAllText(outFile, json);
            Console.WriteLine($"Dump {Path.GetFileName(inFile)} Success");
        }

        public void DumpChk(string inFile, string? outputDir)
        {
            var fileName = Path.GetFileNameWithoutExtension(inFile);
            var blcDir = Path.GetDirectoryName(inFile);
            if (string.IsNullOrEmpty(blcDir)) blcDir = Directory.GetCurrentDirectory();
            var dirName = new DirectoryInfo(blcDir).Name;
            var blcFile = Path.Combine(blcDir, dirName + ".json");
            if (!File.Exists(blcFile))
            {
                var altBlcFile = Path.Combine(blcDir, dirName + ".blc");
                if (File.Exists(altBlcFile))
                {
                    DumpBlc(altBlcFile, blcFile);
                }
                else
                {
                    Console.WriteLine($"dump blc first - expected: {blcFile}");
                    return;
                }
            }

            var json = File.ReadAllText(blcFile);
            var mainInfo = JsonConvert.DeserializeObject<VFBlockMainInfo>(json);
            foreach(var chunk in mainInfo.AllChunks)
            {
                if(chunk.Md5Name == fileName)
                {
                    foreach(var fvf in chunk.Files)
                    {
                        VFSFileReadStream.Read(fvf, blcDir, outputDir);
                    }
                }
            }
        }

    }
}

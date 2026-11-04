using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;

namespace Sahtecilik.ReaderScanner
{
    class Program
    {
        [DllImport("kernel32.dll", CharSet = CharSet.Auto, SetLastError = true)]
        public static extern bool SetDllDirectory(string lpPathName);

        static string[] possibleBinDirs = new string[]
        {
            @"C:\Program Files (x86)\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin",
            @"C:\Program Files\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin",
            @"C:\Program Files (x86)\3M\3M Page Reader",
            @"C:\Program Files\3M\3M Page Reader"
        };

        static string resolvedBinDir = null;

        static string FindSdkBinDir()
        {
            // 1. Standart Program Files yollarını kontrol et (Öncelikli)
            foreach (var dir in possibleBinDirs)
            {
                if (Directory.Exists(dir) && File.Exists(Path.Combine(dir, "MMMReaderDotNet40.dll")))
                {
                    return dir;
                }
            }

            // 2. Thales, Gemalto ve 3M ana klasörleri altında tüm sürümleri dinamik ara
            string[] baseRoots = new string[]
            {
                @"C:\Program Files (x86)\Thales\Gemalto Document Reader SDK",
                @"C:\Program Files\Thales\Gemalto Document Reader SDK",
                @"C:\Program Files (x86)\Gemalto\Document Reader SDK",
                @"C:\Program Files\Gemalto\Document Reader SDK",
                @"C:\Program Files (x86)\Thales",
                @"C:\Program Files\Thales",
                @"C:\Program Files (x86)\Gemalto",
                @"C:\Program Files\Gemalto",
                @"C:\Program Files (x86)\3M",
                @"C:\Program Files\3M",
                @"C:\Program Files (x86)\3M Cogent",
                @"C:\Program Files\3M Cogent",
                @"C:\3M",
                @"C:\Gemalto"
            };

            foreach (var root in baseRoots)
            {
                if (Directory.Exists(root))
                {
                    try
                    {
                        var files = Directory.GetFiles(root, "MMMReaderDotNet40.dll", SearchOption.AllDirectories);
                        if (files.Length > 0)
                        {
                            foreach (var f in files)
                            {
                                var d = Path.GetDirectoryName(f);
                                if (d.IndexOf("Bin", StringComparison.OrdinalIgnoreCase) >= 0)
                                    return d;
                            }
                            return Path.GetDirectoryName(files[0]);
                        }
                    }
                    catch { }
                }
            }

            // 3. Windows Kayıt Defteri (Registry) üzerinden dinamik kurulum yolu tespiti
            try
            {
                using (var key = Microsoft.Win32.Registry.LocalMachine.OpenSubKey(@"SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall"))
                {
                    if (key != null)
                    {
                        foreach (var sub in key.GetSubKeyNames())
                        {
                            using (var subKey = key.OpenSubKey(sub))
                            {
                                var disp = subKey?.GetValue("DisplayName") as string;
                                if (disp != null && (disp.IndexOf("Gemalto Document Reader", StringComparison.OrdinalIgnoreCase) >= 0 ||
                                                     disp.IndexOf("Thales Document Reader", StringComparison.OrdinalIgnoreCase) >= 0 ||
                                                     disp.IndexOf("3M Page Reader", StringComparison.OrdinalIgnoreCase) >= 0))
                                {
                                    var loc = subKey.GetValue("InstallLocation") as string;
                                    if (!string.IsNullOrEmpty(loc) && Directory.Exists(loc))
                                    {
                                        var bin = Path.Combine(loc, "Bin");
                                        if (File.Exists(Path.Combine(bin, "MMMReaderDotNet40.dll"))) return bin;
                                        if (File.Exists(Path.Combine(loc, "MMMReaderDotNet40.dll"))) return loc;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch { }

            // 4. Sunucuda harici kurulum yoksa, proje dizinindeki kütüphaneleri (App_Data/3M) kullan
            string appDir = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location) ?? AppDomain.CurrentDomain.BaseDirectory;
            string[] localDirs = new string[]
            {
                Path.Combine(appDir, "3M"),
                Path.Combine(appDir, "App_Data", "3M"),
                Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "3M"),
                Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "App_Data", "3M"),
                appDir
            };

            foreach (var dir in localDirs)
            {
                if (!string.IsNullOrEmpty(dir) && Directory.Exists(dir) && File.Exists(Path.Combine(dir, "MMMReaderDotNet40.dll")))
                {
                    return dir;
                }
            }

            return null;
        }

        [STAThread]
        static void Main(string[] args)
        {
            Console.OutputEncoding = Encoding.UTF8;

            resolvedBinDir = FindSdkBinDir();

            if (resolvedBinDir == null)
            {
                Console.WriteLine("{\"success\":false,\"message\":\"3M / Gemalto Reader SDK kütüphaneleri bulunamadı. Lütfen Thales/Gemalto Document Reader SDK kurulum dizinini kontrol ediniz.\"}");
                return;
            }

            try
            {
                SetDllDirectory(resolvedBinDir);
                string curPath = Environment.GetEnvironmentVariable("PATH") ?? "";
                Environment.SetEnvironmentVariable("PATH", resolvedBinDir + ";" + curPath);
            }
            catch { }

            AppDomain.CurrentDomain.AssemblyResolve += (sender, eventArgs) =>
            {
                var assemblyName = new AssemblyName(eventArgs.Name).Name;
                var targetPath = Path.Combine(resolvedBinDir, assemblyName + ".dll");
                if (File.Exists(targetPath))
                {
                    return Assembly.LoadFrom(targetPath);
                }
                return null;
            };

            Execute(args);
        }

        static void Execute(string[] args)
        {
            try
            {
                // 3M OutputWedgeSysTray donanım portunu meşgul ediyorsa geçici olarak durdur
                var runningWedges = System.Diagnostics.Process.GetProcessesByName("OutputWedgeSysTray");
                if (runningWedges.Length > 0)
                {
                    foreach (var p in runningWedges) { try { p.Kill(); } catch { } }
                    System.Threading.Thread.Sleep(500);
                }

                MMM.Readers.FullPage.Reader.EnableLogging(false, 0, 0, "ReaderScanner.log");

                var initRes = MMM.Readers.FullPage.Reader.Initialise(null, null, null, null, false, false);
                if (initRes != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                {
                    Console.WriteLine("{{\"success\":false,\"message\":\"Okuyucu başlatılamadı. Hata: {0}\"}}", initRes);
                    return;
                }

                // USB donanım el sıkışması ve hazır olma kontrolü (maks 3 saniye)
                bool isInit = false;
                for (int i = 0; i < 15; i++)
                {
                    if (MMM.Readers.FullPage.Reader.IsInitialised())
                    {
                        isInit = true;
                        break;
                    }
                    System.Threading.Thread.Sleep(200);
                }

                if (!isInit)
                {
                    MMM.Readers.ErrorCode lastErr = MMM.Readers.ErrorCode.NO_ERROR_OCCURRED;
                    string lastErrMsg = "";
                    try { MMM.Readers.FullPage.Reader.GetLastError(ref lastErr, ref lastErrMsg); } catch { }
                    string detail = !string.IsNullOrEmpty(lastErrMsg) ? " (" + lastErrMsg + ")" : "";
                    Console.WriteLine("{{\"success\":false,\"message\":\"Okuyucu donanımı bağlı değil veya başka bir uygulama tarafından meşgul.{0}\"}}", EscapeJsonString(detail));
                    return;
                }

                // Cihaz veri gönderme ve görsel yakalama ayarlarını kesinleştir (VIS, UV, IR, Fotoğraf)
                try
                {
                    MMM.Readers.FullPage.ReaderSettings settings;
                    if (MMM.Readers.FullPage.Reader.GetSettings(out settings) == MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                    {
                        // SSCODELINE(1) | SSVISIBLEIMAGE(2) | SSIRIMAGE(4) | SSUVIMAGE(8) | SSCOAXIMAGE(16) | SSPHOTOIMAGE(32) | SSSMARTCARD(8192)
                        var dataSend = settings.puDataToSend;
                        dataSend.send |= (0x000001 | 0x000002 | 0x000004 | 0x000008 | 0x000010 | 0x000020 | 0x002000);
                        dataSend.imageFormat = MMM.Readers.FullPage.ImageFormats.RTE_GDIPLUSBITMAP;
                        dataSend.enabled = 1;
                        settings.puDataToSend = dataSend;

                        var imgSet = settings.puImageSettings;
                        imgSet.faceFind = true;
                        imgSet.faceFindPassport = true;
                        settings.puImageSettings = imgSet;

                        MMM.Readers.FullPage.Reader.UpdateSettings(settings);
                    }
                }
                catch { }

                if (args.Length > 0 && args[0] == "--status")
                {
                    bool isDoc = MMM.Readers.FullPage.Reader.IsDocumentOnWindow();
                    MMM.Readers.FullPage.Reader.Shutdown();
                    Console.WriteLine("{{\"success\":true,\"isInitialised\":true,\"isDocumentOnWindow\":{0}}}", isDoc ? "true" : "false");
                    return;
                }

                // Belgenin okuyucu camına yerleştirilmesini bekle (maksimum 4 saniye payı)
                for (int waitDoc = 0; waitDoc < 16; waitDoc++)
                {
                    if (MMM.Readers.FullPage.Reader.IsDocumentOnWindow()) break;
                    System.Threading.Thread.Sleep(250);
                }

                var readRes = MMM.Readers.FullPage.Reader.ReadDocument();
                if (readRes != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                {
                    System.Threading.Thread.Sleep(400);
                    readRes = MMM.Readers.FullPage.Reader.ReadDocument();
                }

                if (readRes != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                {
                    MMM.Readers.FullPage.Reader.Shutdown();
                    Console.WriteLine("{{\"success\":false,\"message\":\"Belge okunamadı. Lütfen pasaportu veya kimliği okuyucu camına tam yerleştiriniz. ({0})\"}}", readRes);
                    return;
                }

                string visBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEVIS);
                string uvBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEUV);
                string irBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEIR);
                string photoBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEPHOTO);
                string coaxVisBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGECOAXVIS);

                // Eksik kalan katmanlar için doğrudan CaptureImage donanım tetiklemesi dene
                if (string.IsNullOrEmpty(visBase64))
                {
                    try
                    {
                        MMM.Readers.FullPage.Reader.CaptureImage(MMM.Readers.FullPage.DataType.CD_IMAGEVIS, MMM.Readers.FullPage.ImageFormats.RTE_GDIPLUSBITMAP, 0, true, false, true);
                        visBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEVIS);
                    }
                    catch { }
                }
                if (string.IsNullOrEmpty(uvBase64))
                {
                    try
                    {
                        MMM.Readers.FullPage.Reader.CaptureImage(MMM.Readers.FullPage.DataType.CD_IMAGEUV, MMM.Readers.FullPage.ImageFormats.RTE_GDIPLUSBITMAP, 0, true, false, true);
                        uvBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEUV);
                    }
                    catch { }
                }
                if (string.IsNullOrEmpty(irBase64))
                {
                    try
                    {
                        MMM.Readers.FullPage.Reader.CaptureImage(MMM.Readers.FullPage.DataType.CD_IMAGEIR, MMM.Readers.FullPage.ImageFormats.RTE_GDIPLUSBITMAP, 0, true, false, true);
                        irBase64 = GetImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEIR);
                    }
                    catch { }
                }

                string docType = "";
                string line1 = "";
                string line2 = "";
                string line3 = "";

                object codelineObj = null;
                if (MMM.Readers.FullPage.Reader.GetData(MMM.Readers.FullPage.DataType.CD_CODELINE_DATA, ref codelineObj) == MMM.Readers.ErrorCode.NO_ERROR_OCCURRED && codelineObj != null)
                {
                    try
                    {
                        var cl = (MMM.Readers.CodelineData)codelineObj;
                        docType = cl.DocType ?? "";
                        line1 = cl.Line1 ?? "";
                        line2 = cl.Line2 ?? "";
                        line3 = cl.Line3 ?? "";
                    }
                    catch { }
                }

                MMM.Readers.FullPage.Reader.Shutdown();

                if (string.IsNullOrEmpty(visBase64) && string.IsNullOrEmpty(line1))
                {
                    Console.WriteLine("{\"success\":false,\"message\":\"3M optik okuyucu camında belge veya görüntü algılanamadı. Lütfen pasaportu camın üzerine tam yerleştiriniz.\"}");
                    return;
                }

                var sb = new StringBuilder();
                sb.Append("{");
                sb.Append("\"success\":true,");
                sb.AppendFormat("\"docType\":{0},", EscapeJson(docType));
                sb.AppendFormat("\"line1\":{0},", EscapeJson(line1));
                sb.AppendFormat("\"line2\":{0},", EscapeJson(line2));
                sb.AppendFormat("\"line3\":{0},", EscapeJson(line3));
                sb.AppendFormat("\"visBase64\":{0},", EscapeJson(visBase64));
                sb.AppendFormat("\"uvBase64\":{0},", EscapeJson(uvBase64));
                sb.AppendFormat("\"irBase64\":{0},", EscapeJson(irBase64));
                sb.AppendFormat("\"photoBase64\":{0},", EscapeJson(photoBase64));
                sb.AppendFormat("\"coaxVisBase64\":{0}", EscapeJson(coaxVisBase64));
                sb.Append("}");

                Console.WriteLine(sb.ToString());
            }
            catch (Exception ex)
            {
                try { MMM.Readers.FullPage.Reader.Shutdown(); } catch { }
                Console.WriteLine("{{\"success\":false,\"message\":\"Hata: {0}\",\"stack\":\"{1}\"}}", EscapeJsonString(ex.Message), EscapeJsonString(ex.ToString()));
            }
        }

        static string GetImageBase64(MMM.Readers.FullPage.DataType dt)
        {
            try
            {
                object data = null;
                var res = MMM.Readers.FullPage.Reader.GetData(dt, ref data);
                if (res != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED || data == null)
                {
                    // İkinci şans: Doğrudan CaptureImage ile zorla
                    try
                    {
                        MMM.Readers.FullPage.Reader.CaptureImage(dt, MMM.Readers.FullPage.ImageFormats.RTE_GDIPLUSBITMAP, 0, true, false, true);
                        res = MMM.Readers.FullPage.Reader.GetData(dt, ref data);
                    }
                    catch { }
                }

                if (data is Bitmap bmp)
                {
                    using (var ms = new MemoryStream())
                    {
                        var encoder = GetEncoder(ImageFormat.Jpeg);
                        var encParams = new EncoderParameters(1);
                        encParams.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 88L);
                        bmp.Save(ms, encoder, encParams);
                        return Convert.ToBase64String(ms.ToArray());
                    }
                }
                else if (data is byte[] bArr && bArr.Length > 0)
                {
                    try
                    {
                        using (var inMs = new MemoryStream(bArr))
                        using (var b = new Bitmap(inMs))
                        using (var outMs = new MemoryStream())
                        {
                            var encoder = GetEncoder(ImageFormat.Jpeg);
                            var encParams = new EncoderParameters(1);
                            encParams.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 88L);
                            b.Save(outMs, encoder, encParams);
                            return Convert.ToBase64String(outMs.ToArray());
                        }
                    }
                    catch
                    {
                        return Convert.ToBase64String(bArr);
                    }
                }
            }
            catch { }
            return "";
        }

        static ImageCodecInfo GetEncoder(ImageFormat format)
        {
            ImageCodecInfo[] codecs = ImageCodecInfo.GetImageDecoders();
            foreach (ImageCodecInfo codec in codecs)
            {
                if (codec.FormatID == format.Guid)
                {
                    return codec;
                }
            }
            return null;
        }

        static string EscapeJson(string s)
        {
            if (s == null) return "null";
            return "\"" + EscapeJsonString(s) + "\"";
        }

        static string EscapeJsonString(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("\\", "\\\\")
                    .Replace("\"", "\\\"")
                    .Replace("\r", "\\r")
                    .Replace("\n", "\\n")
                    .Replace("\t", "\\t");
        }
    }
}

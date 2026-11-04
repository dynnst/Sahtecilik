using System;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Net;
using System.Reflection;
using System.ServiceProcess;
using System.Text;
using System.Threading;

namespace Sahtecilik.ReaderBridge
{
    class Program
    {
        private const int Port = 41102;
        private static HttpListener _listener;
        private static bool _isRunning = true;
        private static string _resolved3mBinDir = null;

        static void Main(string[] args)
        {
            EnsureAutoStartInstalled();
            RegisterProtocolInHkcu();
            KillConflictingWedges();

            if (!Environment.UserInteractive)
            {
                ServiceBase.Run(new EgmBridgeService());
                return;
            }

            bool createdNew;
            using (var mutex = new Mutex(true, "EgmReaderBridgeSingleInstanceMutex", out createdNew))
            {
                if (!createdNew)
                {
                    // Başka bir EgmReaderBridge örneği zaten arka planda çalışıyor!
                    return;
                }
            Console.OutputEncoding = Encoding.UTF8;
            Console.Title = "EGM Optik Okuyucu Köprüsü (3M / Regula) - Port " + Port;

            Console.WriteLine("====================================================================");
            Console.WriteLine("  EGM ADLİ BELGE VE PASAPORT İNCELEME SİSTEMİ");
            Console.WriteLine("  Masaüstü Optik Okuyucu Donanım Köprüsü (3M & Regula)");
            Console.WriteLine("====================================================================");

            _resolved3mBinDir = Find3mSdkBinDir();
            if (_resolved3mBinDir != null)
            {
                Console.WriteLine("  [✓] 3M / Gemalto / Thales SDK Dizini: " + _resolved3mBinDir);
                AppDomain.CurrentDomain.AssemblyResolve += (s, e) =>
                {
                    try
                    {
                        var name = new AssemblyName(e.Name).Name;
                        var p = Path.Combine(_resolved3mBinDir, name + ".dll");
                        if (File.Exists(p)) return Assembly.LoadFrom(p);
                    }
                    catch { }
                    return null;
                };
            }
            else
            {
                Console.WriteLine("  [!] 3M SDK bu bilgisayarda bulunamadı.");
            }

            // Regula kontrolü
            bool hasRegula = false;
            try
            {
                Type t = Type.GetTypeFromProgID("READERDEMO.RegulaReader");
                if (t == null) t = Type.GetTypeFromCLSID(new Guid("F4E2014F-3E2A-4FCF-BA56-EB86B73F30FB"));
                hasRegula = (t != null);
            }
            catch { }
            Console.WriteLine(hasRegula ? "  [✓] Regula SDK (COM): Kurulu ve Hazır" : "  [!] Regula SDK bulunamadı.");

            Console.WriteLine("--------------------------------------------------------------------");

            StartHttpServer();

            Console.WriteLine("  [🟢 AKTİF] Köprü http://127.0.0.1:" + Port + "/ adresinde dinleniyor.");
            Console.WriteLine("  Merkezi sunucudaki web sayfası (76 vb.) masanızdaki okuyucuya doğrudan erişebilir.");
            Console.WriteLine("  (Bu pencereyi simge durumuna küçültebilirsiniz. Çıkmak için 'Q' veya Ctrl+C basınız.)");
            Console.WriteLine("====================================================================");

            while (_isRunning)
            {
                try
                {
                    if (Console.IsInputRedirected)
                    {
                        Thread.Sleep(2000);
                        continue;
                    }
                    var key = Console.ReadKey(true);
                    if (key.Key == ConsoleKey.Q)
                    {
                        _isRunning = false;
                        break;
                    }
                }
                catch
                {
                    // Arka planda konsolsuz (silent background daemon) çalışırken
                    Thread.Sleep(2000);
                }
            }

            StopHttpServer();
            }
        }

        private static void StartHttpServer()
        {
            try
            {
                _listener = new HttpListener();
                _listener.Prefixes.Add("http://127.0.0.1:" + Port + "/");
                _listener.Prefixes.Add("http://localhost:" + Port + "/");
                _listener.Start();

                var thread = new Thread(ListenLoop) { IsBackground = true };
                thread.Start();
            }
            catch (Exception ex)
            {
                Console.WriteLine("  [X] HTTP Dinleyici başlatılamadı: " + ex.Message);
            }
        }

        internal static void StartServiceMode()
        {
            try
            {
                _resolved3mBinDir = Find3mSdkBinDir();
                if (_resolved3mBinDir != null)
                {
                    AppDomain.CurrentDomain.AssemblyResolve += (s, e) =>
                    {
                        try
                        {
                            var name = new AssemblyName(e.Name).Name;
                            var p = Path.Combine(_resolved3mBinDir, name + ".dll");
                            if (File.Exists(p)) return Assembly.LoadFrom(p);
                        }
                        catch { }
                        return null;
                    };
                }
                StartHttpServer();
            }
            catch { }
        }

        internal static void StopServiceMode()
        {
            _isRunning = false;
            StopHttpServer();
        }

        private static void StopHttpServer()
        {
            try
            {
                _listener?.Stop();
                _listener?.Close();
            }
            catch { }
        }

        private static void ListenLoop()
        {
            while (_isRunning && _listener != null && _listener.IsListening)
            {
                try
                {
                    var ctx = _listener.GetContext();
                    ThreadPool.QueueUserWorkItem((state) => HandleRequest((HttpListenerContext)state), ctx);
                }
                catch
                {
                    if (!_isRunning) break;
                }
            }
        }

        private static void HandleRequest(HttpListenerContext ctx)
        {
            var req = ctx.Request;
            var resp = ctx.Response;

            // CORS Başlıkları (Merkezi sunucu 10.7.202.76 vb. tarayıcıdan yerel köprüye erişebilsin)
            resp.AddHeader("Access-Control-Allow-Origin", "*");
            resp.AddHeader("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
            resp.AddHeader("Access-Control-Allow-Headers", "Content-Type, Accept, Authorization");
            resp.AddHeader("Access-Control-Allow-Private-Network", "true");
            resp.AddHeader("Cache-Control", "no-cache, no-store, must-revalidate");

            if (req.HttpMethod.Equals("OPTIONS", StringComparison.OrdinalIgnoreCase))
            {
                resp.StatusCode = 200;
                resp.Close();
                return;
            }

            string rawPath = (req.Url.AbsolutePath ?? "/").ToLowerInvariant();
            string responseJson = "";

            try
            {
                if (rawPath.Contains("status"))
                {
                    responseJson = "{\"success\":true,\"isRunning\":true,\"message\":\"EGM Optik Okuyucu Köprüsü Aktif\",\"port\":" + Port + "}";
                }
                else
                {
                    // Scan isteği
                    string requestedDevice = req.QueryString["device"] ?? "auto";
                    responseJson = PerformScan(requestedDevice);
                }
            }
            catch (Exception ex)
            {
                responseJson = "{\"success\":false,\"message\":\"Köprü tarama hatası: " + EscapeJsonString(ex.Message) + "\"}";
            }

            try
            {
                byte[] buffer = Encoding.UTF8.GetBytes(responseJson);
                resp.ContentType = "application/json; charset=utf-8";
                resp.ContentLength64 = buffer.Length;
                resp.StatusCode = 200;
                resp.OutputStream.Write(buffer, 0, buffer.Length);
                resp.OutputStream.Flush();
            }
            catch { }
            finally
            {
                try { resp.Close(); } catch { }
            }
        }

        private static readonly object _scanLock = new object();

        private static string PerformScan(string requestedDevice)
        {
            lock (_scanLock)
            {
                Console.WriteLine("\n[" + DateTime.Now.ToString("HH:mm:ss") + "] Tarama isteği alındı (Talep: " + requestedDevice + ")...");

                // 1. Önce 3M / Gemalto / Thales donanımını dene
                if (requestedDevice == "3m" || requestedDevice == "auto")
                {
                    if (_resolved3mBinDir != null)
                    {
                        string res3m = TryScan3M();
                        if (!string.IsNullOrEmpty(res3m) && res3m.Contains("\"success\":true"))
                        {
                            Console.WriteLine("  -> 3M Cihazından başarıyla okundu!");
                            return res3m;
                        }
                    }
                }

                // 2. Ardından Regula Document Reader dene
                if (requestedDevice == "regula" || requestedDevice == "auto")
                {
                    string resRegula = TryScanRegula();
                    if (!string.IsNullOrEmpty(resRegula) && resRegula.Contains("\"success\":true"))
                    {
                        Console.WriteLine("  -> Regula Cihazından başarıyla okundu!");
                        return resRegula;
                    }
                }

                Console.WriteLine("  -> Cihazdan görüntü alınamadı.");
                return "{\"success\":false,\"message\":\"Masanızdaki 3M veya Regula optik okuyucudan veri alınamadı. Lütfen belgenin okuyucu camına düzgün yerleştirildiğinden ve cihazın açık olduğundan emin olunuz.\"}";
            }
        }

        private static void KillConflictingWedges()
        {
            try
            {
                foreach (var p in Process.GetProcesses())
                {
                    try
                    {
                        string name = p.ProcessName.ToLowerInvariant();
                        if (name.Contains("outputwedge") || (name.Contains("wedge") && !name.Contains("bridge")))
                        {
                            p.Kill();
                        }
                    }
                    catch { }
                }
            }
            catch { }
        }

        private static string TryScan3M()
        {
            try
            {
                // 3M OutputWedge donanım portunu meşgul ediyorsa veya hata popup'ı verdiyse kapat
                KillConflictingWedges();
                Thread.Sleep(350);

                try
                {
                    MMM.Readers.FullPage.Reader.EnableLogging(false, 0, 0, "ReaderBridge.log");
                    var initRes = MMM.Readers.FullPage.Reader.Initialise(null, null, null, null, false, false);
                    if (initRes != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                    {
                        return null;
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
                        Thread.Sleep(200);
                    }

                    if (!isInit) return null;

                    // Cihaz veri gönderme ve görsel yakalama ayarlarını kesinleştir (VIS, UV, IR, Fotoğraf)
                    try
                    {
                        MMM.Readers.FullPage.ReaderSettings settings;
                        if (MMM.Readers.FullPage.Reader.GetSettings(out settings) == MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                        {
                            var dataSend = settings.puDataToSend;
                            dataSend.send |= (0x000001 | 0x000002 | 0x000004 | 0x000008 | 0x000010 | 0x000020 | 0x002000);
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

                    // Belgenin okuyucu camına yerleştirilmesini bekle (maksimum 4 saniye payı)
                    for (int waitDoc = 0; waitDoc < 16; waitDoc++)
                    {
                        if (MMM.Readers.FullPage.Reader.IsDocumentOnWindow()) break;
                        Thread.Sleep(250);
                    }

                    var readRes = MMM.Readers.FullPage.Reader.ReadDocument();
                    if (readRes != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                    {
                        Thread.Sleep(400);
                        readRes = MMM.Readers.FullPage.Reader.ReadDocument();
                    }

                    if (readRes != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED)
                    {
                        MMM.Readers.FullPage.Reader.Shutdown();
                        return "{\"success\":false,\"message\":\"3M cihazı belgeyi algılayamadı. Lütfen pasaportu veya kimliği okuyucu camına tam yerleştiriniz.\"}";
                    }

                    string visBase64 = Get3mImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEVIS);
                    string uvBase64 = Get3mImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEUV);
                    string irBase64 = Get3mImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEIR);
                    string photoBase64 = Get3mImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGEPHOTO);
                    string coaxVisBase64 = Get3mImageBase64(MMM.Readers.FullPage.DataType.CD_IMAGECOAXVIS);

                    string docType = "", line1 = "", line2 = "", line3 = "";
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

                    // Filigran ve Mikrobaskı katmanlarını türet
                    string watermarkBase64 = ExtractWatermark(visBase64, irBase64, coaxVisBase64);
                    string microBase64 = ExtractMicroprint(visBase64);

                    var sb = new StringBuilder();
                    sb.Append("{");
                    sb.Append("\"success\":true,");
                    sb.Append("\"deviceName\":\"3M Cogent / Gemalto (Masaüstü)\",");
                    sb.AppendFormat("\"docType\":{0},", EscapeJson(docType));
                    sb.AppendFormat("\"line1\":{0},", EscapeJson(line1));
                    sb.AppendFormat("\"line2\":{0},", EscapeJson(line2));
                    sb.AppendFormat("\"line3\":{0},", EscapeJson(line3));
                    sb.AppendFormat("\"visBase64\":{0},", EscapeJson(visBase64));
                    sb.AppendFormat("\"uvBase64\":{0},", EscapeJson(uvBase64));
                    sb.AppendFormat("\"irBase64\":{0},", EscapeJson(irBase64));
                    sb.AppendFormat("\"watermarkBase64\":{0},", EscapeJson(watermarkBase64));
                    sb.AppendFormat("\"microBase64\":{0},", EscapeJson(microBase64));
                    sb.AppendFormat("\"photoBase64\":{0},", EscapeJson(photoBase64));
                    sb.AppendFormat("\"coaxVisBase64\":{0}", EscapeJson(coaxVisBase64));
                    sb.Append("}");

                    return sb.ToString();
                }
                finally
                {
                    // OutputWedge'i ASLA yeniden başlatmıyoruz.
                    // OutputWedgeSysTray kamerayı ele geçirmeye çalıştığında 536870916 ("Camera driver returned an error code")
                    // hatasını verip ekrana popup açar ve sonraki taramaları kilitler.
                }
            }
            catch
            {
                try { MMM.Readers.FullPage.Reader.Shutdown(); } catch { }
                return null;
            }
        }

        private static string Get3mImageBase64(MMM.Readers.FullPage.DataType dt)
        {
            try
            {
                object data = null;
                var res = MMM.Readers.FullPage.Reader.GetData(dt, ref data);
                if (res != MMM.Readers.ErrorCode.NO_ERROR_OCCURRED || data == null)
                {
                    return "";
                }

                if (data is Bitmap bmp)
                {
                    using (var ms = new MemoryStream())
                    {
                        var encoder = GetEncoder(ImageFormat.Jpeg);
                        if (encoder != null)
                        {
                            var encParams = new EncoderParameters(1);
                            encParams.Param[0] = new EncoderParameter(System.Drawing.Imaging.Encoder.Quality, 88L);
                            bmp.Save(ms, encoder, encParams);
                        }
                        else
                        {
                            bmp.Save(ms, ImageFormat.Jpeg);
                        }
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
                            b.Save(outMs, ImageFormat.Jpeg);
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

        private static string TryScanRegula()
        {
            dynamic rr = null;
            try
            {
                // Zombileri temizle
                try
                {
                    foreach (var z in Process.GetProcessesByName("READERDEMO")) { try { z.Kill(); z.WaitForExit(600); } catch { } }
                }
                catch { }

                Type comType = Type.GetTypeFromProgID("READERDEMO.RegulaReader");
                if (comType == null) comType = Type.GetTypeFromCLSID(new Guid("F4E2014F-3E2A-4FCF-BA56-EB86B73F30FB"));
                if (comType == null) return null;

                rr = Activator.CreateInstance(comType);
                if (rr == null) return null;

                try
                {
                    rr.InBackground = true;
                    rr.DoHideMinimized = true;
                    rr.DoShowStatusBar = false;
                    rr.DoShowMenuToolbars = false;
                    rr.DoShowShortResults = false;
                    rr.MinimizeOnRun = true;
                    rr.ShowTrayIcon = false;
                    rr.DoSound = false;
                    rr.DoReceiveImages = true;
                    rr.DoReceiveAllScannedImages = true;
                    rr.DoMRZOCR = true;
                    rr.DoVisualOCR = true;
                    rr.DoGraphics = true;
                    rr.DoAuthenticity = true;
                    rr.Connect();
                }
                catch { }

                bool connected = false;
                try { connected = (bool)rr.Connected; } catch { }
                if (!connected) return null;

                rr.GetImages();

                int waited = 0;
                while (waited < 12000)
                {
                    bool isBusy = false;
                    try { isBusy = (bool)rr.IsBusy; } catch { }
                    if (!isBusy) break;
                    Thread.Sleep(200);
                    waited += 200;
                }

                string visBase64 = "", uvBase64 = "", irBase64 = "", photoBase64 = "", coaxVisBase64 = "";
                string line1 = "", line2 = "", line3 = "";

                try
                {
                    int imgCount = 0;
                    try { imgCount = (int)rr.ImagesCount; } catch { }
                    for (int i = 0; i < imgCount; i++)
                    {
                        try
                        {
                            int light = (int)rr.ImageLight(i);
                            int page = 0;
                            try { page = (int)rr.ImagePage(i); } catch { }
                            if (page != 0) continue;

                            string b64 = "";
                            try
                            {
                                object rawData = rr.Image(i);
                                if (rawData is byte[] bArr) b64 = Convert.ToBase64String(bArr);
                            }
                            catch { }

                            if (!string.IsNullOrEmpty(b64))
                            {
                                if ((light == 6 || (light & 0x06) != 0 || (light & 0x802000) != 0) && string.IsNullOrEmpty(visBase64)) visBase64 = b64;
                                else if ((light == 128 || (light & 0x80) != 0) && string.IsNullOrEmpty(uvBase64)) uvBase64 = b64;
                                else if ((light == 24 || (light & 0x18) != 0 || (light & 0x1001040) != 0) && string.IsNullOrEmpty(irBase64)) irBase64 = b64;
                                else if ((light == 8 || (light & 0x0C00) != 0) && string.IsNullOrEmpty(coaxVisBase64)) coaxVisBase64 = b64;
                                else if (string.IsNullOrEmpty(visBase64)) visBase64 = b64;
                            }
                        }
                        catch { }
                    }
                }
                catch { }

                // Fallback 1: GetReaderFileImage
                if (string.IsNullOrEmpty(visBase64))
                {
                    try
                    {
                        for (int i = 0; i < 20; i++)
                        {
                            try
                            {
                                byte[] imgBytes = (byte[])rr.GetReaderFileImage(i);
                                int light = (int)rr.CheckReaderImageLight(i);
                                if (imgBytes != null && imgBytes.Length > 0)
                                {
                                    string b64 = Convert.ToBase64String(imgBytes);
                                    if (((light & 0x06) != 0 || (light & 0x802000) != 0) && string.IsNullOrEmpty(visBase64)) visBase64 = b64;
                                    else if ((light & 0x80) != 0 && string.IsNullOrEmpty(uvBase64)) uvBase64 = b64;
                                    else if (((light & 0x18) != 0 || (light & 0x1001040) != 0) && string.IsNullOrEmpty(irBase64)) irBase64 = b64;
                                    else if ((light & 0x0C00) != 0 && string.IsNullOrEmpty(coaxVisBase64)) coaxVisBase64 = b64;
                                    else if (string.IsNullOrEmpty(visBase64)) visBase64 = b64;
                                }
                            }
                            catch { }
                        }
                    }
                    catch { }
                }

                // Fallback 2: Regula Scans Disk Klasörleri
                if (string.IsNullOrEmpty(visBase64))
                {
                    try
                    {
                        string[] scanDirs = new string[]
                        {
                            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Regula\Document Reader SDK\Scans"),
                            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData), @"Regula\Document Reader SDK\Scans"),
                            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments), @"Regula\Scans"),
                            @"C:\Regula\Scans",
                            @"C:\RegulaScans"
                        };
                        foreach (var sDir in scanDirs)
                        {
                            if (Directory.Exists(sDir))
                            {
                                var files = new DirectoryInfo(sDir).GetFiles("*.*", SearchOption.AllDirectories)
                                    .Where(f => (DateTime.UtcNow - f.LastWriteTimeUtc).TotalMinutes < 3)
                                    .OrderByDescending(f => f.LastWriteTimeUtc)
                                    .ToList();
                                foreach (var f in files)
                                {
                                    string name = f.Name.ToLowerInvariant();
                                    if ((name.Contains("vis") || name.Contains("white") || name.Contains("color")) && string.IsNullOrEmpty(visBase64))
                                        visBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                                    else if (name.Contains("uv") && string.IsNullOrEmpty(uvBase64))
                                        uvBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                                    else if (name.Contains("ir") && string.IsNullOrEmpty(irBase64))
                                        irBase64 = Convert.ToBase64String(File.ReadAllBytes(f.FullName));
                                }
                                if (!string.IsNullOrEmpty(visBase64)) break;
                            }
                        }
                    }
                    catch { }
                }

                // Fotoğraf
                try
                {
                    object pData = rr.Photo;
                    if (pData is byte[] pb && pb.Length > 0) photoBase64 = Convert.ToBase64String(pb);
                }
                catch { }

                // MRZ
                try
                {
                    line1 = (string)rr.MRZLine1 ?? "";
                    line2 = (string)rr.MRZLine2 ?? "";
                    line3 = (string)rr.MRZLine3 ?? "";
                }
                catch { }

                try { rr.Disconnect(); } catch { }

                if (string.IsNullOrEmpty(visBase64) && string.IsNullOrEmpty(line1)) return null;

                string watermarkBase64 = ExtractWatermark(visBase64, irBase64, coaxVisBase64);
                string microBase64 = ExtractMicroprint(visBase64);

                var sb = new StringBuilder();
                sb.Append("{");
                sb.Append("\"success\":true,");
                sb.Append("\"deviceName\":\"Regula Document Reader (Masaüstü)\",");
                sb.AppendFormat("\"docType\":{0},", EscapeJson("Umuma Mahsus Pasaport"));
                sb.AppendFormat("\"line1\":{0},", EscapeJson(line1));
                sb.AppendFormat("\"line2\":{0},", EscapeJson(line2));
                sb.AppendFormat("\"line3\":{0},", EscapeJson(line3));
                sb.AppendFormat("\"visBase64\":{0},", EscapeJson(visBase64));
                sb.AppendFormat("\"uvBase64\":{0},", EscapeJson(uvBase64));
                sb.AppendFormat("\"irBase64\":{0},", EscapeJson(irBase64));
                sb.AppendFormat("\"watermarkBase64\":{0},", EscapeJson(watermarkBase64));
                sb.AppendFormat("\"microBase64\":{0},", EscapeJson(microBase64));
                sb.AppendFormat("\"photoBase64\":{0},", EscapeJson(photoBase64));
                sb.AppendFormat("\"coaxVisBase64\":{0}", EscapeJson(coaxVisBase64));
                sb.Append("}");

                return sb.ToString();
            }
            catch
            {
                try { if (rr != null) rr.Disconnect(); } catch { }
                return null;
            }
        }

        private static string ExtractWatermark(string visBase64, string irBase64, string coaxBase64)
        {
            try
            {
                string src = !string.IsNullOrEmpty(coaxBase64) ? coaxBase64 : (!string.IsNullOrEmpty(irBase64) ? irBase64 : visBase64);
                if (string.IsNullOrEmpty(src)) return null;

                using (var ms = new MemoryStream(Convert.FromBase64String(src)))
                using (var bmp = new Bitmap(ms))
                {
                    using (var result = new Bitmap(bmp.Width, bmp.Height, PixelFormat.Format24bppRgb))
                    using (var g = Graphics.FromImage(result))
                    {
                        var cm = new ColorMatrix(new float[][]
                        {
                            new float[] { 1.6f, 0, 0, 0, 0 },
                            new float[] { 0, 1.6f, 0, 0, 0 },
                            new float[] { 0, 0, 1.6f, 0, 0 },
                            new float[] { 0, 0, 0, 1, 0 },
                            new float[] { -0.3f, -0.3f, -0.3f, 0, 1 }
                        });
                        var ia = new ImageAttributes();
                        ia.SetColorMatrix(cm);
                        g.DrawImage(bmp, new Rectangle(0, 0, bmp.Width, bmp.Height), 0, 0, bmp.Width, bmp.Height, GraphicsUnit.Pixel, ia);

                        using (var outMs = new MemoryStream())
                        {
                            result.Save(outMs, ImageFormat.Jpeg);
                            return Convert.ToBase64String(outMs.ToArray());
                        }
                    }
                }
            }
            catch { }
            return null;
        }

        private static string ExtractMicroprint(string visBase64)
        {
            try
            {
                if (string.IsNullOrEmpty(visBase64)) return null;
                using (var ms = new MemoryStream(Convert.FromBase64String(visBase64)))
                using (var bmp = new Bitmap(ms))
                {
                    // Orta alt kısımdaki mikrobaskı bandını 4x büyüt
                    int cw = Math.Max(50, (int)(bmp.Width * 0.35));
                    int ch = Math.Max(30, (int)(bmp.Height * 0.12));
                    int cx = (int)(bmp.Width * 0.45);
                    int cy = (int)(bmp.Height * 0.60);

                    using (var cropped = new Bitmap(cw, ch, PixelFormat.Format24bppRgb))
                    {
                        using (var g = Graphics.FromImage(cropped))
                        {
                            g.DrawImage(bmp, new Rectangle(0, 0, cw, ch), cx, cy, cw, ch, GraphicsUnit.Pixel);
                        }

                        // 4x Büyüt
                        using (var scaled = new Bitmap(cw * 4, ch * 4, PixelFormat.Format24bppRgb))
                        using (var g2 = Graphics.FromImage(scaled))
                        {
                            g2.InterpolationMode = InterpolationMode.HighQualityBicubic;
                            g2.DrawImage(cropped, 0, 0, scaled.Width, scaled.Height);

                            using (var outMs = new MemoryStream())
                            {
                                scaled.Save(outMs, ImageFormat.Jpeg);
                                return Convert.ToBase64String(outMs.ToArray());
                            }
                        }
                    }
                }
            }
            catch { }
            return null;
        }

        private static void EnsureAutoStartInstalled()
        {
            try
            {
                string currentExe = Assembly.GetExecutingAssembly().Location;
                string targetDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "EgmReaderBridge");
                string targetExe = Path.Combine(targetDir, "EgmReaderBridge.exe");
                string startupDir = Environment.GetFolderPath(Environment.SpecialFolder.Startup);
                string vbsPath = Path.Combine(targetDir, "Kopru_Arka_Planda_Baslat.vbs");
                string startupVbs = Path.Combine(startupDir, "EgmReaderBridge.vbs");

                if (!Directory.Exists(targetDir)) Directory.CreateDirectory(targetDir);

                if (!string.Equals(currentExe, targetExe, StringComparison.OrdinalIgnoreCase))
                {
                    try { File.Copy(currentExe, targetExe, true); } catch { }
                }

                string vbsContent = "Set WshShell = CreateObject(\"WScript.Shell\")\r\nWshShell.Run \"\"\"" + targetExe + "\"\"\", 0, False\r\n";
                File.WriteAllText(vbsPath, vbsContent, Encoding.Default);
                File.WriteAllText(startupVbs, vbsContent, Encoding.Default);
            }
            catch { }
        }

        private static void RegisterProtocolInHkcu()
        {
            try
            {
                string targetDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "EgmReaderBridge");
                string targetExe = Path.Combine(targetDir, "EgmReaderBridge.exe");
                string exePath = File.Exists(targetExe) ? targetExe : Assembly.GetExecutingAssembly().Location;

                using (var key = Microsoft.Win32.Registry.CurrentUser.CreateSubKey(@"Software\Classes\egm-reader"))
                {
                    if (key != null)
                    {
                        key.SetValue("", "URL:EgmReaderBridge Protocol");
                        key.SetValue("URL Protocol", "");
                        using (var cmdKey = key.CreateSubKey(@"shell\open\command"))
                        {
                            cmdKey?.SetValue("", "\"" + exePath + "\"");
                        }
                    }
                }
            }
            catch { }
        }

        private static string Find3mSdkBinDir()
        {
            string[] possibleBinDirs = new string[]
            {
                @"C:\Program Files (x86)\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin",
                @"C:\Program Files\Thales\Gemalto Document Reader SDK\3.7.1.18\Bin",
                @"C:\Program Files (x86)\3M\3M Page Reader",
                @"C:\Program Files\3M\3M Page Reader"
            };

            foreach (var dir in possibleBinDirs)
            {
                if (Directory.Exists(dir) && File.Exists(Path.Combine(dir, "MMMReaderDotNet40.dll")))
                {
                    return dir;
                }
            }

            string[] baseRoots = new string[]
            {
                @"C:\Program Files (x86)\Thales",
                @"C:\Program Files\Thales",
                @"C:\Program Files (x86)\Gemalto",
                @"C:\Program Files\Gemalto",
                @"C:\Program Files (x86)\3M",
                @"C:\Program Files\3M",
                @"C:\Program Files (x86)\3M Cogent",
                @"C:\Program Files\3M Cogent"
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
                                if (d.IndexOf("Bin", StringComparison.OrdinalIgnoreCase) >= 0) return d;
                            }
                            return Path.GetDirectoryName(files[0]);
                        }
                    }
                    catch { }
                }
            }
            return null;
        }

        private static ImageCodecInfo GetEncoder(ImageFormat format)
        {
            try
            {
                foreach (var codec in ImageCodecInfo.GetImageEncoders())
                {
                    if (codec.FormatID == format.Guid) return codec;
                }
            }
            catch { }
            return null;
        }

        private static string EscapeJson(string s)
        {
            if (s == null) return "null";
            return "\"" + EscapeJsonString(s) + "\"";
        }

        private static string EscapeJsonString(string s)
        {
            if (string.IsNullOrEmpty(s)) return "";
            return s.Replace("\\", "\\\\")
                    .Replace("\"", "\\\"")
                    .Replace("\r", "\\r")
                    .Replace("\n", "\\n")
                    .Replace("\t", "\\t");
        }
    }

    /// <summary>
    /// Active Directory GPO veya SCCM ile kurumsal Windows Hizmeti (Service) olarak çalışabilirlik desteği.
    /// sc.exe create EgmReaderBridge binPath= "..." start= auto
    /// </summary>
    public class EgmBridgeService : ServiceBase
    {
        public EgmBridgeService()
        {
            ServiceName = "EgmReaderBridge";
        }

        protected override void OnStart(string[] args)
        {
            try
            {
                // Background thread üzerinden HTTP Listener ve SDK başlat
                var t = new Thread(() =>
                {
                    Program.StartServiceMode();
                })
                {
                    IsBackground = true
                };
                t.Start();
            }
            catch { }
        }

        protected override void OnStop()
        {
            try
            {
                Program.StopServiceMode();
            }
            catch { }
        }
    }
}

using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Threading;
using MMM.Readers;
using MMM.Readers.FullPage;
using MMM.Readers.FullPage.LowLevel;
using MMM.Readers.Modules;

// ScanBridge.exe - 3M PV60 tarama koprusu
// Kullanim: ScanBridge.exe <vis_cikti.jpg> [uv_cikti.jpg] [ir_cikti.jpg]
// Cikis kodu: 0=basarili, 1=hata, 2=belge yok

namespace ScanBridge
{
    class Program
    {
        static Bitmap s_visBmp;
        static Bitmap s_uvBmp;
        static Bitmap s_irBmp;

        static int Main(string[] args)
        {
            if (args.Length < 1)
            {
                Console.Error.WriteLine("Kullanim: ScanBridge.exe <vis.jpg> [uv.jpg] [ir.jpg]");
                return 1;
            }

            string visPath = args[0];
            string uvPath  = args.Length > 1 ? args[1] : null;
            string irPath  = args.Length > 2 ? args[2] : null;

            try
            {
                // Kameray? baslat
                var camSettings       = new CameraSettings();
                var brightSettings    = new BrightnessSettings();
                var docDetectSettings = new DocDetectSettings();
                var imgSettings       = new ImgSettings();
                var ocrSettings       = new OCRUserSettings();
                var docPosSettings    = new DocPositionSettings();

                // Camera.Initialise(ref CameraSettings, callbacks...)
                // Parametresiz overload kullan
                var errCode = Camera.Initialise(ref camSettings,
                    null, null, null, null, null, null, null, null, null);

                if (errCode != ErrorCode.NO_ERROR_OCCURRED)
                {
                    Console.Error.WriteLine("Kamera baslatma hatasi: " + errCode);
                    return 1;
                }

                Console.WriteLine("Kamera baslatildi.");

                // Belge algilama
                // LocateDocument(bool aUseUV, bool aQA, ref Box, ref bool aDocFound,
                //   ref CameraSettings, ref OCRUserSettings, ref DocDetectSettings,
                //   bool aBlocking, WaitHandle aEvent,
                //   ref DocPositionSettings, ref ImgSettings)
                var docPos   = new Box();
                bool docFound = false;
                bool timedOut = false;
                var deadline  = DateTime.Now.AddSeconds(10);

                Console.WriteLine("Belge bekleniyor (10 sn)...");
                while (!docFound && DateTime.Now < deadline)
                {
                    var locErr = Camera.LocateDocument(
                        false,           // aUseUV
                        false,           // aQA
                        ref docPos,
                        ref docFound,
                        ref camSettings,
                        ref ocrSettings,
                        ref docDetectSettings,
                        true,            // aBlocking
                        null,            // aEvent
                        ref docPosSettings,
                        ref imgSettings);

                    if (locErr == ErrorCode.NO_ERROR_OCCURRED && docFound)
                        break;

                    Thread.Sleep(300);
                }

                if (!docFound)
                {
                    Camera.Shutdown();
                    Console.Error.WriteLine("Belge bulunamadi.");
                    return 2;
                }

                Console.WriteLine("Belge algilandi. Gorsel aliniyor...");

                // TakeSnapshot ile gorsel al
                // Imza: TakeSnapshot(bool aBlocking, int aLight, int aLightingBanks,
                //   ref BrightnessSettings, ref CameraSettings,
                //   DataDelegate aDataCallback, IntPtr aParam,
                //   int aSequenceNum, WaitHandle aEvent)
                //
                // DataDelegate imzasi: void(object aData, DataType aDataType,
                //   int aSequenceNum, IntPtr aParam)

                // VIS gorsel (aLight=1: beyaz isik)
                Camera.TakeSnapshot(true, 1, 0,
                    ref brightSettings, ref camSettings,
                    (aData, aDataType, aSeqNum, aParam) =>
                    {
                        if (aData is Bitmap) s_visBmp = (Bitmap)aData;
                    },
                    IntPtr.Zero, 1, null);

                // UV gorsel (aLight=2: UV isik)
                if (uvPath != null)
                {
                    Camera.TakeSnapshot(true, 2, 0,
                        ref brightSettings, ref camSettings,
                        (aData, aDataType, aSeqNum, aParam) =>
                        {
                            if (aData is Bitmap) s_uvBmp = (Bitmap)aData;
                        },
                        IntPtr.Zero, 2, null);
                }

                // IR gorsel (aLight=4: kizilotesi)
                if (irPath != null)
                {
                    Camera.TakeSnapshot(true, 4, 0,
                        ref brightSettings, ref camSettings,
                        (aData, aDataType, aSeqNum, aParam) =>
                        {
                            if (aData is Bitmap) s_irBmp = (Bitmap)aData;
                        },
                        IntPtr.Zero, 3, null);
                }

                Camera.Shutdown();

                if (s_visBmp == null)
                {
                    Console.Error.WriteLine("VIS gorsel alinamadi.");
                    return 1;
                }

                SaveBitmap(s_visBmp, visPath);
                Console.WriteLine("VIS: " + visPath);

                if (s_uvBmp != null && uvPath != null)
                {
                    SaveBitmap(s_uvBmp, uvPath);
                    Console.WriteLine("UV: " + uvPath);
                }

                if (s_irBmp != null && irPath != null)
                {
                    SaveBitmap(s_irBmp, irPath);
                    Console.WriteLine("IR: " + irPath);
                }

                return 0;
            }
            catch (Exception ex)
            {
                Console.Error.WriteLine("Hata: " + ex.Message);
                try { Camera.Shutdown(); } catch { }
                return 1;
            }
        }

        static void SaveBitmap(Bitmap bmp, string path)
        {
            var dir = Path.GetDirectoryName(path);
            if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
                Directory.CreateDirectory(dir);
            bmp.Save(path, ImageFormat.Jpeg);
        }
    }
}

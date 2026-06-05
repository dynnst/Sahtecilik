using System;

namespace Sahtecilik.Services
{
    public enum DeviceStatus { Disconnected, Connected, DocumentPresent, Scanning, Error }

    public class DeviceStatusResult
    {
        public DeviceStatus Status        { get; set; }
        public string       StatusLabel   { get; set; }
        public bool         DocumentReady { get; set; }
        public string       ErrorMessage  { get; set; }
    }

    public class DeviceScanResult
    {
        public bool   Success             { get; set; }
        public string ErrorMessage        { get; set; }
        public string VisibleImagePath    { get; set; }
        public string UvImagePath         { get; set; }
        public string IrImagePath         { get; set; }
        public string DeviceName          { get; set; }
        public byte[] VisibleImageBytes   { get; set; }
        public byte[] UvImageBytes        { get; set; }
        public byte[] IrImageBytes        { get; set; }
    }

    /// <summary>
    /// Belge okuyucu cihazlarin ortak arayuzu (3M PV60, Regula vb.)
    /// </summary>
    public interface IDocumentReaderDevice
    {
        string             DeviceName { get; }
        bool               IsAvailable();
        DeviceStatusResult GetStatus();
        DeviceScanResult   Scan();
    }
}
using System;

namespace Sahtecilik.Services
{
    // Lightweight stubs used when hardware SDKs aren't available on this machine.
    public class ThreeMPV60DeviceService : IDocumentReaderDevice
    {
        public string DeviceName => "3M PV60 (stub)";

        public bool IsAvailable() => false;

        public DeviceStatusResult GetStatus()
        {
            return new DeviceStatusResult
            {
                Status = DeviceStatus.Disconnected,
                StatusLabel = "SDK not installed",
                DocumentReady = false,
                ErrorMessage = "Hardware SDK unavailable on this machine."
            };
        }

        public DeviceScanResult Scan()
        {
            return new DeviceScanResult
            {
                Success = false,
                ErrorMessage = "Hardware SDK unavailable. Use file upload instead.",
                DeviceName = DeviceName
            };
        }
    }

    public class RegulaDeviceService : IDocumentReaderDevice
    {
        public string DeviceName => "Regula (stub)";

        public bool IsAvailable() => false;

        public DeviceStatusResult GetStatus()
        {
            return new DeviceStatusResult
            {
                Status = DeviceStatus.Disconnected,
                StatusLabel = "SDK not installed",
                DocumentReady = false,
                ErrorMessage = "Hardware SDK unavailable on this machine."
            };
        }

        public DeviceScanResult Scan()
        {
            return new DeviceScanResult
            {
                Success = false,
                ErrorMessage = "Hardware SDK unavailable. Use file upload instead.",
                DeviceName = DeviceName
            };
        }
    }
}

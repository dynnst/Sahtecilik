using System;
using System.IO;
using Sahtecilik.Services;

class Program
{
    static void Main()
    {
        Console.WriteLine("RootPath: " + UploadStorage.RootPath);
        
        string[] testPaths = new string[] {
            "/Uploads/References/ref_vis_d1c9b71a04e04e3e82ce63ae5e5e59d7.jpg",
            "/Uploads/References/ref_vis_7483.jpg",
            "/Uploads/References/ref_vis_9749.jpg",
            "/Uploads/References/ref_vis_d1f011e4667544aa85f1a4cc48df2db6.jpg"
        };
        
        foreach(var vp in testPaths)
        {
            var p = UploadStorage.TryMapUploadsVirtualPath(vp);
            Console.WriteLine(vp + " -> " + (p ?? "BULUNAMADI"));
        }
    }
}
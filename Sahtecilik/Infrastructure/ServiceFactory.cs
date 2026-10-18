using Sahtecilik.Data;
using Sahtecilik.Services;

namespace Sahtecilik.Infrastructure
{
    /// <summary>
    /// Servis bağımlılıklarını elle yöneten basit DI factory.
    /// İleride Ninject/SimpleInjector/Unity gibi bir konteynerle kolayca değiştirilebilir.
    /// </summary>
    public static class ServiceFactory
    {
        /// <summary>Her çağrıda aynı AppDbContext'i paylaşan bir InspectionService döndürür.</summary>
        public static IInspectionService CreateInspectionService(AppDbContext context)
            => new InspectionService(context);

        /// <summary>Her çağrıda aynı AppDbContext'i paylaşan bir ReferenceDocumentService döndürür.</summary>
        public static IReferenceDocumentService CreateReferenceDocumentService(AppDbContext context)
            => new ReferenceDocumentService(context);
    }
}

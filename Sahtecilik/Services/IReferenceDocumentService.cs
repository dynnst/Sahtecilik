using System.Collections.Generic;
using Sahtecilik.Models;
using Sahtecilik.ViewModels;

namespace Sahtecilik.Services
{
    public interface IReferenceDocumentService
    {
        IEnumerable<ReferenceDocument> GetAll();
        ReferenceDocument GetById(int id);
        ReferenceDocument GetByIdWithRegions(int id);
        void Create(ReferenceDocument document);
        void Update(ReferenceDocument document);
        void Delete(int id);
        void AddRegion(DocumentRegion region);
        void UpdateRegion(DocumentRegion region);
        void DeleteRegion(int regionId);
        DocumentRegion GetRegionById(int id);
        void AddImage(ReferenceDocumentImage image);
        void DeleteImage(int imageId);
        IEnumerable<ReferenceDocumentImage> GetImagesByDocumentId(int referenceDocumentId);
    }
}

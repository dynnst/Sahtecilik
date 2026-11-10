using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using Sahtecilik.Data;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public class ReferenceDocumentService : IReferenceDocumentService
    {
        private readonly AppDbContext _context;

        public ReferenceDocumentService(AppDbContext context)
        {
            _context = context;
        }

        public IEnumerable<ReferenceDocument> GetAll() =>
            _context.ReferenceDocuments.OrderByDescending(r => r.CreatedAt).ToList();

        public ReferenceDocument GetById(int id) =>
            _context.ReferenceDocuments.Find(id);

        public ReferenceDocument GetByIdWithRegions(int id) =>
            _context.ReferenceDocuments
                .Include(r => r.Regions)
                .Include(r => r.AdditionalImages)
                .FirstOrDefault(r => r.Id == id);

        public void Create(ReferenceDocument document)
        {
            _context.ReferenceDocuments.Add(document);
            _context.SaveChanges();
        }

        public void Update(ReferenceDocument document)
        {
            _context.Entry(document).State = EntityState.Modified;
            _context.SaveChanges();
        }

        public void Delete(int id)
        {
            var doc = _context.ReferenceDocuments.Find(id);
            if (doc == null) return;

            // Önce bağlı inceleme kayıtlarını sil (cascade delete kapalı)
            var inspections = _context.InspectionCases
                .Where(i => i.ReferenceDocumentId == id)
                .ToList();
            _context.InspectionCases.RemoveRange(inspections);

            _context.ReferenceDocuments.Remove(doc);
            _context.SaveChanges();
        }

        public void AddRegion(DocumentRegion region)
        {
            _context.DocumentRegions.Add(region);
            _context.SaveChanges();
        }

        public void UpdateRegion(DocumentRegion region)
        {
            _context.Entry(region).State = EntityState.Modified;
            _context.SaveChanges();
        }

        public void DeleteRegion(int regionId)
        {
            var region = _context.DocumentRegions.Find(regionId);
            if (region != null)
            {
                _context.DocumentRegions.Remove(region);
                _context.SaveChanges();
            }
        }

        public DocumentRegion GetRegionById(int id) =>
            _context.DocumentRegions.Find(id);

        public void AddImage(ReferenceDocumentImage image)
        {
            _context.ReferenceDocumentImages.Add(image);
            _context.SaveChanges();
        }

        public void DeleteImage(int imageId)
        {
            var img = _context.ReferenceDocumentImages.Find(imageId);
            if (img != null)
            {
                _context.ReferenceDocumentImages.Remove(img);
                _context.SaveChanges();
            }
        }

        public IEnumerable<ReferenceDocumentImage> GetImagesByDocumentId(int referenceDocumentId) =>
            _context.ReferenceDocumentImages
                .Where(i => i.ReferenceDocumentId == referenceDocumentId)
                .OrderBy(i => i.SortOrder)
                .ToList();
    }
}

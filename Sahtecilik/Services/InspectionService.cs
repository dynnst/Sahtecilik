using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using Sahtecilik.Data;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public class InspectionService : IInspectionService
    {
        private readonly AppDbContext _context;

        public InspectionService(AppDbContext context)
        {
            _context = context;
        }

        public IEnumerable<InspectionCase> GetHistory() =>
            _context.InspectionCases
                .Include(i => i.ReferenceDocument)
                .OrderByDescending(i => i.InspectedAt)
                .ToList();

        public InspectionCase GetById(int id) =>
            _context.InspectionCases
                .Include(i => i.ReferenceDocument.Regions)
                .FirstOrDefault(i => i.Id == id);

        public int Create(InspectionCase inspection)
        {
            _context.InspectionCases.Add(inspection);
            _context.SaveChanges();
            return inspection.Id;
        }

        public void SaveDecision(int id, InspectionDecision decision, string operatorNote, string operatorName)
        {
            var inspection = _context.InspectionCases.Find(id);
            if (inspection == null) return;

            inspection.Decision = decision;
            inspection.OperatorNote = operatorNote;
            inspection.OperatorName = operatorName;
            _context.Entry(inspection).State = EntityState.Modified;
            _context.SaveChanges();
        }
    }
}

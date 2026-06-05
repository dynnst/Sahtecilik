using System.Collections.Generic;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public interface IInspectionService
    {
        IEnumerable<InspectionCase> GetHistory();
        InspectionCase GetById(int id);
        int Create(InspectionCase inspection);
        void SaveDecision(int id, InspectionDecision decision, string operatorNote, string operatorName);
    }
}

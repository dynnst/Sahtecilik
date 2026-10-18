using System.Collections.Generic;
using Sahtecilik.Models;

namespace Sahtecilik.Services
{
    public interface IInspectionService
    {
        IEnumerable<InspectionCase> GetHistory();
        InspectionCase GetById(int id);
        int Create(InspectionCase inspection);

        /// <summary>
        /// Karar kaydeder.
        /// </summary>
        /// <param name="id">InspectionCase.Id</param>
        /// <param name="decision">Karar</param>
        /// <param name="operatorNote">Operatör notu</param>
        /// <param name="operatorName">Görüntüleme adı (geriye dönük uyumluluk)</param>
        /// <param name="operatorSicil">Sicil numarası (yetki denetimi için; opsiyonel)</param>
        void SaveDecision(int id, InspectionDecision decision, string operatorNote,
            string operatorName, string operatorSicil = null);
    }
}

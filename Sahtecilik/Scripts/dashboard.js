// Dashboard Table Filter & Sort Module
(function () {
    'use strict';

    // Sadece tablo varsa çalýþtýr
    const tableBody = document.getElementById('dashboardTableBody');
    if (!tableBody) return;

    const searchInput = document.getElementById('searchTextDashboard');
    const decisionFilter = document.getElementById('filterDecisionDashboard');
    const startDateInput = document.getElementById('startDateDashboard');
    const endDateInput = document.getElementById('endDateDashboard');
    const resetBtn = document.getElementById('resetFiltersDashboard');
    const noResultDiv = document.getElementById('noResultDashboard');
    let currentRows = [];

    // Sýralama deðiþkenleri
    let sortColumn = null;
    let sortDirection = 'asc';

    // Tüm satýrlarý diziye al
    function cacheRows() {
        currentRows = Array.from(tableBody.querySelectorAll('tr'));
    }

    // Filtreleme
    function filterTable() {
        const searchTerm = searchInput.value.trim().toLowerCase();
        const selectedDecision = decisionFilter.value;
        const startDate = startDateInput.value ? new Date(startDateInput.value) : null;
        const endDate = endDateInput.value ? new Date(endDateInput.value) : null;

        let visibleCount = 0;
        currentRows.forEach(row => {
            let show = true;

            if (searchTerm) {
                const rowText = row.innerText.toLowerCase();
                if (!rowText.includes(searchTerm)) show = false;
            }
            if (show && selectedDecision) {
                const decisionSpan = row.querySelector('td:nth-child(4) .badge-custom-sm');
                if (decisionSpan && decisionSpan.innerText.trim() !== selectedDecision) show = false;
            }
            if (show && (startDate || endDate)) {
                const rowDateStr = row.getAttribute('data-date');
                if (rowDateStr) {
                    const rowDate = new Date(rowDateStr);
                    if (startDate && rowDate < startDate) show = false;
                    if (endDate && rowDate > endDate) show = false;
                }
            }
            row.style.display = show ? '' : 'none';
            if (show) visibleCount++;
        });
        noResultDiv.classList.toggle('d-none', visibleCount !== 0);
    }

    // Sýralama
    function sortTable(column, direction) {
        const sortedRows = [...currentRows];
        sortedRows.sort((a, b) => {
            let valA, valB;
            switch (column) {
                case 'id':
                    valA = parseInt(a.getAttribute('data-id')) || 0;
                    valB = parseInt(b.getAttribute('data-id')) || 0;
                    break;
                case 'date':
                    valA = new Date(a.getAttribute('data-date')) || 0;
                    valB = new Date(b.getAttribute('data-date')) || 0;
                    break;
                case 'doc':
                    valA = a.getAttribute('data-doc') || '';
                    valB = b.getAttribute('data-doc') || '';
                    break;
                case 'decision':
                    valA = a.getAttribute('data-decision') || '';
                    valB = b.getAttribute('data-decision') || '';
                    break;
                case 'operator':
                    valA = a.getAttribute('data-operator') || '';
                    valB = b.getAttribute('data-operator') || '';
                    break;
                default: return 0;
            }
            if (typeof valA === 'string') {
                valA = valA.toLowerCase();
                valB = valB.toLowerCase();
            }
            if (valA < valB) return direction === 'asc' ? -1 : 1;
            if (valA > valB) return direction === 'asc' ? 1 : -1;
            return 0;
        });
        // DOM'u yeniden oluþtur
        tableBody.innerHTML = '';
        sortedRows.forEach(row => tableBody.appendChild(row));
        currentRows = sortedRows;
        filterTable(); // filtreleri yeniden uygula
    }

    // Baþlýk týklama olaylarý
    function bindSortEvents() {
        const headers = document.querySelectorAll('#dashboardTable th[data-sort]');
        headers.forEach(header => {
            header.addEventListener('click', () => {
                const column = header.getAttribute('data-sort');
                if (sortColumn === column) {
                    sortDirection = sortDirection === 'asc' ? 'desc' : 'asc';
                } else {
                    sortColumn = column;
                    sortDirection = 'asc';
                }
                updateSortIcons(header);
                sortTable(sortColumn, sortDirection);
            });
        });
    }

    function updateSortIcons(activeHeader) {
        const allIcons = document.querySelectorAll('#dashboardTable th i.bi');
        allIcons.forEach(icon => {
            icon.className = 'bi bi-arrow-down-up';
        });
        const icon = activeHeader.querySelector('i.bi');
        if (icon) {
            icon.className = sortDirection === 'asc' ? 'bi bi-arrow-up' : 'bi bi-arrow-down';
        }
    }

    function resetFilters() {
        searchInput.value = '';
        decisionFilter.value = '';
        startDateInput.value = '';
        endDateInput.value = '';
        filterTable();
    }

    function bindEvents() {
        searchInput.addEventListener('input', filterTable);
        decisionFilter.addEventListener('change', filterTable);
        startDateInput.addEventListener('change', filterTable);
        endDateInput.addEventListener('change', filterTable);
        resetBtn.addEventListener('click', resetFilters);
    }

    function init() {
        cacheRows();
        bindEvents();
        bindSortEvents();
        filterTable();
    }

    init();
})();

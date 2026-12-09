(function () {
    'use strict';
    function iso(date) { return date.getFullYear() + '-' + String(date.getMonth() + 1).padStart(2, '0') + '-' + String(date.getDate()).padStart(2, '0'); }
    function parse(value) { var parts = (value || '').split('-').map(Number); return parts.length === 3 && parts.every(Boolean) ? new Date(parts[0], parts[1] - 1, parts[2]) : null; }
    function same(a, b) { return a && b && a.getTime() === b.getTime(); }
    function startOfDay(date) { return new Date(date.getFullYear(), date.getMonth(), date.getDate()); }
    function init(root) {
        var start = document.getElementById(root.dataset.startInput);
        var end = document.getElementById(root.dataset.endInput);
        if (!start || !end) return;
        var allowPast = root.dataset.permitirPasado === 'true';
        var soloHoy = root.dataset.soloHoy === 'true';
        var hoy = startOfDay(new Date());
        var button = root.querySelector('.rango-fechas-boton');
        var popover = root.querySelector('.rango-fechas-popover');
        var monthLabel = root.querySelector('.rango-fechas-mes');
        var grid = root.querySelector('.rango-fechas-grid');
        var prevBtn = root.querySelector('.rango-fechas-prev');
        var draftStart = parse(start.value), draftEnd = parse(end.value), month = draftStart ? new Date(draftStart.getTime()) : new Date();
        month.setDate(1);
        function esPasado(date) { return !allowPast && startOfDay(date) < hoy; }
        function clampDraft() {
            if (allowPast) return;
            if (draftStart && draftStart < hoy) draftStart = startOfDay(hoy);
            if (draftEnd && draftEnd <= (draftStart || hoy)) draftEnd = null;
            if (draftEnd && esPasado(draftEnd)) draftEnd = null;
        }
        function label() {
            var a = parse(start.value), b = parse(end.value);
            if (a && b) root.querySelector('.rango-fechas-resumen').textContent = a.toLocaleDateString('es-PA') + ' - ' + b.toLocaleDateString('es-PA');
            else if (a) root.querySelector('.rango-fechas-resumen').textContent = a.toLocaleDateString('es-PA');
            else root.querySelector('.rango-fechas-resumen').textContent = 'Seleccionar fechas';
        }
        function updatePrev() {
            if (!prevBtn) return;
            var actual = new Date();
            var enActualOPasado = month.getFullYear() < actual.getFullYear() ||
                (month.getFullYear() === actual.getFullYear() && month.getMonth() <= actual.getMonth());
            prevBtn.disabled = !allowPast && enActualOPasado;
        }
        function render() {
            var year = month.getFullYear(), current = month.getMonth(), first = new Date(year, current, 1), offset = (first.getDay() + 6) % 7;
            monthLabel.textContent = month.toLocaleDateString('es-PA', { month: 'long', year: 'numeric' });
            updatePrev();
            grid.innerHTML = '';
            ['L', 'M', 'X', 'J', 'V', 'S', 'D'].forEach(function (day) { var head = document.createElement('span'); head.className = 'rango-fechas-dia nombre'; head.textContent = day; grid.appendChild(head); });
            for (var i = 0; i < offset; i++) grid.appendChild(document.createElement('span'));
            var total = new Date(year, current + 1, 0).getDate();
            for (var day = 1; day <= total; day++) {
                var date = new Date(year, current, day), cell = document.createElement('button');
                cell.type = 'button'; cell.className = 'rango-fechas-dia'; cell.textContent = day;
                if ((draftStart && same(date, draftStart)) || (draftEnd && same(date, draftEnd))) cell.classList.add('seleccionado');
                if (draftStart && draftEnd && date > draftStart && date < draftEnd) cell.classList.add('en-rango');
                if (esPasado(date)) {
                    cell.classList.add('deshabilitado');
                    cell.disabled = true;
                    cell.setAttribute('aria-disabled', 'true');
                    cell.addEventListener('click', function (event) { event.preventDefault(); event.stopPropagation(); });
                    cell.addEventListener('pointerdown', function (event) { event.preventDefault(); event.stopPropagation(); });
                } else {
                    cell.addEventListener('click', function (value) { return function () { if (esPasado(value)) return; if (!draftStart || (draftStart && draftEnd)) { draftStart = value; draftEnd = null; } else if (value < draftStart) { draftEnd = draftStart; draftStart = value; } else { draftEnd = value; } render(); }; }(date));
                }
                grid.appendChild(cell);
            }
        }
        root.addEventListener('pointerdown', function (event) { event.stopPropagation(); });
        button.addEventListener('click', function () {
            draftStart = parse(start.value); draftEnd = parse(end.value);
            if (soloHoy && !allowPast) { draftStart = startOfDay(hoy); draftEnd = null; }
            else if (!allowPast && !draftStart) draftStart = startOfDay(hoy);
            clampDraft();
            month = draftStart ? new Date(draftStart.getTime()) : new Date(); month.setDate(1);
            if (!allowPast && month < hoy) { month = new Date(hoy.getFullYear(), hoy.getMonth(), 1); }
            popover.classList.add('visible'); render();
        });
        if (prevBtn) prevBtn.addEventListener('click', function () { if (prevBtn.disabled) return; month.setMonth(month.getMonth() - 1); if (!allowPast) { var actual = new Date(); if (month.getFullYear() < actual.getFullYear() || (month.getFullYear() === actual.getFullYear() && month.getMonth() < actual.getMonth())) { month = new Date(actual.getFullYear(), actual.getMonth(), 1); } } render(); });
        root.querySelector('.rango-fechas-next').addEventListener('click', function () { month.setMonth(month.getMonth() + 1); render(); });
        root.querySelector('.rango-fechas-cancelar').addEventListener('click', function () { draftStart = parse(start.value); draftEnd = parse(end.value); clampDraft(); render(); });
        root.querySelector('.rango-fechas-aplicar').addEventListener('click', function () {
            if (!draftStart || !draftEnd) return;
            if (!allowPast) {
                clampDraft();
                if (!draftStart || !draftEnd || draftStart < hoy || draftEnd <= draftStart) return;
            }
            start.value = iso(draftStart); end.value = iso(draftEnd);
            start.dispatchEvent(new Event('change', { bubbles: true })); end.dispatchEvent(new Event('change', { bubbles: true }));
            label();
        });
        function rejectPastInput(event) {
            if (allowPast) return;
            var value = parse(event.target.value);
            if (value && value < hoy) {
                event.target.value = iso(hoy);
                event.target.dispatchEvent(new Event('change', { bubbles: true }));
            }
        }
        start.addEventListener('change', rejectPastInput);
        end.addEventListener('change', rejectPastInput);
        document.addEventListener('pointerdown', function (event) { if (!root.contains(event.target)) popover.classList.remove('visible'); }, true);
        clampDraft();
        label(); render();
    }
    document.addEventListener('DOMContentLoaded', function () { document.querySelectorAll('.rango-fechas').forEach(init); });
})();

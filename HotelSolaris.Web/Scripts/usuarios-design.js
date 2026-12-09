(function () {
    'use strict';
    var table = document.getElementById('tablaUsuarios');
    if (!table) return;
    var rows = Array.from(table.tBodies[0].rows).filter(function (row) { return !row.classList.contains('empty-row'); });
    var search = document.getElementById('txtBuscar');
    var role = document.getElementById('usersRole');
    var status = document.getElementById('usersStatus');
    var size = document.getElementById('usersPageSize');
    var previous = document.getElementById('usersPrevious');
    var next = document.getElementById('usersNext');
    var page = 1;
    function normalize(value) { return value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim(); }
    function chip(cell, className) {
        var span = document.createElement('span');
        span.className = className;
        span.textContent = cell.textContent;
        cell.replaceChildren(span);
    }
    var roles = new Set();
    rows.forEach(function (row) {
        row.dataset.search = normalize(row.textContent);
        row.dataset.role = row.cells[3].textContent.trim();
        row.dataset.status = row.cells[4].textContent.trim();
        roles.add(row.dataset.role);
        chip(row.cells[0], 'username-chip');
        chip(row.cells[3], 'role-chip');
        var name = row.cells[1].textContent.trim();
        var identity = document.createElement('span');
        identity.className = 'user-identity';
        var avatar = document.createElement('span');
        avatar.className = 'user-initials';
        avatar.setAttribute('aria-hidden', 'true');
        avatar.textContent = name.split(/\s+/).slice(0, 2).map(function (part) { return part.charAt(0); }).join('');
        identity.append(avatar, document.createTextNode(name));
        row.cells[1].replaceChildren(identity);
    });
    Array.from(roles).sort().forEach(function (value) { role.add(new Option(value, value)); });
    document.getElementById('usersCount').textContent = rows.length + ' registrados';
    var empty = document.createElement('tr');
    empty.className = 'empty-row';
    var cell = empty.insertCell();
    cell.colSpan = 6;
    cell.textContent = 'No hay usuarios que coincidan con los filtros.';
    table.tBodies[0].appendChild(empty);
    function render() {
        var filtered = rows.filter(function (row) {
            return row.dataset.search.includes(normalize(search.value)) && (!role.value || row.dataset.role === role.value) && (!status.value || row.dataset.status === status.value);
        });
        var length = Number(size.value);
        var pages = Math.max(1, Math.ceil(filtered.length / length));
        page = Math.min(Math.max(page, 1), pages);
        rows.forEach(function (row) { row.hidden = true; });
        filtered.slice((page - 1) * length, page * length).forEach(function (row) { row.hidden = false; });
        empty.hidden = filtered.length > 0 || rows.length === 0;
        previous.disabled = page === 1;
        next.disabled = page === pages;
        document.getElementById('usersPage').textContent = page;
        document.getElementById('usersSummary').textContent = 'Mostrando ' + (filtered.length ? (page - 1) * length + 1 : 0) + ' a ' + Math.min(page * length, filtered.length) + ' de ' + filtered.length + ' usuarios';
    }
    [search, role, status, size].forEach(function (control) {
        control.addEventListener(control === search ? 'input' : 'change', function () { page = 1; render(); });
    });
    previous.addEventListener('click', function () { page--; render(); });
    next.addEventListener('click', function () { page++; render(); });
    search.addEventListener('keydown', function (event) { if (event.key === 'Enter') event.preventDefault(); });
    render();
})();

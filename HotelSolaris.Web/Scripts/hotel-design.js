(function () {
    'use strict';
    var sidebar = document.querySelector('.sidebar');
    if (!sidebar) return;
    var userMini = sidebar.querySelector('.user-mini');
    var logoutButton = sidebar.querySelector('.logout-button');
    var logoUrl = sidebar.querySelector('.brand-logo') ? sidebar.querySelector('.brand-logo').src : '';
    var menu = [
        { text: 'Dashboard', href: '../Dashboard/Dashboard.aspx', icon: '<rect x="4" y="4" width="6" height="6" rx="1.5" /><rect x="14" y="4" width="6" height="6" rx="1.5" /><rect x="4" y="14" width="6" height="6" rx="1.5" /><rect x="14" y="14" width="6" height="6" rx="1.5" />', key: '/dashboard/' },
        { group: 'Operaciones' },
        { text: 'Check-In / Check-Out', href: '../Operaciones/CheckIn.aspx', icon: '<rect x="4" y="4" width="16" height="16" rx="2.5" /><path d="m8 12 3 3 5-6" />', key: '/operaciones/' },
        { text: 'Reservas', href: '../Reservas/ConsultarReservas.aspx', icon: '<rect x="4" y="5" width="16" height="16" rx="2" /><path d="M8 3v4" /><path d="M16 3v4" /><path d="M4 10h16" />', key: '/reservas/' },
        { text: 'Habitaciones', href: '../Habitaciones/GestionHabitaciones.aspx', icon: '<path d="M3 19V9" /><path d="M21 19v-6a3 3 0 0 0-3-3H9" /><path d="M3 13h18" /><path d="M7 13V9h2" /><path d="M3 19h18" />', key: '/habitaciones/' },
        { group: 'Gestión y servicios' },
        { text: 'Clientes', href: '../Clientes/GestionClientes.aspx', icon: '<circle cx="12" cy="8" r="4" /><path d="M5 21a7 7 0 0 1 14 0" />', key: '/clientes/' },
        { text: 'Servicios', href: '../Servicios/GestionServicios.aspx', icon: '<path d="M4 19h16" /><path d="M5 19V8l7-4 7 4v11" /><path d="M9 19v-6h6v6" />', key: '/servicios/' },
        { text: 'Pagos', href: '../Pagos/RegistrarPago.aspx', icon: '<rect x="3" y="6" width="18" height="12" rx="2" /><path d="M3 11h18" /><path d="M7 15h4" />', key: '/pagos/' },
        { group: 'Administración y reportes' },
        { text: 'Consultas', href: '../Consultas/ConsultaDisponibilidad.aspx', icon: '<circle cx="11" cy="11" r="7" /><path d="m20 20-4-4" />', key: '/consultas/' },
        { text: 'Reportes', href: '../Reportes/ReporteOcupacion.aspx', icon: '<path d="M4 19h16" /><path d="M7 16v-5" /><path d="M12 16V7" /><path d="M17 16v-3" />', key: '/reportes/' },
        { text: 'Usuarios', href: '../Seguridad/RegistroUsuario.aspx', icon: '<circle cx="10" cy="8" r="4" /><path d="M4 21a6 6 0 0 1 12 0" /><path d="M19 8v6" /><path d="M22 11h-6" />', key: '/seguridad/' }
    ];
    var nav = document.createElement('nav');
    nav.className = 'nav-list';
    nav.setAttribute('aria-label', 'Navegación principal');
    var currentPath = window.location.pathname.toLowerCase();
    menu.forEach(function (item) {
        if (item.group) {
            var group = document.createElement('div');
            group.className = 'nav-group-title';
            group.textContent = item.group;
            nav.appendChild(group);
            return;
        }
        var link = document.createElement('a');
        link.className = 'nav-link';
        link.href = item.href;
        link.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor">' + item.icon + '</svg>' + item.text;
        if (currentPath.indexOf(item.key) !== -1) {
            link.className += ' active';
            link.setAttribute('aria-current', 'page');
        }
        nav.appendChild(link);
    });
    sidebar.innerHTML = '';
    var brand = document.createElement('div');
    brand.className = 'brand';
    brand.innerHTML = '<img class="brand-logo" src="' + logoUrl + '" alt="Hotel Solaris" /><div class="brand-title">HOTEL SOLARIS</div>';
    sidebar.appendChild(brand);
    var mainTitle = document.createElement('div');
    mainTitle.className = 'nav-title';
    mainTitle.textContent = 'Menú principal';
    sidebar.appendChild(mainTitle);
    sidebar.appendChild(nav);
    var footer = document.createElement('div');
    footer.className = 'sidebar-footer';
    if (userMini) footer.appendChild(userMini);
    if (logoutButton) footer.appendChild(logoutButton);
    sidebar.appendChild(footer);
    var root = document.documentElement;
    var main = document.querySelector('.main');
    sidebar.id = 'hotel-navigation';
    var toggle = document.createElement('button');
    toggle.type = 'button';
    toggle.className = 'menu-toggle';
    toggle.textContent = '☰ Menú';
    toggle.setAttribute('aria-controls', sidebar.id);
    toggle.setAttribute('aria-expanded', 'false');
    var backdrop = document.createElement('button');
    backdrop.type = 'button';
    backdrop.className = 'menu-backdrop';
    backdrop.tabIndex = -1;
    backdrop.setAttribute('aria-label', 'Cerrar menú');
    main.insertBefore(toggle, main.firstChild);
    document.body.appendChild(backdrop);
    root.classList.add('js-navigation');
    function closeMenu() {
        root.classList.remove('menu-open');
        toggle.setAttribute('aria-expanded', 'false');
        main.inert = false;
        toggle.focus();
    }
    toggle.addEventListener('click', function () {
        root.classList.add('menu-open');
        toggle.setAttribute('aria-expanded', 'true');
        main.inert = true;
        sidebar.querySelector('a,button').focus();
    });
    backdrop.addEventListener('click', closeMenu);
    document.addEventListener('keydown', function (event) {
        if (!root.classList.contains('menu-open')) return;
        if (event.key === 'Escape') closeMenu();
        if (event.key === 'Tab') {
            var items = Array.from(sidebar.querySelectorAll('a[href],button')).filter(function (el) { return el.getClientRects().length && !el.disabled; });
            var first = items[0], last = items[items.length - 1];
            if (event.shiftKey && document.activeElement === first) { event.preventDefault(); last.focus(); }
            else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first.focus(); }
        }
    });
    window.matchMedia('(min-width: 768px)').addEventListener('change', function (event) {
        if (event.matches && root.classList.contains('menu-open')) closeMenu();
    });
})();

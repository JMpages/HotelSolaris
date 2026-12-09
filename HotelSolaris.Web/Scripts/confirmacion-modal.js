(function (window, document) {
    var modal;
    var title;
    var message;
    var nameBlock;
    var confirmButton;
    var cancelButton;
    var closeCallback;

    function ensureModal() {
        if (modal) {
            return;
        }

        modal = document.createElement('div');
        modal.className = 'solaris-modal-backdrop';
        modal.innerHTML =
            '<div class="solaris-modal" role="dialog" aria-modal="true" aria-labelledby="solarisModalTitle">' +
                '<div class="solaris-modal-head">' +
                    '<div class="solaris-modal-icon" aria-hidden="true">' +
                        '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"><path d="M3 6h18" /><path d="M8 6V4h8v2" /><path d="M6 6l1 15h10l1-15" /><path d="M10 11v6" /><path d="M14 11v6" /></svg>' +
                    '</div>' +
                    '<h2 id="solarisModalTitle" class="solaris-modal-title"></h2>' +
                '</div>' +
                '<div class="solaris-modal-body">' +
                    '<p class="solaris-modal-message"></p>' +
                    '<strong class="solaris-modal-name"></strong>' +
                '</div>' +
                '<div class="solaris-modal-actions">' +
                    '<button type="button" class="solaris-modal-button solaris-modal-cancel">Cancelar</button>' +
                    '<button type="button" class="solaris-modal-button solaris-modal-confirm">Eliminar</button>' +
                '</div>' +
            '</div>';

        document.body.appendChild(modal);
        title = modal.querySelector('.solaris-modal-title');
        message = modal.querySelector('.solaris-modal-message');
        nameBlock = modal.querySelector('.solaris-modal-name');
        confirmButton = modal.querySelector('.solaris-modal-confirm');
        cancelButton = modal.querySelector('.solaris-modal-cancel');

        cancelButton.addEventListener('click', close);
        modal.addEventListener('click', function (event) {
            if (event.target === modal) {
                close();
            }
        });
        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape' && modal.classList.contains('visible')) {
                close();
            }
        });
        confirmButton.addEventListener('click', function () {
            var callback = closeCallback;
            close();
            if (typeof callback === 'function') {
                callback();
            }
        });
    }

    function close() {
        if (!modal) {
            return;
        }

        modal.classList.remove('visible');
        closeCallback = null;
    }

    window.HotelSolarisConfirm = {
        open: function (options) {
            ensureModal();
            options = options || {};
            title.textContent = options.title || 'Confirmar acción';
            message.textContent = options.message || 'Esta acción no se puede deshacer.';
            nameBlock.textContent = options.itemName || '';
            nameBlock.style.display = options.itemName ? 'block' : 'none';
            confirmButton.textContent = options.confirmText || 'Aceptar';
            closeCallback = options.onConfirm;
            modal.classList.add('visible');
            confirmButton.focus();
        }
    };
})(window, document);

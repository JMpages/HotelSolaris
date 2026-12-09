(function () {
    function soloLetras(valor) {
        return valor.replace(/[^A-Za-zÁÉÍÓÚÜÑáéíóúüñ ]/g, '');
    }

    function soloDigitos(valor) {
        return valor.replace(/\D/g, '');
    }

    function aplicarMaximo(valor, maximo) {
        return valor.substring(0, maximo);
    }

    function formatearTelefono(valor) {
        var digitos = soloDigitos(valor).substring(0, 8);
        if (digitos.length > 4) {
            return digitos.substring(0, 4) + '-' + digitos.substring(4);
        }
        return digitos;
    }

    function correoSeguro(valor) {
        return valor.replace(/[^A-Za-z0-9@.]/g, '');
    }

    function numeroConComa(valor) {
        return valor.replace(/[^0-9,.]/g, '').substring(0, 7);
    }

    function decimalCorto(valor) {
        var limpio = valor.replace(/[^0-9.]/g, '');
        var partes = limpio.split('.');
        var entero = partes[0].substring(0, 2);
        var decimal = partes.length > 1 ? partes.slice(1).join('').substring(0, 2) : '';
        var resultado = partes.length > 1 ? entero + '.' + decimal : entero;
        return resultado.substring(0, 5);
    }

    function decimalLimitado(valor, maxEnteros, maxDecimales) {
        var limpio = valor.replace(/[^0-9.]/g, '');
        var partes = limpio.split('.');
        var entero = partes[0].substring(0, maxEnteros);
        var decimal = partes.length > 1 ? partes.slice(1).join('').substring(0, maxDecimales) : '';
        return partes.length > 1 ? entero + '.' + decimal : entero;
    }

    function decimalSinLimite(valor, maxDecimales) {
        var limpio = valor.replace(/[^0-9.]/g, '');
        var partes = limpio.split('.');
        var entero = partes[0];
        var decimal = partes.length > 1 ? partes.slice(1).join('').substring(0, maxDecimales) : '';
        return partes.length > 1 ? entero + '.' + decimal : entero;
    }

    function asegurarEstilosMensajes() {
        if (document.getElementById('hotel-solaris-field-errors')) return;

        var style = document.createElement('style');
        style.id = 'hotel-solaris-field-errors';
        style.textContent = '.form-required-summary{width:100%;display:flex;align-items:center;gap:8px;margin:14px 0 0;padding:0;color:#c1121f;font-size:13px;font-weight:800;line-height:1.35}.form-required-summary::before{content:"!";width:17px;height:17px;display:inline-grid;place-items:center;border-radius:50%;background:#c1121f;color:#fff;font-size:11px;font-weight:900;flex:0 0 auto}';
        document.head.appendChild(style);
    }

    function campoVisible(campo) {
        var contenedor = campo.closest('.field') || campo;
        return !!(contenedor.offsetWidth || contenedor.offsetHeight || contenedor.getClientRects().length);
    }

    function limpiarError(campo) {
        var contenedor = campo.closest('.field') || campo.parentElement;
        if (!contenedor) return;
        contenedor.classList.remove('has-error');
        var error = contenedor.querySelector('.field-error[data-for="' + campo.id + '"]');
        if (error) error.remove();
    }

    function limpiarResumenFormulario(formulario) {
        formulario.querySelectorAll('.form-required-summary').forEach(function (mensaje) {
            mensaje.remove();
        });
    }

    function mostrarResumenFormulario(formulario) {
        limpiarResumenFormulario(formulario);

        var mensaje = document.createElement('div');
        mensaje.className = 'form-required-summary';
        mensaje.textContent = 'Todos los campos son obligatorios.';
        mensaje.dataset.timer = window.setTimeout(function () {
            mensaje.remove();
        }, 5000);

        var acciones = formulario.querySelector('.form-panel .actions-row, .form-panel .button-row, .payment-form-panel .form-grid, .panel .form-grid');
        if (acciones && acciones.classList.contains('form-grid')) {
            acciones.insertAdjacentElement('afterend', mensaje);
            return;
        }

        if (acciones && acciones.parentElement) {
            acciones.parentElement.insertBefore(mensaje, acciones);
            return;
        }

        formulario.appendChild(mensaje);
    }

    function obtenerValorRequerido(campo) {
        var targetId = campo.getAttribute('data-required-target');
        if (targetId) {
            var target = document.getElementById(targetId);
            return target ? target.value : '';
        }
        return campo.value;
    }

    function validarCamposRequeridos(formulario) {
        asegurarEstilosMensajes();
        limpiarResumenFormulario(formulario);

        var primeroInvalido = null;
        formulario.querySelectorAll('[data-required-message]').forEach(function (campo) {
            limpiarError(campo);

            if (campo.disabled || !campoVisible(campo)) return;
            var condicionVacia = campo.getAttribute('data-required-when-empty');
            if (condicionVacia) {
                var campoCondicion = document.getElementById(condicionVacia);
                if (campoCondicion && campoCondicion.value.trim() !== '') return;
            }

            var valor = (obtenerValorRequerido(campo) || '').trim();
            var valorVacio = campo.getAttribute('data-empty-value');
            var invalido = valor === '' || (valorVacio !== null && valor === valorVacio);

            if (invalido) {
                if (!primeroInvalido) primeroInvalido = campo;
            }
        });

        if (primeroInvalido) {
            mostrarResumenFormulario(formulario);
            primeroInvalido.focus();
            return false;
        }

        return true;
    }

    function activarValidacionRequeridos() {
        document.addEventListener('click', function (event) {
            var control = event.target.closest('a,button,input[type="submit"]');
            if (!control || control.hasAttribute('data-skip-required-validation')) return;
            var debeValidar = control.classList.contains('primary') ||
                control.id.toLowerCase().indexOf('btnguardar') !== -1 ||
                control.id.toLowerCase().indexOf('btnagregar') !== -1 ||
                control.id.toLowerCase().indexOf('btnlogin') !== -1 ||
                control.type === 'submit';
            if (!debeValidar || control.classList.contains('secondary')) return;

            var formulario = control.closest('form');
            if (!formulario || !formulario.querySelector('[data-required-message]')) return;

            if (!validarCamposRequeridos(formulario)) {
                event.preventDefault();
                event.stopPropagation();
            }
        }, true);

        document.querySelectorAll('[data-required-message]').forEach(function (campo) {
            campo.addEventListener('input', function () { limpiarResumenFormulario(campo.closest('form') || document); });
            campo.addEventListener('change', function () { limpiarResumenFormulario(campo.closest('form') || document); });
        });
    }

    function aplicarValidaciones() {
        asegurarEstilosMensajes();

        document.querySelectorAll('[data-only-letters]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = aplicarMaximo(soloLetras(campo.value), parseInt(campo.getAttribute('maxlength'), 10) || campo.value.length);
            });
        });

        document.querySelectorAll('[data-only-digits]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = aplicarMaximo(soloDigitos(campo.value), parseInt(campo.getAttribute('maxlength'), 10) || campo.value.length);
            });
        });

        document.querySelectorAll('[data-phone-mask]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = formatearTelefono(campo.value);
            });
        });

        document.querySelectorAll('[data-email-safe]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = aplicarMaximo(correoSeguro(campo.value), parseInt(campo.getAttribute('maxlength'), 10) || campo.value.length);
            });
        });

        document.querySelectorAll('[data-money-comma]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = numeroConComa(campo.value);
            });
        });

        document.querySelectorAll('[data-decimal-short]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                campo.value = decimalCorto(campo.value);
            });
        });

        document.querySelectorAll('[data-decimal-limited]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                var maxEnteros = parseInt(campo.getAttribute('data-max-integer'), 10) || 3;
                var maxDecimales = parseInt(campo.getAttribute('data-max-decimals'), 10) || 2;
                campo.value = decimalLimitado(campo.value, maxEnteros, maxDecimales);
            });
        });

        document.querySelectorAll('[data-decimal-free]').forEach(function (campo) {
            campo.addEventListener('input', function () {
                var maxDecimales = parseInt(campo.getAttribute('data-max-decimals'), 10) || 2;
                campo.value = decimalSinLimite(campo.value, maxDecimales);
            });
        });

        activarValidacionRequeridos();
    }

    window.HotelSolarisValidaciones = {
        validarCamposRequeridos: validarCamposRequeridos
    };

    document.addEventListener('DOMContentLoaded', aplicarValidaciones);
})();

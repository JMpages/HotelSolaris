<%@ Page Language="vb" AutoEventWireup="false" CodeBehind="RegistrarPago.aspx.vb" Inherits="HotelSolaris.Web.RegistrarPago" ResponseEncoding="utf-8" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="es">
<head runat="server">
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Hotel Solaris | Centro de Pagos</title>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@20..48,100..700,0..1,-50..200" rel="stylesheet" />
    <style>
        :root {
            --primary: #000000;
            --on-primary: #ffffff;
            --secondary: #0051d5;
            --on-secondary: #ffffff;
            --secondary-container: #316bf3;
            --on-secondary-container: #fefcff;
            --secondary-fixed: #dae2fd;
            --on-secondary-fixed: #00174b;
            --secondary-fixed-dim: #b4c5ff;
            --on-secondary-fixed-variant: #003ea8;
            --tertiary: #000000;
            --on-tertiary: #ffffff;
            --tertiary-container: #2a1700;
            --on-tertiary-container: #b87500;
            --tertiary-fixed: #ffddb8;
            --on-tertiary-fixed: #2a1700;
            --tertiary-fixed-dim: #ffb95f;
            --on-tertiary-fixed-variant: #653e00;
            --error: #ba1a1a;
            --on-error: #ffffff;
            --error-container: #ffdad6;
            --on-error-container: #93000a;
            --background: #f7f9fb;
            --on-background: #191c1e;
            --surface: #f7f9fb;
            --on-surface: #191c1e;
            --surface-variant: #e0e3e5;
            --on-surface-variant: #45464d;
            --surface-bright: #f7f9fb;
            --surface-dim: #d8dadc;
            --surface-container: #eceef0;
            --surface-container-high: #e6e8ea;
            --surface-container-highest: #e0e3e5;
            --surface-container-low: #f2f4f6;
            --surface-container-lowest: #ffffff;
            --outline: #76777d;
            --outline-variant: #c6c6cd;
            --inverse-surface: #2d3133;
            --inverse-on-surface: #eff1f3;
            --inverse-primary: #bec6e0;
            --surface-tint: #565e74;
            --primary-container: #131b2e;
            --on-primary-container: #7c839b;
            --primary-fixed: #dae2fd;
            --primary-fixed-dim: #bec6e0;
            --on-primary-fixed: #131b2e;
            --on-primary-fixed-variant: #3f465c;
            --sidebar: #08233f;
            --sidebar-2: #061b32;
            --active: #1f74d8;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }
        html, body { min-height: 100%; }
        body {
            font-family: 'Plus Jakarta Sans', 'Segoe UI', Arial, sans-serif;
            background: var(--background);
            color: var(--on-background);
            overscroll-behavior: none;
        }
        form { min-height: 100vh; }

        ::-webkit-scrollbar { display: none; }

        .app { min-height: 100vh; display: grid; grid-template-columns: 292px minmax(0, 1fr); }

        /* ===== SIDEBAR ===== */
        .sidebar {
            position: sticky;
            top: 0;
            height: 100vh;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            padding: 16px 16px;
            background: linear-gradient(180deg, var(--sidebar), var(--sidebar-2));
            color: #fff;
        }
        .brand { display: flex; align-items: center; gap: 15px; padding: 6px 12px 16px; border-bottom: 1px solid rgba(255,255,255,.14); }
        .brand-logo { width: 76px; height: 68px; object-fit: contain; filter: brightness(0) invert(1); }
        .brand-title { font-size: 19px; font-weight: 800; color: #fff; }
        .nav-title { padding: 18px 12px 9px; color: #b7c8dc; font-size: 13px; font-weight: 800; text-transform: uppercase; }
        .nav-list { display: flex; flex-direction: column; gap: 5px; }
        .nav-group-title { padding: 14px 12px 6px; color: #8da4bf; font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.05em; }
        .nav-link, .logout-button {
            width: 100%; min-height: 39px;
            display: flex; align-items: center; gap: 12px;
            border: 0; border-radius: 8px; padding: 0 14px;
            background: transparent; color: #e1ecf8;
            font-family: inherit; font-size: 14px; font-weight: 800;
            text-align: left; text-decoration: none; cursor: pointer;
        }
        .nav-link .nav-icon { font-size: 22px; width: 23px; height: 23px; flex-shrink: 0; }
        .nav-link.active, .nav-link:hover { background: var(--active); color: #fff; }
        .logout-button { color: #fca5a5; }
        .logout-button:hover { background: rgba(239,68,68,.15); color: #fecaca; }
        .sidebar-footer { margin-top: auto; padding-top: 12px; }
        .user-mini {
            display: grid; grid-template-columns: 46px 1fr;
            align-items: center; gap: 12px;
            padding: 10px 12px;
            border-top: 1px solid rgba(255,255,255,.14);
        }
        .avatar {
            width: 46px; height: 46px; border-radius: 50%;
            display: grid; place-items: center;
            background: linear-gradient(135deg, #2563eb, #0f766e);
            color: #fff; font-size: 18px;
        }
        .user-name { display: block; color: #fff; font-size: 14px; font-weight: 800; }
        .user-role { display: block; margin-top: 2px; color: #bfd0e2; font-size: 12px; font-weight: 700; }

        /* ===== MAIN CONTENT ===== */
        .main { min-width: 0; min-height: 100vh; display: flex; flex-direction: column; }

        .error { display: block; margin: 16px 32px 0; color: #b42318; font-size: 14px; font-weight: 800; }
        .message { display: block; margin: 16px 32px 0; color: #047857; font-size: 14px; font-weight: 800; }

        .pagos-container { flex: 1; padding: 24px 32px 32px; }
        .pagos-card {
            background: #fff;
            border: 1px solid var(--line);
            border-radius: 16px;
            box-shadow: 0 1px 3px rgba(15, 32, 54, .04), 0 1px 2px rgba(15, 32, 54, .02);
            display: flex;
            flex-direction: column;
            min-height: calc(100vh - 64px);
            overflow: hidden;
        }

        /* ===== MODULE HEADER ===== */
        .module-header {
            display: flex; flex-wrap: wrap;
            align-items: flex-start; justify-content: space-between;
            gap: 16px; padding: 28px 32px 0;
        }
        .breadcrumb {
            display: flex; align-items: center; gap: 6px;
            font-size: 12px; font-weight: 600;
            color: var(--on-surface-variant);
            text-transform: uppercase; letter-spacing: 0.05em;
            margin-bottom: 6px;
        }
        .breadcrumb .material-symbols-outlined { font-size: 16px; color: var(--secondary); font-variation-settings: 'FILL' 1; }
        .module-title { font-size: 26px; font-weight: 800; color: var(--on-surface); letter-spacing: -0.5px; }
        .module-subtitle { font-size: 14px; color: var(--on-surface-variant); margin-top: 4px; max-width: 600px; }
        .header-actions { display: flex; align-items: center; justify-content: flex-start; gap: 10px; flex-shrink: 0; margin-top: 16px; }

        /* Buttons */
        .btn {
            display: inline-flex; align-items: center; gap: 8px;
            padding: 10px 20px; font-size: 14px; font-weight: 700;
            border: 0; border-radius: 8px; cursor: pointer;
            font-family: inherit; transition: all 0.15s;
        }
        .btn .material-symbols-outlined { font-size: 18px; }
        .btn-ghost {
            background: var(--surface-container-lowest); color: var(--on-surface);
            box-shadow: 0 1px 2px rgba(0,0,0,0.04);
        }
        .btn-ghost:hover { background: var(--surface-container-low); }
        .btn-primary {
            background: var(--secondary); color: var(--on-secondary);
            box-shadow: 0 4px 12px rgba(0,81,213,0.3);
        }
        .btn-primary:hover { background: var(--secondary-container); }

        /* ===== KPI CARDS ===== */
        .kpi-grid {
            display: grid; grid-template-columns: repeat(4, 1fr);
            gap: 16px; padding: 24px 32px;
        }
        .kpi-card {
            background: var(--surface-container-lowest);
            border-radius: 12px;
            padding: 20px;
            display: flex; flex-direction: column;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04), 0 1px 2px rgba(0,0,0,0.02);
            transition: all 0.2s;
        }
        .kpi-card:hover { box-shadow: 0 4px 12px rgba(0,0,0,0.08); }
        .kpi-top { display: flex; align-items: center; justify-content: space-between; }
        .kpi-label { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.06em; color: var(--on-surface-variant); }
        .kpi-icon {
            width: 40px; height: 40px; border-radius: 10px;
            display: grid; place-items: center;
        }
        .kpi-icon .material-symbols-outlined { font-size: 20px; }
        .kpi-icon.secondary { background: var(--secondary-fixed); color: var(--on-secondary-fixed); }
        .kpi-icon.amber { background: var(--tertiary-fixed); color: var(--on-tertiary-container); }
        .kpi-icon.purple { background: var(--secondary-fixed-dim); color: var(--on-secondary-fixed-variant); }
        .kpi-icon.surface { background: var(--surface-container-high); color: var(--on-surface); }
        .kpi-value { font-size: 28px; font-weight: 800; color: var(--on-surface); margin-top: 12px; font-variant-numeric: tabular-nums; letter-spacing: -0.5px; }
        .kpi-sub { font-size: 12px; color: var(--on-surface-variant); margin-top: 6px; display: flex; align-items: center; gap: 4px; }
        .kpi-sub .material-symbols-outlined { font-size: 14px; }
        .kpi-sub .trend { color: var(--secondary); font-weight: 700; }
        .kpi-sub .warn { color: var(--on-tertiary-container); font-weight: 700; }

        /* ===== TRANSACTION TABLE ===== */
        .table-section { padding: 0 32px 24px; }
        .table-card {
            background: var(--surface-container-lowest);
            border-radius: 12px; overflow: hidden;
            box-shadow: 0 1px 3px rgba(0,0,0,0.04), 0 1px 2px rgba(0,0,0,0.02);
        }
        .table-header {
            padding: 16px 20px;
            border-bottom: 1px solid var(--surface-container-low);
            display: flex; align-items: center; justify-content: space-between;
        }
        .table-title { font-size: 15px; font-weight: 700; color: var(--on-surface); }
        .table-count {
            font-size: 12px; color: var(--on-surface-variant);
            padding: 4px 12px; background: var(--surface-container-high);
            border-radius: 9999px; font-weight: 600;
        }
        .table-area { overflow-x: auto; }
        .table-area table { width: 100%; border-collapse: collapse; min-width: 900px; }
        .table-area thead tr { background: var(--surface-container-low); }
        .table-area th {
            padding: 12px 16px; font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.05em;
            color: var(--on-surface-variant); text-align: left;
        }
        .table-area td {
            padding: 14px 16px; font-size: 13px; font-weight: 500;
            color: var(--on-surface); border-bottom: 1px solid var(--surface-container);
        }
        .table-area tbody tr:hover { background: var(--surface-container-low/50); }

        .folio-cell { font-weight: 700; color: var(--secondary); }
        .guest-cell { display: flex; flex-direction: column; }
        .guest-name { font-weight: 700; color: var(--on-surface); font-size: 14px; }
        .guest-room { font-size: 11px; color: var(--on-surface-variant); }
        .method-cell {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 10px; background: var(--surface-container-low);
            border-radius: 6px; font-size: 12px; font-weight: 700;
        }
        .method-cell .material-symbols-outlined { font-size: 16px; color: var(--on-surface-variant); }
        .amount-cell { font-weight: 800; color: var(--on-surface); text-align: right; }

        .badge-status {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 12px; border-radius: 9999px;
            font-size: 11px; font-weight: 700;
        }
        .badge-status .dot { width: 6px; height: 6px; border-radius: 50%; }
        .badge-status.liquidado { background: var(--surface-container-high); color: var(--on-surface); }
        .badge-status.liquidado .dot { background: var(--secondary); }
        .badge-status.pendiente { background: var(--tertiary-fixed); color: var(--on-tertiary-fixed-variant); }
        .badge-status.pendiente .dot { background: var(--on-tertiary-container); }

        .action-btn {
            width: 32px; height: 32px;
            display: grid; place-items: center;
            border: 0; border-radius: 8px; background: transparent;
            color: var(--outline); cursor: pointer;
            transition: all 0.15s;
        }
        .action-btn:hover { background: var(--secondary-fixed); color: var(--secondary); }
        .action-btn .material-symbols-outlined { font-size: 18px; }

        /* ===== FOOTER ===== */
        .table-footer {
            padding: 16px 32px;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
            font-size: 12px; color: var(--on-surface-variant);
        }
        .pagination { display: flex; align-items: center; gap: 4px; }
        .page-btn {
            width: 32px; height: 32px;
            display: grid; place-items: center;
            border: 1px solid var(--outline-variant); border-radius: 8px;
            background: var(--surface-container-lowest); color: var(--on-surface-variant);
            cursor: pointer; font-family: inherit;
        }
        .page-btn:disabled { color: var(--outline); cursor: default; }
        .page-btn .material-symbols-outlined { font-size: 16px; }
        .page-current {
            min-width: 32px; height: 32px;
            display: grid; place-items: center;
            background: var(--secondary); color: var(--on-secondary);
            border-radius: 8px; font-weight: 700; font-size: 12px;
            padding: 0 8px;
        }

        /* ===== MODAL ===== */
        .modal-backdrop {
            position: fixed; inset: 0; z-index: 50;
            background: rgba(19, 27, 46, 0.6);
            backdrop-filter: blur(4px);
            display: none; align-items: center; justify-content: center;
            padding: 20px; overflow-y: auto;
        }
        .modal-backdrop.visible { display: flex; }
        .modal-container {
            background: var(--surface-container-lowest);
            border-radius: 16px;
            box-shadow: 0 25px 50px -12px rgba(0,0,0,0.25);
            width: 100%; max-width: 680px;
            max-height: 90vh; overflow-y: auto;
            display: flex; flex-direction: column;
        }

        /* Modal Header */
        .modal-header {
            padding: 20px 24px;
            background: var(--surface-container-low);
            display: flex; align-items: flex-start; justify-content: space-between;
        }
        .modal-title-group { display: flex; align-items: flex-start; gap: 14px; }
        .modal-icon {
            width: 44px; height: 44px; border-radius: 10px;
            display: grid; place-items: center; flex-shrink: 0;
        }
        .modal-icon .material-symbols-outlined { font-size: 24px; }
        .modal-icon.primary { background: var(--secondary-container); color: var(--on-secondary); }
        .modal-title { font-size: 20px; font-weight: 700; color: var(--on-surface); margin: 0; }
        .modal-subtitle { font-size: 13px; color: var(--on-surface-variant); margin: 4px 0 0; }
        .modal-badge {
            padding: 2px 10px; border-radius: 4px;
            font-size: 10px; font-weight: 800; text-transform: uppercase;
            background: var(--secondary-fixed); color: var(--on-secondary-fixed);
            margin-left: 8px; letter-spacing: 0.03em;
        }
        .modal-close {
            width: 36px; height: 36px; border-radius: 8px;
            display: grid; place-items: center;
            border: 0; background: transparent; cursor: pointer;
            color: var(--outline); transition: all 0.15s;
        }
        .modal-close:hover { background: var(--surface-container-high); color: var(--on-surface); }
        .modal-close .material-symbols-outlined { font-size: 22px; }

        /* Modal Body */
        .modal-body { padding: 24px; display: flex; flex-direction: column; gap: 20px; }

        .form-label {
            font-size: 11px; font-weight: 700; text-transform: uppercase;
            letter-spacing: 0.05em; color: var(--on-surface-variant);
            display: flex; align-items: center; justify-content: space-between;
            margin-bottom: 6px;
        }
        .form-label .link { color: var(--secondary); font-size: 11px; text-transform: none; letter-spacing: 0; cursor: pointer; font-weight: 600; }
        .form-label .link:hover { text-decoration: underline; }

        /* Guest Selector */
        .guest-selector {
            width: 100%; min-height: 52px; padding: 8px 16px;
            border-radius: 10px;
            background: var(--surface-container-low);
            display: flex; align-items: center; justify-content: space-between;
            cursor: pointer; transition: all 0.15s;
            border: 1px solid transparent;
        }
        .guest-selector:hover { background: var(--surface-container); border-color: var(--outline-variant); }
        .guest-info { display: flex; align-items: center; gap: 12px; min-width: 0; }
        .guest-avatar {
            width: 32px; height: 32px; border-radius: 50%;
            display: grid; place-items: center;
            font-size: 12px; font-weight: 800; flex-shrink: 0;
            background: var(--secondary); color: var(--on-secondary);
        }
        .guest-details { display: flex; flex-direction: column; min-width: 0; }
        .guest-details-row { display: flex; align-items: center; gap: 8px; }
        .guest-name-modal { font-weight: 700; color: var(--on-surface); font-size: 14px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .guest-room-badge {
            padding: 2px 6px; border-radius: 4px;
            background: var(--surface-container-high); color: var(--on-surface);
            font-size: 11px; font-weight: 700;
        }
        .guest-meta { font-size: 11px; color: var(--on-surface-variant); }
        .guest-balance {
            display: flex; align-items: center; gap: 6px;
            padding: 4px 10px; border-radius: 9999px;
            font-size: 11px; font-weight: 700; flex-shrink: 0;
        }
        .guest-balance.pending { background: var(--tertiary-fixed); color: var(--on-tertiary-fixed-variant); }
        .guest-balance .dot { width: 6px; height: 6px; border-radius: 50%; background: var(--on-tertiary-container); }
        .guest-balance .material-symbols-outlined { font-size: 18px; color: var(--outline); }

        /* ASP DropDownList styling */
        .asp-dropdown {
            width: 100%; padding: 12px 16px;
            border: 1px solid var(--outline-variant); border-radius: 10px;
            font-size: 14px; color: var(--on-surface);
            background: var(--surface-container-low);
            font-family: inherit; font-weight: 600;
            appearance: none; -webkit-appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='20' height='20' viewBox='0 0 24 24' fill='none' stroke='%2376777d' stroke-width='2'%3E%3Cpath d='m6 9 6 6 6-6'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 12px center;
            padding-right: 40px;
            cursor: pointer;
        }
        .asp-dropdown:focus { outline: none; border-color: var(--secondary); box-shadow: 0 0 0 3px rgba(0,81,213,.1); }

        /* Financial Summary */
        .summary-grid {
            display: grid; grid-template-columns: repeat(3, 1fr);
            gap: 12px; padding: 16px;
            background: var(--surface-container-low); border-radius: 10px;
        }
        .summary-item { display: flex; flex-direction: column; }
        .summary-label { font-size: 10px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em; color: var(--on-surface-variant); }
        .summary-value { font-size: 20px; font-weight: 800; color: var(--on-surface); margin-top: 4px; }
        .summary-value.paid { color: var(--secondary); }
        .summary-value.balance { color: var(--on-tertiary-container); font-weight: 800; }
        .summary-sub { font-size: 11px; color: var(--on-surface-variant); }

        /* Amount Input */
        .amount-input-wrap { position: relative; display: flex; align-items: center; }
        .amount-prefix {
            position: absolute; left: 16px; top: 50%; transform: translateY(-50%);
            font-size: 24px; font-weight: 700; color: var(--on-surface-variant);
            pointer-events: none;
        }
        .amount-input {
            width: 100%; height: 56px;
            padding: 0 70px 0 40px;
            border-radius: 10px;
            background: var(--surface-container-lowest);
            border: 2px solid var(--outline-variant);
            font-size: 24px; font-weight: 800;
            color: var(--on-surface);
            font-family: inherit;
            transition: all 0.15s;
        }
        .amount-input:focus { outline: none; border-color: var(--secondary); box-shadow: 0 0 0 3px rgba(0,81,213,.1); }
        .amount-suffix {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            padding: 4px 8px; background: var(--surface-container-high);
            border-radius: 4px; font-size: 11px; font-weight: 700;
            color: var(--on-surface-variant);
        }
        .quick-fill-btn {
            display: inline-flex; align-items: center; gap: 4px;
            padding: 4px 10px; border-radius: 6px;
            background: rgba(218,226,253,0.5); color: var(--secondary);
            font-size: 11px; font-weight: 600; cursor: pointer;
            border: 0; font-family: inherit;
        }
        .quick-fill-btn:hover { background: var(--secondary-fixed); }
        .quick-fill-btn .material-symbols-outlined { font-size: 14px; }

        /* Payment Method Grid */
        .method-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 8px; }
        .method-card {
            padding: 14px 8px; border-radius: 10px;
            display: flex; flex-direction: column; align-items: center; gap: 8px;
            border: 0; cursor: pointer; transition: all 0.2s;
            background: var(--surface-container-low); color: var(--on-surface);
            font-family: inherit;
        }
        .method-card:hover { background: var(--surface-container); }
        .method-card.active { background: var(--secondary-fixed); color: var(--on-secondary-fixed); }
        .method-card .icon {
            width: 36px; height: 36px; border-radius: 50%;
            display: grid; place-items: center;
        }
        .method-card.active .icon { background: var(--secondary); color: var(--on-secondary); }
        .method-card:not(.active) .icon { background: var(--surface-container-highest); color: var(--on-surface); }
        .method-card .icon .material-symbols-outlined { font-size: 20px; }
        .method-card .name { font-size: 12px; font-weight: 700; line-height: 1.2; }
        .method-card .desc { font-size: 10px; color: var(--on-surface-variant); }
        .method-card.active .desc { color: var(--on-secondary-fixed-variant); }

        /* Form Row */
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .form-field { display: flex; flex-direction: column; gap: 4px; }
        .form-input {
            width: 100%; padding: 12px 16px;
            border: 1px solid var(--outline-variant); border-radius: 10px;
            font-size: 14px; color: var(--on-surface);
            background: var(--surface-container-lowest);
            font-family: inherit;
            transition: all 0.15s; outline: none;
        }
        .form-input:focus { border-color: var(--secondary); box-shadow: 0 0 0 3px rgba(0,81,213,.1); }
        .form-input-icon { position: relative; }
        .form-input-icon .material-symbols-outlined {
            position: absolute; right: 12px; top: 50%; transform: translateY(-50%);
            color: var(--outline); font-size: 18px;
        }

        /* Toggle */
        .toggle-row {
            padding: 12px 16px; background: var(--surface-container-low);
            border-radius: 10px;
            display: flex; align-items: center; justify-content: space-between;
        }
        .toggle-label { display: flex; align-items: center; gap: 10px; }
        .toggle-label .material-symbols-outlined { font-size: 22px; color: var(--secondary); }
        .toggle-text { display: flex; flex-direction: column; }
        .toggle-title { font-size: 13px; font-weight: 700; color: var(--on-surface); }
        .toggle-sub { font-size: 11px; color: var(--on-surface-variant); }
        .toggle-switch {
            width: 44px; height: 24px; border-radius: 9999px;
            background: var(--secondary); position: relative; cursor: pointer;
            transition: all 0.2s;
        }
        .toggle-switch::after {
            content: ''; position: absolute; right: 3px; top: 3px;
            width: 18px; height: 18px; border-radius: 50%;
            background: #fff; transition: all 0.2s;
        }
        .toggle-switch.off { background: var(--surface-container-highest); }
        .toggle-switch.off::after { right: auto; left: 3px; }

        /* Modal Footer */
        .modal-footer {
            padding: 16px 24px;
            background: var(--surface-container-low);
            display: flex; align-items: center; justify-content: space-between;
        }
        .footer-total { display: flex; flex-direction: column; }
        .footer-total-label { font-size: 10px; font-weight: 700; text-transform: uppercase; color: var(--on-surface-variant); letter-spacing: 0.03em; }
        .footer-total-value { font-size: 18px; font-weight: 800; color: var(--secondary); }
        .btn-cancel {
            padding: 10px 20px; border-radius: 8px;
            border: 0; background: var(--surface-container); color: var(--on-surface);
            font-size: 14px; font-weight: 700; cursor: pointer;
            font-family: inherit;
        }
        .btn-cancel:hover { background: var(--surface-container-high); }
        .btn-confirm {
            text-decoration: none;
            padding: 10px 24px; border-radius: 8px;
            border: 0; background: var(--secondary); color: var(--on-secondary);
            font-size: 14px; font-weight: 700; cursor: pointer;
            display: inline-flex; align-items: center; gap: 8px;
            font-family: inherit;
            box-shadow: 0 4px 12px rgba(0,81,213,0.3);
            transition: all 0.15s;
        }
        .btn-confirm:hover { background: var(--secondary-container); }
        .btn-confirm .material-symbols-outlined { font-size: 18px; }

        /* Receipt Modal */
        .receipt-modal .modal-container { max-width: 896px; max-height: 92vh; display: flex; flex-direction: column; overflow: hidden; }
        .receipt-header {
            padding: 14px 24px; background: #131b2e; color: #fff;
            display: flex; align-items: center; justify-content: space-between;
            flex-shrink: 0; flex-wrap: wrap; gap: 10px;
        }
        .receipt-header-left { display: flex; align-items: center; gap: 12px; }
        .receipt-header-icon {
            width: 32px; height: 32px; border-radius: 8px;
            background: #316bf3; color: #fff; display: grid; place-items: center; flex-shrink: 0;
        }
        .receipt-header-icon .material-symbols-outlined { font-size: 18px; }
        .receipt-title { font-size: 15px; font-weight: 700; display: flex; align-items: center; gap: 8px; }
        .receipt-audit-badge {
            font-size: 10px; font-weight: 600; text-transform: uppercase;
            padding: 2px 8px; border-radius: 4px;
            background: rgba(218,226,253,0.15); color: #dae2fd; letter-spacing: 0.05em;
        }
        .receipt-subtitle { font-size: 11px; color: #76777d; margin-top: 2px; }
        .receipt-actions { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
        .btn-receipt-action {
            padding: 6px 12px; border-radius: 8px;
            display: inline-flex; align-items: center; gap: 5px;
            border: 0; background: rgba(255,255,255,0.12); color: #fff;
            font-size: 11px; font-weight: 600; cursor: pointer;
            font-family: inherit; transition: background 0.15s;
        }
        .btn-receipt-action:hover { background: rgba(255,255,255,0.22); }
        .btn-receipt-action .material-symbols-outlined { font-size: 15px; }
        .btn-rx-close {
            background: transparent; padding: 4px 8px;
            color: #76777d; margin-left: 4px;
        }
        .btn-rx-close:hover { background: rgba(186,26,26,0.3); color: #fff; }

        .receipt-body {
            padding: 24px; display: flex; flex-direction: column; gap: 20px;
            overflow-y: auto; flex: 1; background: var(--surface-container-lowest);
        }

        /* Brand Card */
        .receipt-brand-card {
            background: var(--surface-container-low); border-radius: 12px; padding: 20px;
            display: flex; justify-content: space-between; align-items: flex-start; gap: 20px; flex-wrap: wrap;
        }
        .receipt-brand { display: flex; align-items: center; gap: 16px; }
        .receipt-logo {
            width: 64px; height: 64px; border-radius: 12px;
            background: linear-gradient(135deg, #0b2447, #131b2e);
            display: grid; place-items: center; color: #fff; flex-shrink: 0;
        }
        .receipt-logo .material-symbols-outlined { font-size: 34px; }
        .receipt-hotel-name { font-size: 20px; font-weight: 800; color: #131b2e; letter-spacing: 0.06em; }
        .receipt-hotel-type { font-size: 11px; color: #b87500; text-transform: uppercase; letter-spacing: 0.1em; font-weight: 700; }
        .receipt-info { font-size: 12px; color: var(--on-surface-variant); margin-top: 6px; line-height: 1.5; }

        /* Doc Meta */
        .receipt-doc-meta {
            background: var(--surface-container-lowest); border-radius: 12px;
            padding: 14px 18px; min-width: 220px;
            display: flex; flex-direction: column; align-items: flex-end;
            box-shadow: 0 1px 3px rgba(0,0,0,0.06);
        }
        .receipt-fiscal-badge {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 4px 12px; border-radius: 999px;
            background: #dbe1ff; color: #00174b;
            font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.05em;
            margin-bottom: 8px;
        }
        .receipt-fiscal-badge .dot { width: 8px; height: 8px; border-radius: 50%; background: #0051d5; }
        .receipt-doc-number { font-size: 24px; font-weight: 800; color: #0051d5; font-family: monospace; letter-spacing: -0.02em; }
        .receipt-doc-serie { font-size: 11px; color: #76777d; font-family: monospace; margin-top: 2px; }
        .receipt-doc-date { margin-top: 10px; text-align: right; }
        .receipt-doc-date-label { display: block; font-size: 10px; color: var(--on-surface-variant); text-transform: uppercase; letter-spacing: 0.05em; }
        .receipt-doc-date-value { font-size: 13px; font-weight: 600; color: var(--on-surface); font-family: monospace; }

        /* Meta Grid */
        .receipt-meta-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .receipt-meta-card {
            background: var(--surface-container-low); border-radius: 12px; padding: 16px;
            display: flex; flex-direction: column; gap: 8px;
        }
        .receipt-meta-card-title {
            font-size: 12px; font-weight: 700; color: #76777d;
            text-transform: uppercase; letter-spacing: 0.06em;
            display: flex; align-items: center; gap: 6px;
        }
        .receipt-meta-card-title .material-symbols-outlined { font-size: 16px; color: #0051d5; }
        .receipt-meta-card-body { display: flex; flex-direction: column; gap: 8px; }
        .receipt-guest-name { font-size: 17px; font-weight: 700; color: var(--on-surface); }
        .receipt-doc-line { font-size: 12px; color: var(--on-surface-variant); font-family: monospace; }
        .receipt-doc-line strong { color: var(--on-surface); }
        .receipt-meta-chips { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 4px; }
        .receipt-chip {
            display: inline-flex; align-items: center; gap: 5px;
            background: var(--surface-container-highest); padding: 6px 10px;
            border-radius: 6px; font-size: 12px; color: var(--on-surface-variant);
        }
        .receipt-chip .material-symbols-outlined { font-size: 15px; }
        .receipt-chip strong { color: var(--on-surface); }
        .receipt-audit-rows { gap: 10px; }
        .receipt-audit-row { display: flex; justify-content: space-between; align-items: center; font-size: 12px; }
        .receipt-audit-label { color: var(--on-surface-variant); }
        .receipt-audit-chip {
            background: #316bf3; color: #fff; padding: 3px 10px;
            border-radius: 6px; font-size: 11px; font-weight: 700;
        }
        .receipt-audit-value { font-weight: 600; color: var(--on-surface); font-family: monospace; }
        .receipt-audit-ref { color: #0051d5; font-weight: 700; }

        /* Breakdown Table */
        .receipt-table { border-radius: 12px; overflow: hidden; box-shadow: 0 1px 3px rgba(0,0,0,0.06); border: 1px solid var(--surface-container); }
        .receipt-table-header {
            display: flex; align-items: center; padding: 10px 16px;
            background: var(--surface-container-high);
            font-size: 11px; font-weight: 700; color: var(--on-surface);
            text-transform: uppercase; letter-spacing: 0.05em;
        }
        .receipt-table-row {
            display: flex; align-items: center; padding: 14px 16px;
            background: var(--surface-container-lowest); transition: background 0.1s;
        }
        .receipt-table-row-alt { background: rgba(242,244,246,0.5); }
        .rt-col-desc { flex: 1; padding: 0 12px; display: flex; flex-direction: column; }
        .rt-desc-name { font-size: 13px; font-weight: 700; color: var(--on-surface); }
        .rt-desc-sub { font-size: 11px; color: var(--on-surface-variant); margin-top: 2px; }
        .rt-col-cant { width: 70px; text-align: center; font-family: monospace; font-size: 12px; }
        .rt-col-precio { width: 110px; text-align: right; font-family: monospace; font-size: 12px; color: var(--on-surface-variant); }
        .rt-col-total { width: 110px; text-align: right; font-family: monospace; font-size: 14px; font-weight: 700; color: var(--on-surface); }

        /* Summary Grid */
        .receipt-summary-grid { display: grid; grid-template-columns: 7fr 5fr; gap: 20px; }
        .receipt-status-box {
            background: var(--surface-container-low); border-radius: 12px; padding: 16px;
            display: flex; flex-direction: column; justify-content: space-between; gap: 14px;
        }
        .receipt-status-top { display: flex; align-items: center; gap: 12px; flex-wrap: wrap; }
        .receipt-paid-badge {
            display: inline-flex; align-items: center; gap: 6px;
            background: #316bf3; color: #fff; padding: 7px 16px;
            border-radius: 999px; font-size: 11px; font-weight: 700;
            text-transform: uppercase; letter-spacing: 0.05em;
            box-shadow: 0 2px 6px rgba(49,107,243,0.35);
        }
        .receipt-paid-badge .material-symbols-outlined { font-size: 16px; }
        .receipt-tx-number { font-size: 11px; color: var(--on-surface-variant); font-family: monospace; }
        .receipt-pos-box {
            display: flex; align-items: center; gap: 14px;
            background: var(--surface-container-lowest); border-radius: 8px;
            padding: 10px 12px; box-shadow: 0 1px 3px rgba(0,0,0,0.06);
        }
        .receipt-pos-icon {
            width: 40px; height: 40px; border-radius: 8px;
            background: var(--surface-container); color: #0051d5;
            display: grid; place-items: center; flex-shrink: 0;
        }
        .receipt-pos-info { display: flex; flex-direction: column; gap: 2px; min-width: 0; }
        .receipt-pos-title { font-size: 11px; font-weight: 700; text-transform: uppercase; letter-spacing: 0.04em; color: var(--on-surface); }
        .receipt-pos-detail { font-size: 11px; color: var(--on-surface-variant); font-family: monospace; }
        .receipt-legal { font-size: 11px; color: #76777d; line-height: 1.6; }

        /* Financial Box */
        .receipt-financial-box {
            background: var(--surface-container-high); border-radius: 12px; padding: 16px;
            display: flex; flex-direction: column; justify-content: space-between; gap: 6px;
        }
        .receipt-financial-row {
            display: flex; justify-content: space-between; align-items: center;
            font-size: 12px; color: var(--on-surface-variant); padding: 4px 0;
        }
        .receipt-financial-row span:last-child { font-family: monospace; font-weight: 600; color: var(--on-surface); }
        .receipt-total {
            padding: 14px; background: #131b2e; color: #fff;
            border-radius: 8px; margin-top: 8px; box-shadow: 0 3px 8px rgba(0,0,0,0.25);
        }
        .receipt-total-label { font-size: 10px; text-transform: uppercase; letter-spacing: 0.06em; color: #dae2fd; font-weight: 700; }
        .receipt-total-line { display: flex; align-items: baseline; justify-content: space-between; margin-top: 6px; }
        .receipt-total-value { font-size: 30px; font-weight: 800; font-family: monospace; letter-spacing: -0.02em; }
        .receipt-total-currency { font-size: 12px; color: #b4c5ff; text-transform: uppercase; letter-spacing: 0.06em; font-family: monospace; }

        /* QR & Signature Footer */
        .receipt-qr-sign {
            background: var(--surface-container-low); border-radius: 12px; padding: 16px;
            display: flex; align-items: center; justify-content: space-between; gap: 24px; flex-wrap: wrap;
        }
        .receipt-qr-left { display: flex; align-items: center; gap: 16px; min-width: 0; }
        .receipt-qr-box {
            background: var(--surface-container-lowest); border-radius: 8px;
            padding: 8px; box-shadow: 0 1px 3px rgba(0,0,0,0.06); flex-shrink: 0;
        }
        .receipt-qr-svg { color: #131b2e; display: block; }
        .receipt-qr-text { display: flex; flex-direction: column; text-align: left; min-width: 0; }
        .receipt-qr-title { font-size: 12px; font-weight: 700; color: var(--on-surface); text-transform: uppercase; letter-spacing: 0.05em; }
        .receipt-qr-label { font-size: 11px; color: #76777d; font-family: monospace; margin-top: 4px; }
        .receipt-qr-hash { font-size: 11px; color: var(--on-surface-variant); font-family: monospace; word-break: break-all; }
        .receipt-qr-verify { font-size: 11px; color: #0051d5; font-weight: 500; margin-top: 4px; }
        .receipt-sign-block {
            display: flex; flex-direction: column; align-items: flex-end;
            min-width: 200px; text-align: right;
        }
        .receipt-sign-line { height: 40px; display: flex; align-items: center; justify-content: flex-end; }
        .receipt-sign-svg { color: #0051d5; opacity: 0.9; }
        .receipt-sign-rule { width: 192px; height: 1px; background: #c6c6cd; margin: 8px 0; }
        .receipt-sign-title { font-size: 13px; font-weight: 700; color: var(--on-surface); }
        .receipt-sign-role { font-size: 11px; color: #76777d; text-transform: uppercase; letter-spacing: 0.05em; margin-top: 2px; }

        /* Footer */
        .receipt-footer {
            padding: 14px 24px; border-top: 1px solid var(--surface-container);
            background: var(--surface-container-high);
            display: flex; align-items: center; justify-content: space-between;
            flex-shrink: 0;
        }
        .receipt-footer-text { font-size: 11px; color: var(--on-surface-variant); display: flex; align-items: center; gap: 6px; }
        .receipt-footer-text .material-symbols-outlined { font-size: 15px; color: #0051d5; }

        /* Toast */
        .toast {
            position: fixed; bottom: 24px; right: 24px; z-index: 100;
            padding: 16px 20px; background: var(--primary-container); color: var(--on-primary-container);
            border-radius: 12px; box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            display: flex; align-items: center; gap: 12px;
            transform: translateY(100px); opacity: 0;
            transition: all 0.3s ease;
        }
        .toast.visible { transform: translateY(0); opacity: 1; }
        .toast-icon {
            width: 32px; height: 32px; border-radius: 8px;
            background: #059669; display: grid; place-items: center; color: #fff;
        }
        .toast-icon .material-symbols-outlined { font-size: 18px; }
        .toast-content { display: flex; flex-direction: column; }
        .toast-title { font-size: 13px; font-weight: 700; }
        .toast-sub { font-size: 11px; color: var(--outline); }

        /* Empty State */
        .empty-state { text-align: center; padding: 48px 20px; }
        .empty-icon {
            width: 56px; height: 56px; border-radius: 14px;
            background: var(--surface-container-low);
            display: grid; place-items: center;
            margin: 0 auto 16px;
        }
        .empty-icon .material-symbols-outlined { font-size: 28px; color: var(--outline); }
        .empty-title { font-size: 16px; font-weight: 700; color: var(--on-surface); }
        .empty-desc { font-size: 13px; color: var(--on-surface-variant); margin-top: 4px; }

        /* ===== EXTRA CHARGE MODAL ===== */
        .ec-room-selector {
            padding: 12px 16px; border: 1px solid var(--outline-variant); border-radius: 10px;
            display: flex; align-items: center; gap: 12px; cursor: pointer;
            transition: all 0.15s;
        }
        .ec-room-selector:hover { border-color: var(--secondary); }
        .ec-room-icon {
            width: 40px; height: 40px; border-radius: 10px;
            background: var(--secondary-fixed); color: var(--secondary);
            display: grid; place-items: center;
        }
        .ec-room-icon .material-symbols-outlined { font-size: 20px; }
        .ec-room-info { flex: 1; }
        .ec-room-number { font-weight: 700; color: var(--on-surface); }
        .ec-room-guest { font-size: 12px; color: var(--on-surface-variant); }

        .ec-category-chips { display: flex; flex-wrap: wrap; gap: 8px; }
        .ec-chip {
            padding: 8px 14px; border-radius: 9999px;
            display: inline-flex; align-items: center; gap: 6px;
            border: 0; cursor: pointer; transition: all 0.15s;
            font-size: 12px; font-weight: 700; font-family: inherit;
        }
        .ec-chip .material-symbols-outlined { font-size: 16px; }
        .ec-chip.active { background: var(--secondary); color: var(--on-secondary); }
        .ec-chip:not(.active) { background: var(--surface-container); color: var(--on-surface-variant); }
        .ec-chip:not(.active):hover { background: var(--surface-container-high); }

        .ec-product-row { display: grid; grid-template-columns: 2fr 1fr; gap: 12px; }

        .ec-quantity-row {
            padding: 16px; background: var(--surface-container-low); border-radius: 10px;
            display: flex; align-items: center; justify-content: space-between;
        }
        .ec-quantity-label { font-size: 12px; font-weight: 700; color: var(--on-surface-variant); text-transform: uppercase; }
        .ec-quantity-controls { display: flex; align-items: center; gap: 8px; }
        .ec-qty-btn {
            width: 36px; height: 36px; border-radius: 8px;
            display: grid; place-items: center;
            border: 0; background: var(--surface-container-lowest); color: var(--on-surface-variant);
            cursor: pointer; transition: all 0.15s;
            box-shadow: 0 1px 2px rgba(0,0,0,0.05);
        }
        .ec-qty-btn:hover { background: var(--surface-container-high); }
        .ec-qty-btn .material-symbols-outlined { font-size: 18px; }
        .ec-qty-value { width: 48px; text-align: center; font-size: 18px; font-weight: 800; color: var(--on-surface); }
        .ec-subtotal { font-size: 24px; font-weight: 800; color: var(--secondary); }

        .ec-radio-group { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
        .ec-radio-card {
            padding: 16px; border-radius: 10px;
            display: flex; align-items: flex-start; gap: 10px;
            cursor: pointer; transition: all 0.15s;
            border: 2px solid transparent;
        }
        .ec-radio-card.active { background: var(--secondary-fixed); border-color: var(--secondary-fixed-dim); }
        .ec-radio-card:not(.active) { background: var(--surface-container-low); }
        .ec-radio-card:not(.active):hover { background: var(--surface-container); }
        .ec-radio-card input[type="radio"] { margin-top: 2px; }
        .ec-radio-content { display: flex; flex-direction: column; }
        .ec-radio-title { font-size: 13px; font-weight: 700; color: var(--on-surface); display: flex; align-items: center; gap: 6px; }
        .ec-radio-title .material-symbols-outlined { font-size: 16px; }
        .ec-radio-desc { font-size: 11px; color: var(--on-surface-variant); margin-top: 4px; }

        .ec-textarea {
            width: 100%; padding: 12px 16px;
            border: 1px solid var(--outline-variant); border-radius: 10px;
            font-size: 13px; color: var(--on-surface);
            background: var(--surface-container-lowest);
            resize: none; outline: none; transition: all 0.15s;
            font-family: inherit;
        }
        .ec-textarea:focus { border-color: var(--secondary); box-shadow: 0 0 0 3px rgba(0,81,213,.1); }

        .ec-footer-info {
            display: flex; align-items: center; gap: 6px;
            font-size: 11px; color: var(--on-surface-variant);
        }
        .ec-footer-info .material-symbols-outlined { font-size: 14px; color: var(--secondary); }

        /* Toolbar filtros (una línea) */
        .toolbar-row {
            padding: 14px 20px;
            background: #f8fafc80;
            border-bottom: 1px solid #f1f5f9;
            display: flex; flex-wrap: wrap; align-items: center;
            justify-content: space-between; gap: 12px;
        }
        .search-wrap { position: relative; flex: 1; min-width: 240px; max-width: 400px; }
        .search-wrap .material-symbols-outlined {
            position: absolute; left: 14px; top: 50%; transform: translateY(-50%);
            width: 16px; height: 16px; font-size: 18px; color: #94a3b8;
        }
        .search-wrap input {
            width: 100%; padding: 10px 40px;
            font-size: 14px; font-weight: 400;
            border: 1px solid #e2e8f0; border-radius: 10px;
            background: #f8fafc; color: #101828;
            font-family: inherit; outline: none;
            transition: all 0.15s;
        }
        .search-wrap input:focus {
            background: #fff; border-color: #2563eb;
            box-shadow: 0 0 0 3px rgba(37, 99, 235, .1);
        }
        .filter-group { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
        .filter-select {
            padding: 8px 32px 8px 12px; font-size: 13px; font-weight: 500;
            color: #475569; background: #fff;
            border: 1px solid #e2e8f0; border-radius: 8px;
            cursor: pointer; outline: none;
            font-family: inherit;
            appearance: none; -webkit-appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='16' height='16' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2'%3E%3Cpath d='M6 9l6 6 6-6'/%3E%3C/svg%3E");
            background-repeat: no-repeat; background-position: right 8px center;
        }
        .filter-select:focus { border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37, 99, 235, .1); }
        .filter-btn {
            display: inline-flex; align-items: center; gap: 6px;
            padding: 8px 14px; font-size: 12px; font-weight: 500;
            color: #475569; background: #f1f5f9; border: 0;
            border-radius: 8px; cursor: pointer;
            font-family: inherit;
            transition: background 0.15s;
        }
        .filter-btn:hover { background: #e2e8f0; }
        .filter-btn .material-symbols-outlined { font-size: 14px; color: #64748b; }

        /* Responsive */
        @media (max-width: 1180px) {
            .app { grid-template-columns: 1fr; }
            .sidebar { min-height: auto; height: auto; position: relative; }
            .kpi-grid { grid-template-columns: repeat(2, 1fr); }
        }
        @media (max-width: 720px) {
            .pagos-container { padding: 16px; }
            .module-header { padding: 20px 16px 0; }
            .kpi-grid { grid-template-columns: 1fr; padding: 16px; }
            .table-section { padding: 0 16px 16px; }
            .table-footer { padding: 16px; }
            .method-grid { grid-template-columns: repeat(2, 1fr); }
            .summary-grid { grid-template-columns: 1fr; }
            .form-row { grid-template-columns: 1fr; }
            .ec-product-row { grid-template-columns: 1fr; }
            .ec-radio-group { grid-template-columns: 1fr; }
            .search-wrap { max-width: none; width: 100%; }
            .toolbar-row { flex-direction: column; align-items: stretch; }
            .filter-group { width: 100%; }
            .filter-select { flex: 1; min-width: 0; }
            .receipt-meta-grid { grid-template-columns: 1fr; }
            .receipt-summary-grid { grid-template-columns: 1fr; }
            .receipt-brand-card { flex-direction: column; }
            .receipt-doc-meta { align-items: flex-start; min-width: auto; width: 100%; }
            .receipt-doc-date { text-align: left; }
            .btn-rx-label { display: none; }
            .receipt-footer { flex-direction: column; gap: 12px; }
            .receipt-qr-sign { flex-direction: column; align-items: flex-start; }
            .receipt-sign-block { align-items: flex-start; text-align: left; min-width: auto; width: 100%; }
            .receipt-sign-line { justify-content: flex-start; height: auto; }
            .receipt-sign-rule { width: 100%; max-width: 240px; }
        }
    </style>
    <link href="../../Content/hotel-design.css?v=20260923-2" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="app">
            <aside class="sidebar">
                <div class="brand">
                    <img class="brand-logo" src="../../Content/img/hotel-solaris-logo-login.png" alt="Hotel Solaris" />
                    <div class="brand-title">HOTEL SOLARIS</div>
                </div>
                <div class="nav-title">Menú principal</div>
                <nav class="nav-list" aria-label="Navegación principal">
                    <a class="nav-link" href="../Dashboard/Dashboard.aspx"><span class="material-symbols-outlined nav-icon">dashboard</span>Dashboard</a>
                    <div class="nav-group-title">Operaciones</div>
                    <a class="nav-link" href="../Operaciones/CheckIn.aspx"><span class="material-symbols-outlined nav-icon">check_in_out</span>Check-In / Check-Out</a>
                    <a class="nav-link" href="../Reservas/ConsultarReservas.aspx"><span class="material-symbols-outlined nav-icon">calendar_month</span>Reservas</a>
                    <a class="nav-link" href="../Habitaciones/GestionHabitaciones.aspx"><span class="material-symbols-outlined nav-icon">king_bed</span>Habitaciones</a>
                    <div class="nav-group-title">Gestión y servicios</div>
                    <a class="nav-link" href="../Clientes/GestionClientes.aspx"><span class="material-symbols-outlined nav-icon">group</span>Clientes</a>
                    <a class="nav-link" href="../Servicios/GestionServicios.aspx"><span class="material-symbols-outlined nav-icon">room_service</span>Servicios</a>
                    <a aria-current="page" class="nav-link active" href="RegistrarPago.aspx"><span class="material-symbols-outlined nav-icon">payments</span>Pagos</a>
                    <div class="nav-group-title">Administración y reportes</div>
                    <a class="nav-link" href="../Consultas/ConsultaDisponibilidad.aspx"><span class="material-symbols-outlined nav-icon">search</span>Consultas</a>
                    <a class="nav-link" href="../Reportes/ReporteOcupacion.aspx"><span class="material-symbols-outlined nav-icon">bar_chart</span>Reportes</a>
                    <a class="nav-link" href="../Seguridad/RegistroUsuario.aspx"><span class="material-symbols-outlined nav-icon">admin_panel_settings</span>Usuarios</a>
                </nav>
                <div class="sidebar-footer">
                    <div class="user-mini">
                        <div class="avatar"><span class="material-symbols-outlined">person</span></div>
                        <div>
                            <span class="user-name"><asp:Literal ID="ltlNombreUsuario" runat="server" /></span>
                            <span class="user-role"><asp:Literal ID="ltlRol" runat="server" /></span>
                        </div>
                    </div>
                    <asp:LinkButton ID="btnCerrarSesion" runat="server" CssClass="logout-button" OnClick="BtnCerrarSesion_Click">
                        <span class="material-symbols-outlined">logout</span>Cerrar sesión
                    </asp:LinkButton>
                </div>
            </aside>

            <main class="main">
                <asp:Label ID="lblMensaje" runat="server" CssClass="error" />

                <div class="pagos-container">
                    <div class="pagos-card">
                <!-- ===== MODULE HEADER ===== -->
                <div class="module-header">
                    <div>
                        <div class="breadcrumb">
                            <span class="material-symbols-outlined">payments</span>
                            <span>Gestión Financiera • Caja Operativa</span>
                        </div>
                        <h1 class="module-title">Centro de Pagos y Liquidaciones</h1>
                        <p class="module-subtitle">Auditoría en tiempo real, registro de cobros en recepción y balances de huéspedes. • Total recaudado: <asp:Literal ID="ltlTotalRecaudado" runat="server" /></p>
                    <div class="header-actions">
                        <button class="btn btn-primary" type="button" onclick="openPaymentModal()">
                            <span class="material-symbols-outlined">add_card</span>
                            Nuevo Registro
                        </button>
                    </div>
                    </div>
                </div>

                <!-- ===== KPI FINANCIEROS ===== -->
                <div class="kpi-grid">
                    <div class="kpi-card">
                        <div class="kpi-top">
                            <span class="kpi-label">Ingresos del Turno</span>
                            <div class="kpi-icon secondary">
                                <span class="material-symbols-outlined">account_balance_wallet</span>
                            </div>
                        </div>
                        <div class="kpi-value"><asp:Literal ID="ltlIngresosTurno" runat="server" /><asp:Literal ID="ltlTransaccionesHoy" runat="server" visible="false" /></div>
                        <div class="kpi-sub"><span class="trend">+14.2%</span> vs ayer</div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-top">
                            <span class="kpi-label">Saldos por Cobrar</span>
                            <div class="kpi-icon amber">
                                <span class="material-symbols-outlined">pending_actions</span>
                            </div>
                        </div>
                        <div class="kpi-value"><asp:Literal ID="ltlSaldosCobrar" runat="server" /></div>
                        <div class="kpi-sub"><span class="warn"><asp:Literal ID="ltlFoliosPendientes" runat="server" /> folios pendientes</span></div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-top">
                            <span class="kpi-label">Transacciones POS</span>
                            <div class="kpi-icon purple">
                                <span class="material-symbols-outlined">contactless</span>
                            </div>
                        </div>
                        <div class="kpi-value"><asp:Literal ID="ltlTransaccionesPOS" runat="server" /></div>
                        <div class="kpi-sub">Terminal #1 y Terminal #2</div>
                    </div>
                    <div class="kpi-card">
                        <div class="kpi-top">
                            <span class="kpi-label">Efectivo en Caja</span>
                            <div class="kpi-icon surface">
                                <span class="material-symbols-outlined">savings</span>
                            </div>
                        </div>
                        <div class="kpi-value"><asp:Literal ID="ltlEfectivoCaja" runat="server" /></div>
                        <div class="kpi-sub">Cuadre verificado 14:00</div>
                    </div>
                </div>

                <!-- ===== TABLA DE TRANSACCIONES ===== -->
                <div class="table-section">
                    <div class="table-card">
                        <div class="table-header">
                            <div style="display:flex;align-items:center;gap:14px;flex-wrap:wrap;">
                                <span class="table-title">Libro de Transacciones Recientes</span>
                                <span class="table-count" id="tableCount">Total <asp:Literal ID="ltlTotalTransacciones" runat="server" /> hoy</span>
                            </div>
                        </div>
                        <div class="toolbar-row">
                            <div class="search-wrap">
                                <span class="material-symbols-outlined">search</span>
                                <input id="buscarPagos" type="search" placeholder="Buscar por folio, huésped, hab..." autocomplete="off" />
                            </div>
                            <div class="filter-group">
                                <select id="tipoReciboFiltro" class="filter-select" aria-label="Tipo de recibo">
                                    <option value="todos">Recibo: Todos</option>
                                    <option value="pago">Pago de reserva</option>
                                    <option value="rcci">Early Check-in (RCCI)</option>
                                    <option value="rcco">Late Check-out (RCCO)</option>
                                </select>
                                <select id="filtroMetodo" class="filter-select" aria-label="Método de pago">
                                    <option value="todos">Método: Todos</option>
                                    <option value="efectivo">Efectivo</option>
                                    <option value="tarjeta de crédito">T. Crédito</option>
                                    <option value="tarjeta de débito">T. Débito</option>
                                    <option value="transferencia bancaria">Transferencia</option>
                                </select>
                                <select id="filtroEstado" class="filter-select" aria-label="Estado de reserva">
                                    <option value="todos">Estado: Todos</option>
                                </select>
                                <button type="button" class="filter-btn" id="limpiarFiltrosPagos" title="Limpiar filtros">
                                    <span class="material-symbols-outlined">close</span>
                                    Limpiar
                                </button>
                            </div>
                        </div>
                        <div class="table-area">
                            <table id="tablaPagos">
                                <thead>
                                    <tr>
                                        <th>Recibo / Folio</th>
                                        <th>Huésped / Habitación</th>
                                        <th>Método</th>
                                        <th>Fecha y Hora</th>
                                        <th style="text-align:right;">Monto</th>
                                        <th style="text-align:center;">Estado</th>
                                        <th style="text-align:right;">Acción</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Literal ID="ltlPagos" runat="server" />
                                </tbody>
                            </table>
                            <div class="empty-state" id="emptyFiltrosPagos" style="display:none;">
                                <div class="empty-icon"><span class="material-symbols-outlined">search_off</span></div>
                                <p class="empty-title">No hay resultados</p>
                                <p class="empty-desc">Ajuste la búsqueda o los filtros aplicados.</p>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- ===== FOOTER ===== -->
                <div class="table-footer">
                    <div>
                        <span>Mostrando <strong>1</strong> a <strong><asp:Literal ID="ltlTotalPagos" runat="server" /></strong> de <strong><asp:Literal ID="ltlTotalPagos2" runat="server" /></strong> transacciones</span>
                    </div>
                    <div class="pagination">
                        <button class="page-btn" disabled>
                            <span class="material-symbols-outlined">chevron_left</span>
                        </button>
                        <span class="page-current">1</span>
                        <button class="page-btn" disabled>
                            <span class="material-symbols-outlined">chevron_right</span>
                        </button>
                    </div>
                </div>
                    </div>
                </div>
            </main>
        </div>

        <!-- ===== MODAL: REGISTRAR PAGO ===== -->
        <div class="modal-backdrop" id="payment-modal">
            <div class="modal-container">
                <div class="modal-header">
                    <div class="modal-title-group">
                        <div class="modal-icon primary">
                            <span class="material-symbols-outlined">payments</span>
                        </div>
                        <div>
                            <div style="display:flex;align-items:center;">
                                <h2 class="modal-title">Registrar Pago / Abono</h2>
                                <span class="modal-badge">Caja Front Desk</span>
                            </div>
                            <p class="modal-subtitle">Liquide cuentas pendientes o registre pagos parciales de reservas activas.</p>
                        </div>
                    </div>
                    <button class="modal-close" type="button" onclick="closePaymentModal()">
                        <span class="material-symbols-outlined">close</span>
                    </button>
                </div>
                <div class="modal-body">
                    <!-- Guest/Folio Selector -->
                    <div>
                        <div class="form-label">
                            <span>Seleccionar Huésped / Folio de Reserva</span>
                            <span class="link" onclick="alert('Ver detalles del folio próximamente')">Ver detalles del folio →</span>
                        </div>
                        <asp:DropDownList ID="ddlReserva" runat="server" CssClass="asp-dropdown" AutoPostBack="true" OnSelectedIndexChanged="DdlReserva_SelectedIndexChanged" />
                    </div>

                    <!-- Financial Summary -->
                    <asp:Panel ID="pnlConceptoRecargo" runat="server" Visible="false" Style="display:block;margin:0 0 14px;padding:12px 14px;background:#fffbeb;border:1px solid #fde68a;border-radius:8px;font-size:13px;color:#78350f;">
                        <div style="font-weight:800;margin-bottom:4px;">Recargo de check-in / check-out — Voucher <asp:Literal ID="ltlConceptoRecargo" runat="server" /></div>
                        <div style="font-size:12px;"><asp:Literal ID="ltlConceptoRecargoDetalle" runat="server" /></div>
                    </asp:Panel>
                    <div class="summary-grid">
                        <div class="summary-item">
                            <span class="summary-label">Monto Total</span>
                            <span class="summary-value"><asp:Literal ID="ltlTotalReserva" runat="server" /></span>
                            <span class="summary-sub">Estadía + Minibar</span>
                        </div>
                        <div class="summary-item">
                            <span class="summary-label">Ya Abonado</span>
                            <span class="summary-value paid"><asp:Literal ID="ltlPagado" runat="server" /></span>
                            <span class="summary-sub">1 pago previo (Efectivo)</span>
                        </div>
                        <div class="summary-item" style="position:relative;padding-left:12px;border-left:2px solid var(--tertiary-fixed-dim);">
                            <span class="summary-label" style="color:var(--on-tertiary-container);font-weight:800;">Saldo Pendiente</span>
                            <span class="summary-value balance"><asp:Literal ID="ltlSaldo" runat="server" /></span>
                            <span class="summary-sub">Pendiente de liquidación</span>
                        </div>
                    </div>

                    <!-- Amount -->
                    <div>
                        <div class="form-label">
                            <span>Monto a Pagar ($) *</span>
                            <span class="quick-fill-label">Saldo pendiente (<asp:Literal ID="ltlSaldoQuick" runat="server" />)</span>
                        </div>
                        <div class="amount-input-wrap">
                            <span class="amount-prefix">$</span>
                            <asp:TextBox ID="txtMonto" runat="server" CssClass="amount-input" ReadOnly="true" TextMode="Number" step="0.01" placeholder="0.00" />
                            <span class="amount-suffix">USD</span>
                        </div>
                    </div>

                    <!-- Payment Method (visual buttons control value) -->
                    <asp:HiddenField ID="hdnMetodoPago" runat="server" Value="1" />

                    <!-- Visual Payment Method Selector -->
                    <div>
                        <div class="form-label"><span>Método de Pago *</span></div>
                        <div class="method-grid">
                            <button class="method-card active" type="button" onclick="selectMethod(this,'cash')" data-method="cash">
                                <div class="icon"><span class="material-symbols-outlined">payments</span></div>
                                <span class="name">Efectivo</span>
                                <span class="desc">Caja Principal</span>
                            </button>
                            <button class="method-card" type="button" onclick="selectMethod(this,'card_credit')" data-method="card_credit">
                                <div class="icon"><span class="material-symbols-outlined">credit_card</span></div>
                                <span class="name">Tarjeta Crédito</span>
                                <span class="desc">POS Terminal</span>
                            </button>
                            <button class="method-card" type="button" onclick="selectMethod(this,'card_debit')" data-method="card_debit">
                                <div class="icon"><span class="material-symbols-outlined">contactless</span></div>
                                <span class="name">Tarjeta Débito</span>
                                <span class="desc">POS Terminal</span>
                            </button>
                            <button class="method-card" type="button" onclick="selectMethod(this,'transfer')" data-method="transfer">
                                <div class="icon"><span class="material-symbols-outlined">account_balance</span></div>
                                <span class="name">Transferencia</span>
                                <span class="desc">Bco. Nacional / ACH</span>
                            </button>
                        </div>
                    </div>

                    <!-- Voucher & Notes -->
                    <div class="form-row">
                        <div class="form-field">
                            <div class="form-label"><span>N° Voucher / Autorización POS</span></div>
                            <div class="form-input-icon">
                                <asp:TextBox ID="txtVoucherDisplay" runat="server" CssClass="form-input" ReadOnly="true" ClientIDMode="Static" placeholder="Se genera al procesar..." />
                                <span class="material-symbols-outlined">receipt</span>
                            </div>
                        </div>
                        <div class="form-field">
                            <div class="form-label"><span>Concepto / Notas Internas</span></div>
                            <asp:TextBox ID="txtJustificacion" runat="server" CssClass="form-input" placeholder="Observación para contabilidad..." />
                        </div>
                    </div>

                    <!-- Toggle -->
                    <div class="toggle-row">
                        <div class="toggle-label">
                            <span class="material-symbols-outlined">print_connect</span>
                            <div class="toggle-text">
                                <span class="toggle-title">Generar comprobante digital e imprimir recibo</span>
                                <span class="toggle-sub">Se enviará copia al email del huésped</span>
                            </div>
                        </div>
                        <div class="toggle-switch" id="toggleReceipt" onclick="this.classList.toggle('off')"></div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button class="btn-cancel" type="button" onclick="closePaymentModal()">Cancelar</button>
                    <div style="display:flex;align-items:center;gap:12px;">
                        <div class="footer-total">
                            <span class="footer-total-label">Total a procesar</span>
                            <span class="footer-total-value" id="footer-total">$0.00 USD</span>
                        </div>
                        <asp:LinkButton ID="btnConfirmarPago" runat="server" CssClass="btn-confirm" OnClick="BtnGuardarPago_Click" disabled="disabled" ClientIDMode="Static">
                            <span class="material-symbols-outlined">check_circle</span>
                            Confirmar y Procesar Cobro
                        </asp:LinkButton>
                    </div>
                </div>
            </div>
        </div>

        <!-- ===== MODAL: COMPROBANTE ===== -->
        <div class="modal-backdrop receipt-modal" id="receipt-modal">
            <div class="modal-container receipt-container">
                <!-- Top Action Toolbar / Modal Header -->
                <div class="receipt-header">
                    <div class="receipt-header-left">
                        <div class="receipt-header-icon">
                            <span class="material-symbols-outlined">verified</span>
                        </div>
                        <div>
                            <div class="receipt-title">
                                Comprobante Oficial de Pago
                                <span class="receipt-audit-badge">Auditoría PMS</span>
                            </div>
                            <div class="receipt-subtitle">Folio Digital N° <span id="receipt-folio">REC-001</span> • Transacción Completada</div>
                        </div>
                    </div>
                    <div class="receipt-actions">
                        <button class="btn-receipt-action" type="button" onclick="window.print()" title="Imprimir Recibo">
                            <span class="material-symbols-outlined">print</span>
                            <span class="btn-rx-label">Imprimir</span>
                        </button>
                        <button class="btn-receipt-action" type="button" onclick="alert('Descargando PDF...')" title="Descargar PDF Fiscal">
                            <span class="material-symbols-outlined">download</span>
                            <span class="btn-rx-label">Descargar PDF</span>
                        </button>
                        <button class="btn-receipt-action" type="button" onclick="alert('Enviando correo...')" title="Enviar copia por Correo">
                            <span class="material-symbols-outlined">mail</span>
                            <span class="btn-rx-label">Enviar Correo</span>
                        </button>
                        <button class="btn-receipt-action btn-rx-close" type="button" onclick="closeReceiptModal()" title="Cerrar ventana" aria-label="Cerrar ventana">
                            <span class="material-symbols-outlined">close</span>
                        </button>
                    </div>
                </div>

                <!-- Scrollable Printable Folio Body -->
                <div class="receipt-body">
                    <!-- Printable Watermark / Header Card -->
                    <div class="receipt-brand-card">
                        <!-- Hotel Solaris Identity Brand Block -->
                        <div class="receipt-brand">
                            <div class="receipt-logo">
                                <img src="../../Content/img/hotel-solaris-logo.svg" alt="Hotel Solaris" style="width:100%;height:100%;object-fit:contain;" />
                            </div>
                            <div>
                                <div class="receipt-hotel-name">HOTEL SOLARIS</div>
                                <div class="receipt-hotel-type">LUXURY RESORT &amp; CONVENTION CENTER</div>
                                <div class="receipt-info">
                                    Hotel Solaris Panamá S.A. • RUC: 155-234-987 D.V. 42<br />
                                    Avenida Balboa &amp; Calle 50, Ciudad de Panamá • Tel: +507 833-9000<br />
                                    <span style="color:var(--secondary);">facturacion@hotelsolaris.com</span>
                                </div>
                            </div>
                        </div>
                        <!-- Receipt Badge & Document Metadata -->
                        <div class="receipt-doc-meta">
                            <div class="receipt-fiscal-badge">
                                <span class="dot"></span>
                                <span>Comprobante Fiscal</span>
                            </div>
                            <span class="receipt-doc-number" id="receipt-comprobante">#REC-001</span>
                            <span class="receipt-doc-serie" id="receipt-serie">SERIE B - CAJA 01</span>
                            <div class="receipt-doc-date">
                                <span class="receipt-doc-date-label">Fecha &amp; Hora:</span>
                                <span class="receipt-doc-date-value" id="receipt-fecha">01/09/2026 • 19:40 hrs</span>
                            </div>
                        </div>
                    </div>

                    <!-- Meta Grid: Guest Info vs Front Desk Operator -->
                    <div class="receipt-meta-grid">
                        <!-- Guest Column -->
                        <div class="receipt-meta-card">
                            <span class="receipt-meta-card-title">
                                <span class="material-symbols-outlined">person</span>
                                Datos del Huésped / Titular
                            </span>
                            <div class="receipt-meta-card-body">
                                <span class="receipt-guest-name" id="receipt-cliente">Diana Pinilla</span>
                                <div class="receipt-doc-line">Doc. Identidad: <strong id="receipt-documento">8-213-5343</strong></div>
                                <div class="receipt-meta-chips">
                                    <span class="receipt-chip">
                                        <span class="material-symbols-outlined">bed</span>
                                        Habitación: <strong id="receipt-habitacion">104 - Suite Presidencial</strong>
                                    </span>
                                    <span class="receipt-chip">
                                        <span class="material-symbols-outlined">book_online</span>
                                        Reserva: <strong id="receipt-reserva">#RES-002</strong>
                                    </span>
                                    <span class="receipt-chip">
                                        <span class="material-symbols-outlined">group</span>
                                        Huéspedes: <strong id="receipt-huespedes">2</strong>
                                    </span>
                                </div>
                            </div>
                        </div>
                        <!-- PMS Operational Information -->
                        <div class="receipt-meta-card">
                            <span class="receipt-meta-card-title">
                                <span class="material-symbols-outlined">assignment_ind</span>
                                Auditoría &amp; Atención de Caja
                            </span>
                            <div class="receipt-meta-card-body receipt-audit-rows">
                                <div class="receipt-audit-row">
                                    <span class="receipt-audit-label">Atendido por:</span>
                                    <span class="receipt-audit-value" id="receipt-usuario">Administrador General</span>
                                </div>
                                <div class="receipt-audit-row">
                                    <span class="receipt-audit-label">Estación PMS:</span>
                                    <span class="receipt-audit-value" id="receipt-estacion">TERMINAL-DESK-01</span>
                                </div>
                                <div class="receipt-audit-row">
                                    <span class="receipt-audit-label">Método Liquidado:</span>
                                    <span class="receipt-audit-chip" id="receipt-metodo">Efectivo</span>
                                </div>
                                <div class="receipt-audit-row">
                                    <span class="receipt-audit-label">Voucher / Ref:</span>
                                    <span class="receipt-audit-value receipt-audit-ref" id="receipt-voucher">efect-001</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Breakdown Concepts Table -->
                    <div class="receipt-table">
                        <div class="receipt-table-header">
                            <span class="rt-col-desc">Descripción del Cargo &amp; Servicios</span>
                            <span class="rt-col-cant">Cant. / Noches</span>
                            <span class="rt-col-precio">Precio Unitario</span>
                            <span class="rt-col-total">Total Cargo</span>
                        </div>
                        <div class="receipt-table-row">
                            <div class="rt-col-desc">
                                <span class="rt-desc-name">Hospedaje</span>
                                <span class="rt-desc-sub" id="receipt-desc-hab">Estadía • Habitación</span>
                            </div>
                            <span class="rt-col-cant">1</span>
                            <span class="rt-col-precio" id="receipt-subtotal">$45.00</span>
                            <span class="rt-col-total" id="receipt-subtotal2">$45.00</span>
                        </div>
                        <div class="receipt-table-row receipt-table-row-alt">
                            <div class="rt-col-desc">
                                <span class="rt-desc-name">Impuesto ITBMS / Tasa Turística Hotelera (7%)</span>
                                <span class="rt-desc-sub">Ley General de Hospedaje Nacional • Gravamen 7%</span>
                            </div>
                            <span class="rt-col-cant">7%</span>
                            <span class="rt-col-precio" id="receipt-impuesto">$3.15</span>
                            <span class="rt-col-total" id="receipt-impuesto2">$3.15</span>
                        </div>
                    </div>

                    <!-- Summary & Status Block -->
                    <div class="receipt-summary-grid">
                        <!-- Left Status & Validation Badges -->
                        <div class="receipt-status-box">
                            <div class="receipt-status-top">
                                <span class="receipt-paid-badge" id="receipt-estado">
                                    <span class="material-symbols-outlined">check_circle</span>
                                    PAGADO Y SALDADO
                                </span>
                                <span class="receipt-tx-number">Transacción #<span id="receipt-transaccion">TX-984210</span></span>
                            </div>
                            <div class="receipt-pos-box">
                                <div class="receipt-pos-icon">
                                    <span class="material-symbols-outlined">contactless</span>
                                </div>
                                <div class="receipt-pos-info">
                                    <span class="receipt-pos-title" id="receipt-pos-titulo">Procesado Vía Caja Principal</span>
                                    <span class="receipt-pos-detail" id="receipt-pos-detalle">Efectivo • Ref: efect-001</span>
                                </div>
                            </div>
                            <p class="receipt-legal">
                                Este comprobante certifica que el huésped ha satisfecho íntegramente los cargos correspondientes al folio detallado. Válido como soporte fiscal ante la autoridad tributaria correspondiente.
                            </p>
                        </div>
                        <!-- Right Financial Summary Box -->
                        <div class="receipt-financial-box">
                            <div class="receipt-financial-row">
                                <span>Subtotal Neto:</span>
                                <span id="receipt-subtotal-usd">$45.00 USD</span>
                            </div>
                            <div class="receipt-financial-row">
                                <span>Impuesto ITBMS (7%):</span>
                                <span id="receipt-impuesto-usd">$3.15 USD</span>
                            </div>
                            <div class="receipt-financial-row">
                                <span>Descuentos / Retenciones:</span>
                                <span id="receipt-descuento">$0.00 USD</span>
                            </div>
                            <div class="receipt-total" id="receipt-total-box">
                                <span class="receipt-total-label">TOTAL COBRADO &amp; LIQUIDADO</span>
                                <div class="receipt-total-line">
                                    <span class="receipt-total-value" id="receipt-total">$48.15</span>
                                    <span class="receipt-total-currency">USD NET</span>
                                </div>
                            </div>
                        </div>
                    </div>

                    <!-- Footer: QR Code & Signature Block -->
                    <div class="receipt-qr-sign">
                        <div class="receipt-qr-left">
                            <div class="receipt-qr-box">
                                <svg class="receipt-qr-svg" fill="currentColor" height="84" viewBox="0 0 100 100" width="84">
                                    <path d="M0,0 h30 v30 h-30 z M6,6 v18 h18 v-18 z M10,10 h10 v10 h-10 z"></path>
                                    <path d="M70,0 h30 v30 h-30 z M76,6 v18 h18 v-18 z M80,10 h10 v10 h-10 z"></path>
                                    <path d="M0,70 h30 v30 h-30 z M6,76 v18 h18 v-18 z M10,80 h10 v10 h-10 z"></path>
                                    <rect height="6" width="6" x="36" y="6"></rect>
                                    <rect height="6" width="12" x="48" y="6"></rect>
                                    <rect height="12" width="6" x="36" y="18"></rect>
                                    <rect height="6" width="6" x="48" y="24"></rect>
                                    <rect height="14" width="6" x="58" y="16"></rect>
                                    <rect height="12" width="6" x="6" y="36"></rect>
                                    <rect height="6" width="12" x="18" y="42"></rect>
                                    <rect height="12" width="12" x="36" y="36"></rect>
                                    <rect height="6" width="10" x="54" y="36"></rect>
                                    <rect height="8" width="8" x="70" y="38"></rect>
                                    <rect height="6" width="10" x="84" y="36"></rect>
                                    <rect height="8" width="8" x="40" y="54"></rect>
                                    <rect height="14" width="8" x="54" y="48"></rect>
                                    <rect height="10" width="6" x="68" y="52"></rect>
                                    <rect height="6" width="14" x="80" y="48"></rect>
                                    <rect height="6" width="8" x="36" y="70"></rect>
                                    <rect height="14" width="6" x="50" y="68"></rect>
                                    <rect height="6" width="14" x="62" y="76"></rect>
                                    <rect height="12" width="14" x="42" y="82"></rect>
                                    <rect height="6" width="8" x="62" y="88"></rect>
                                    <rect height="12" width="14" x="80" y="72"></rect>
                                    <rect height="6" width="8" x="86" y="88"></rect>
                                </svg>
                            </div>
                            <div class="receipt-qr-text">
                                <span class="receipt-qr-title">Validación Fiscal Digital</span>
                                <span class="receipt-qr-label">Firma Electrónica SHA256:</span>
                                <code class="receipt-qr-hash" id="receipt-sha">8f3b20e9a14c6d8847b2c914e10b429</code>
                                <span class="receipt-qr-verify">Verificado por DGI Panamá • Sistema Hotel Solaris PMS</span>
                            </div>
                        </div>
                        <div class="receipt-sign-block">
                            <div class="receipt-sign-line">
                                <svg class="receipt-sign-svg" fill="none" height="32" stroke="currentColor" stroke-linecap="round" stroke-width="2" viewBox="0 0 140 32" width="140">
                                    <path d="M5 24 C20 8, 30 28, 45 12 C55 2, 60 26, 75 16 C90 8, 95 24, 110 14 C120 8, 130 18, 135 15"></path>
                                </svg>
                            </div>
                            <div class="receipt-sign-rule"></div>
                            <span class="receipt-sign-title">Firma Autorizada de Caja</span>
                            <span class="receipt-sign-role" id="receipt-firma-rol">Administrador General • Solaris Desk</span>
                        </div>
                    </div>
                </div>

                <!-- Modal Footer Action Area -->
                <div class="receipt-footer">
                    <span class="receipt-footer-text">
                        <span class="material-symbols-outlined">lock</span>
                        Transacción cifrada y registrada en base de datos contable
                    </span>
                    <button class="btn-confirm" type="button" onclick="closeReceiptModal()">
                        <span class="material-symbols-outlined">check</span>
                        Cerrar Comprobante
                    </button>
                </div>
            </div>
        </div>

        <!-- ===== MODAL: AGREGAR CARGO EXTRA ===== -->
        <div class="modal-backdrop extra-charge-modal" id="extra-charge-modal">
            <div class="modal-container">
                <div class="modal-header">
                    <div class="modal-title-group">
                        <div class="modal-icon" style="background:#d1fae5;color:#065f46;">
                            <span class="material-symbols-outlined">add_circle</span>
                        </div>
                        <div>
                            <div style="display:flex;align-items:center;">
                                <h2 class="modal-title">Agregar Cargo Extra</h2>
                                <span class="modal-badge">Folio PMS</span>
                            </div>
                            <p class="modal-subtitle">Cargue consumos de servicios o extras directamente a la cuenta del huésped.</p>
                        </div>
                    </div>
                    <button class="modal-close" type="button" onclick="closeExtraChargeModal()">
                        <span class="material-symbols-outlined">close</span>
                    </button>
                </div>
                <div class="modal-body">
                    <!-- Room Selector -->
                    <div>
                        <div class="form-label">
                            <span>Habitación & Huésped Asignado</span>
                            <span class="link" style="color:#059669;">Cuenta activa</span>
                        </div>
                        <div class="ec-room-selector" onclick="alert('Selector de habitaciones')">
                            <div class="ec-room-icon">
                                <span class="material-symbols-outlined">king_bed</span>
                            </div>
                            <div class="ec-room-info">
                                <span class="ec-room-number">Hab. 208</span>
                                <span class="ec-room-guest">Carlos Mendoza (Reserva #002)</span>
                            </div>
                            <span class="material-symbols-outlined" style="color:var(--outline);">expand_more</span>
                        </div>
                    </div>

                    <!-- Category Chips -->
                    <div>
                        <div class="form-label"><span>Categoría del Consumo</span></div>
                        <div class="ec-category-chips">
                            <button class="ec-chip active" type="button">
                                <span class="material-symbols-outlined">local_dining</span>
                                Room Service
                            </button>
                            <button class="ec-chip" type="button">
                                <span class="material-symbols-outlined">liquor</span>
                                Minibar
                            </button>
                            <button class="ec-chip" type="button">
                                <span class="material-symbols-outlined">laundry</span>
                                Lavandería
                            </button>
                            <button class="ec-chip" type="button">
                                <span class="material-symbols-outlined">spa</span>
                                Spa
                            </button>
                            <button class="ec-chip" type="button">
                                <span class="material-symbols-outlined">schedule</span>
                                Late Check-Out
                            </button>
                            <button class="ec-chip" type="button">
                                <span class="material-symbols-outlined">more_horiz</span>
                                Otros
                            </button>
                        </div>
                    </div>

                    <!-- Product & Price -->
                    <div class="ec-product-row">
                        <div>
                            <div class="form-label"><span>Artículo o Servicio</span></div>
                            <div style="position:relative;">
                                <span class="material-symbols-outlined" style="position:absolute;left:12px;top:50%;transform:translateY(-50%);color:var(--outline);font-size:18px;pointer-events:none;">restaurant</span>
                                <select class="form-input" style="padding-left:40px;">
                                    <option value="35.00">Cena Ejecutiva Room Service + Vino Tinto ($35.00)</option>
                                    <option value="18.50">Desayuno Americano Express ($18.50)</option>
                                    <option value="22.00">Botella de Vino Cabernet Selección ($22.00)</option>
                                    <option value="14.00">Tabla de Quesos Artesanales Solaris ($14.00)</option>
                                    <option value="9.50">Club Sándwich Premium ($9.50)</option>
                                </select>
                            </div>
                        </div>
                        <div>
                            <div class="form-label"><span>Precio Unitario ($)</span></div>
                            <div class="amount-input-wrap">
                                <span class="amount-prefix" style="font-size:14px;font-weight:700;">$</span>
                                <input class="form-input" type="number" step="0.50" value="35.00" style="padding-left:28px;text-align:right;font-weight:700;" />
                            </div>
                        </div>
                    </div>

                    <!-- Quantity & Subtotal -->
                    <div class="ec-quantity-row">
                        <span class="ec-quantity-label">Cantidad</span>
                        <div class="ec-quantity-controls">
                            <button class="ec-qty-btn" type="button" onclick="changeQty(-1)">
                                <span class="material-symbols-outlined">remove</span>
                            </button>
                            <span class="ec-qty-value" id="qty-value">1</span>
                            <button class="ec-qty-btn" type="button" onclick="changeQty(1)">
                                <span class="material-symbols-outlined">add</span>
                            </button>
                        </div>
                        <div style="text-align:right;">
                            <span style="font-size:10px;color:var(--on-surface-variant);text-transform:uppercase;">Total a Imputar:</span>
                            <span class="ec-subtotal" id="ec-subtotal">$35.00</span>
                        </div>
                    </div>

                    <!-- Settlement Type -->
                    <div>
                        <div class="form-label"><span>Modalidad de Cobro</span></div>
                        <div class="ec-radio-group">
                            <label class="ec-radio-card active">
                                <input type="radio" name="settlement" value="folio" checked="checked" style="display:none;" />
                                <div class="ec-radio-content">
                                    <span class="ec-radio-title">
                                        <span class="material-symbols-outlined">apartment</span>
                                        Cargar al folio de habitación
                                    </span>
                                    <span class="ec-radio-desc">Se acumulará para ser saldado al momento del Check-Out o liquidación final de la estancia.</span>
                                </div>
                            </label>
                            <label class="ec-radio-card">
                                <input type="radio" name="settlement" value="immediate" style="display:none;" />
                                <div class="ec-radio-content">
                                    <span class="ec-radio-title">
                                        <span class="material-symbols-outlined">credit_card</span>
                                        Cobrar de inmediato en caja
                                    </span>
                                    <span class="ec-radio-desc">Liquida ahora vía Tarjeta, Efectivo o Transferencia directa en el TPV de recepción.</span>
                                </div>
                            </label>
                        </div>
                    </div>

                    <!-- Observations -->
                    <div>
                        <div class="form-label">
                            <span>Observaciones / Detalle Interno</span>
                            <span style="color:var(--outline);font-size:11px;text-transform:none;">Visible en comprobante</span>
                        </div>
                        <textarea class="ec-textarea" rows="2" placeholder="Ej: Entregado a las 20:15 hrs por mozo J. Morales. Firma conforme en comanda.">Entregado a las 20:15 hrs</textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <div class="ec-footer-info">
                        <span class="material-symbols-outlined">shield</span>
                        Operador: Administrador General
                    </div>
                    <div style="display:flex;align-items:center;gap:12px;">
                        <button class="btn-cancel" type="button" onclick="closeExtraChargeModal()">Cancelar</button>
                        <button class="btn-confirm" type="button" onclick="saveExtraCharge()">
                            <span class="material-symbols-outlined">check</span>
                            Guardar y Cargar a Habitación
                        </button>
                    </div>
                </div>
            </div>
        </div>

        <!-- POS Simulation Modal -->
        <div class="modal-backdrop pos-modal" id="pos-modal">
            <div class="modal-container" style="max-width:400px;text-align:center;padding:40px 30px;">
                <div id="pos-processing">
                    <div class="pos-spinner"></div>
                    <div style="font-size:18px;font-weight:600;margin-top:20px;">Procesando en terminal...</div>
                    <div style="font-size:13px;color:var(--outline);margin-top:8px;">Conectando con <span id="pos-method-name">Tarjeta</span> POS</div>
                </div>
                <div id="pos-success" style="display:none;">
                    <div style="width:70px;height:70px;border-radius:50%;background:rgba(34,197,94,0.12);display:flex;align-items:center;justify-content:center;margin:0 auto;">
                        <span class="material-symbols-outlined" style="font-size:36px;color:#22c55e;">check_circle</span>
                    </div>
                    <div style="font-size:18px;font-weight:600;margin-top:16px;">Transacción aprobada</div>
                    <div style="font-size:13px;color:var(--outline);margin-top:6px;">Voucher generado automáticamente</div>
                </div>
            </div>
        </div>

        <!-- Toast Notification -->
        <div class="toast" id="toast">
            <div class="toast-icon">
                <span class="material-symbols-outlined">check</span>
            </div>
            <div class="toast-content">
                <span class="toast-title">Cargo Registrado con Éxito</span>
                <span class="toast-sub">$35.00 imputados a Habitación 208</span>
            </div>
        </div>
        <asp:HiddenField ID="hdnModalPagoAbierto" runat="server" Value="0" />
    </form>
    <script>
        // Payment Modal
        function openPaymentModal() { document.getElementById('payment-modal').classList.add('visible'); document.getElementById('<%= hdnModalPagoAbierto.ClientID %>').value = '1'; updateFooterTotal(); habilitarBotonPago(true); }
        function closePaymentModal() { document.getElementById('payment-modal').classList.remove('visible'); document.getElementById('<%= hdnModalPagoAbierto.ClientID %>').value = '0'; resetPaymentForm(); }

        var metodoActual = 1;

        function selectMethod(btn, method) {
            document.querySelectorAll('.method-card').forEach(function(b) { b.classList.remove('active'); });
            btn.classList.add('active');
            var ids = { cash: 1, card_credit: 2, card_debit: 3, transfer: 4 };
            metodoActual = ids[method] || 1;
            document.getElementById('<%= hdnMetodoPago.ClientID %>').value = metodoActual;            if (method === 'card_credit' || method === 'card_debit') {
                var nombreMetodo = (method === 'card_credit') ? 'Tarjeta de Crédito' : 'Tarjeta de Débito';
                habilitarBotonPago(false);
                mostrarModalPOS(nombreMetodo);
            } else {
                habilitarBotonPago(true);
            }
        }

        function mostrarModalPOS(nombreMetodo) {
            var modal = document.getElementById('pos-modal');
            var processing = document.getElementById('pos-processing');
            var success = document.getElementById('pos-success');
            processing.style.display = 'block';
            success.style.display = 'none';
            document.getElementById('pos-method-name').textContent = nombreMetodo;
            modal.classList.add('visible');
            setTimeout(function() {
                processing.style.display = 'none';
                success.style.display = 'block';
                setTimeout(function() {
                    modal.classList.remove('visible');
                    habilitarBotonPago(true);
                }, 1200);
            }, 2000);
        }

        function habilitarBotonPago(habilitar) {
            var btn = document.getElementById('btnConfirmarPago');
            if (btn) {
                if (habilitar) {
                    btn.removeAttribute('disabled');
                    btn.style.opacity = '1';
                    btn.style.cursor = 'pointer';
                    btn.style.pointerEvents = 'auto';
                } else {
                    btn.setAttribute('disabled', 'disabled');
                    btn.style.opacity = '0.5';
                    btn.style.cursor = 'not-allowed';
                    btn.style.pointerEvents = 'none';
                }
            }
        }

        function resetPaymentForm() {
            metodoActual = 1;
            document.getElementById('<%= hdnMetodoPago.ClientID %>').value = 1;            document.querySelectorAll('.method-card').forEach(function(b) { b.classList.remove('active'); });
            document.querySelector('.method-card[data-method="cash"]').classList.add('active');
            habilitarBotonPago(true);
        }

        function updateFooterTotal() {
            var inp = document.getElementById('<%= txtMonto.ClientID %>');
            var disp = document.getElementById('footer-total');
            if (inp && disp) {
                var val = parseFloat(inp.value) || 0;
                disp.textContent = '$' + val.toFixed(2) + ' USD';
            }
        }
        document.getElementById('<%= txtMonto.ClientID %>').addEventListener('input', updateFooterTotal);

        // Receipt Modal
        function openReceiptModal() { document.getElementById('receipt-modal').classList.add('visible'); }
        function closeReceiptModal() { document.getElementById('receipt-modal').classList.remove('visible'); }

        function abrirComprobante(boton) {
            var d = boton.dataset;
            var voucher = d.voucher || 'REC-001';
            var idPago = d.id || '';
            var monto = parseFloat(d.monto) || 0;
            var subtotal = parseFloat(d.subtotal) || 0;
            var impuesto = parseFloat(d.impuestos) || 0;
            var descuento = parseFloat(d.descuento) || 0;
            var totalReserva = parseFloat(d.total) || 0;
            var huespedes = d.huespedes || '0';
            var metodo = d.metodo || '';

            document.getElementById('receipt-folio').textContent = voucher;
            document.getElementById('receipt-comprobante').textContent = '#' + voucher;
            document.getElementById('receipt-fecha').textContent = d.fecha || '';
            document.getElementById('receipt-cliente').textContent = d.cliente || '';
            document.getElementById('receipt-documento').textContent = d.documento || '';
            document.getElementById('receipt-habitacion').textContent = d.habitacion || '';
            document.getElementById('receipt-desc-hab').textContent = 'Estadía • Habitación ' + (d.habitacion || '');
            document.getElementById('receipt-reserva').textContent = d.reserva ? '#RES-' + d.reserva : '';
            document.getElementById('receipt-huespedes').textContent = huespedes;
            document.getElementById('receipt-metodo').textContent = metodo;
            document.getElementById('receipt-voucher').textContent = voucher;
            document.getElementById('receipt-usuario').textContent = d.usuario || '';
            document.getElementById('receipt-estacion').textContent = 'TERMINAL-DESK-01';
            document.getElementById('receipt-transaccion').textContent = 'TX-' + idPago;

            document.getElementById('receipt-subtotal').textContent = '$' + subtotal.toFixed(2);
            document.getElementById('receipt-subtotal2').textContent = '$' + subtotal.toFixed(2);
            document.getElementById('receipt-subtotal-usd').textContent = '$' + subtotal.toFixed(2) + ' USD';
            document.getElementById('receipt-impuesto').textContent = '$' + impuesto.toFixed(2);
            document.getElementById('receipt-impuesto2').textContent = '$' + impuesto.toFixed(2);
            document.getElementById('receipt-impuesto-usd').textContent = '$' + impuesto.toFixed(2) + ' USD';
            document.getElementById('receipt-descuento').textContent = '$' + descuento.toFixed(2) + ' USD';
            document.getElementById('receipt-total').textContent = '$' + monto.toFixed(2);

            var posTitulo = document.getElementById('receipt-pos-titulo');
            var posDetalle = document.getElementById('receipt-pos-detalle');
            var metodoLower = metodo.toLowerCase();
            if (metodoLower.indexOf('efectivo') !== -1) {
                posTitulo.textContent = 'Procesado Vía Caja Principal';
                posDetalle.textContent = metodo + ' • Ref: ' + voucher;
            } else if (metodoLower.indexOf('crédito') !== -1 || metodoLower.indexOf('debito') !== -1 || metodoLower.indexOf('débito') !== -1 || metodoLower.indexOf('tarjeta') !== -1) {
                posTitulo.textContent = 'Procesado Vía Terminal POS Red Enlace';
                posDetalle.textContent = metodo + ' • Auth: ' + idPago + ' • Ref: ' + voucher;
            } else if (metodoLower.indexOf('transferencia') !== -1) {
                posTitulo.textContent = 'Procesado Vía Transferencia Bancaria';
                posDetalle.textContent = metodo + ' • Ref: ' + voucher;
            } else {
                posTitulo.textContent = 'Procesado Vía ' + metodo;
                posDetalle.textContent = metodo + ' • Ref: ' + voucher;
            }

            document.getElementById('receipt-sha').textContent = generarHash(idPago, monto, voucher);

            openReceiptModal();
            return false;
        }

        function generarHash(idPago, monto, voucher) {
            var input = String(idPago) + '|' + monto.toFixed(2) + '|' + voucher + '|HOTEL-SOLARIS-PMS';
            var h1 = 0x811c9dc5, h2 = 0x01000193, h3 = 0xdeadbeef, h4 = 0xfeedface;
            for (var i = 0; i < input.length; i++) {
                var c = input.charCodeAt(i);
                h1 = Math.imul(h1 ^ c, 0x01000193) >>> 0;
                h2 = Math.imul(h2 + c, 0x85ebca6b) >>> 0;
                h3 = Math.imul(h3 ^ (c + i), 0xc2b2ae35) >>> 0;
                h4 = Math.imul(h4 + (c << (i % 7)), 0x27d4eb2f) >>> 0;
            }
            function hex(n, len) {
                var s = n.toString(16);
                while (s.length < len) { s = '0' + s; }
                return s.slice(-len);
            }
            return hex(h1, 8) + hex(h2, 8) + hex(h3, 8) + hex(h4, 8);
        }

        // Extra Charge Modal
        function openExtraChargeModal() { document.getElementById('extra-charge-modal').classList.add('visible'); }
        function closeExtraChargeModal() { document.getElementById('extra-charge-modal').classList.remove('visible'); }
        function changeQty(delta) {
            var el = document.getElementById('qty-value');
            var val = parseInt(el.textContent) || 1;
            if (val + delta >= 1) {
                el.textContent = val + delta;
                updateSubtotal();
            }
        }
        function updateSubtotal() {
            var qty = parseInt(document.getElementById('qty-value').textContent) || 1;
            var price = parseFloat(document.querySelector('.ec-product-row input[type="number"]').value) || 0;
            document.getElementById('ec-subtotal').textContent = '$' + (qty * price).toFixed(2);
        }
        function saveExtraCharge() {
            var btn = document.querySelector('#extra-charge-modal .btn-confirm');
            btn.innerHTML = '<span class="material-symbols-outlined" style="animation:spin 1s linear infinite;">sync</span> Cargando...';
            setTimeout(function() {
                showToast();
                closeExtraChargeModal();
                btn.innerHTML = '<span class="material-symbols-outlined">check</span> Guardar y Cargar a Habitación';
            }, 400);
        }
        function showToast() {
            var toast = document.getElementById('toast');
            toast.classList.add('visible');
            setTimeout(function() { toast.classList.remove('visible'); }, 3500);
        }

        // Category chips
        document.querySelectorAll('.ec-chip').forEach(function(chip) {
            chip.addEventListener('click', function() {
                document.querySelectorAll('.ec-chip').forEach(function(c) { c.classList.remove('active'); });
                this.classList.add('active');
            });
        });

        // Radio cards
        document.querySelectorAll('.ec-radio-card').forEach(function(card) {
            card.addEventListener('click', function() {
                document.querySelectorAll('.ec-radio-card').forEach(function(c) { c.classList.remove('active'); });
                this.classList.add('active');
                this.querySelector('input[type="radio"]').checked = true;
            });
        });

        // Close on backdrop click
        ['receipt-modal', 'extra-charge-modal', 'pos-modal'].forEach(function(id) {
            document.getElementById(id).addEventListener('click', function(e) {
                if (e.target === this) this.classList.remove('visible');
            });
        });
        document.getElementById('payment-modal').addEventListener('click', function(e) {
            if (e.target === this) closePaymentModal();
        });

        // Escape key
        document.addEventListener('keydown', function(e) {
            if (e.key === 'Escape') {
                closePaymentModal();
                closeReceiptModal();
                closeExtraChargeModal();
                document.getElementById('pos-modal').classList.remove('visible');
            }
        });

        // ===== FILTROS LIBRO DE TRANSACCIONES =====
        (function () {
            function normalizar(v) { return (v || '').toString().toLowerCase().trim(); }
            function valorSelect(id) {
                var el = document.getElementById(id);
                return el ? normalizar(el.value) : 'todos';
            }
            function generarOpcionesEstado() {
                var sel = document.getElementById('filtroEstado');
                if (!sel) return;
                var vistos = {};
                document.querySelectorAll('#tablaPagos tbody tr[data-estado]').forEach(function (tr) {
                    var e = tr.getAttribute('data-estado');
                    if (e && !vistos[e]) vistos[e] = true;
                });
                Object.keys(vistos).sort().forEach(function (e) {
                    var opt = document.createElement('option');
                    opt.value = e;
                    opt.textContent = e.replace(/\b\w/g, function (c) { return c.toUpperCase(); });
                    sel.appendChild(opt);
                });
            }
            function aplicarFiltrosPagos() {
                var q = normalizar((document.getElementById('buscarPagos') || {}).value);
                var tipo = valorSelect('tipoReciboFiltro');
                var metodo = valorSelect('filtroMetodo');
                var estado = valorSelect('filtroEstado');
                var filas = document.querySelectorAll('#tablaPagos tbody tr[data-voucher]');
                var visibles = 0;
                filas.forEach(function (tr) {
                    var ok = true;
                    if (q) {
                        var texto = normalizar(tr.getAttribute('data-busqueda') || tr.textContent);
                        if (texto.indexOf(q) === -1) ok = false;
                    }
                    if (ok && tipo !== 'todos' && normalizar(tr.getAttribute('data-tipo')) !== tipo) ok = false;
                    if (ok && metodo !== 'todos' && normalizar(tr.getAttribute('data-metodo')) !== metodo) ok = false;
                    if (ok && estado !== 'todos' && normalizar(tr.getAttribute('data-estado')) !== estado) ok = false;
                    tr.style.display = ok ? '' : 'none';
                    if (ok) visibles++;
                });
                var vacio = document.getElementById('emptyFiltrosPagos');
                var hayDatos = filas.length > 0;
                var sinCoincidencias = hayDatos && visibles === 0;
                if (vacio) vacio.style.display = sinCoincidencias ? 'block' : 'none';
                var tabla = document.getElementById('tablaPagos');
                if (tabla) tabla.style.display = sinCoincidencias ? 'none' : '';
                var count = document.getElementById('tableCount');
                if (count) count.textContent = 'Mostrando ' + visibles + ' de ' + filas.length;
                var footerFines = document.querySelectorAll('.table-footer strong');
                if (footerFines.length >= 3) {
                    footerFines[0].textContent = visibles > 0 ? '1' : '0';
                    footerFines[1].textContent = String(visibles);
                    footerFines[2].textContent = String(hayDatos ? filas.length : 0);
                }
            }
            document.addEventListener('DOMContentLoaded', function () {
                generarOpcionesEstado();
                var buscar = document.getElementById('buscarPagos');
                if (buscar) buscar.addEventListener('input', aplicarFiltrosPagos);
                ['tipoReciboFiltro', 'filtroMetodo', 'filtroEstado'].forEach(function (id) {
                    var el = document.getElementById(id);
                    if (el) el.addEventListener('change', aplicarFiltrosPagos);
                });
                var limpiar = document.getElementById('limpiarFiltrosPagos');
                if (limpiar) limpiar.addEventListener('click', function () {
                    if (buscar) buscar.value = '';
                    ['tipoReciboFiltro', 'filtroMetodo', 'filtroEstado'].forEach(function (id) {
                        var el = document.getElementById(id);
                        if (el) el.value = 'todos';
                    });
                    aplicarFiltrosPagos();
                });
                aplicarFiltrosPagos();
            });
        })();

        // Spin animation + POS spinner + disabled button
        var style = document.createElement('style');
        style.textContent = '@keyframes spin { from { transform: rotate(0deg); } to { transform: rotate(360deg); } } .pos-spinner { width:50px;height:50px;border:4px solid var(--outline-light,#e2e8f0);border-top-color:var(--primary,#6366f1);border-radius:50%;margin:0 auto;animation:spin 1s linear infinite; } .btn-confirm[disabled],.btn-confirm:disabled { opacity:0.5 !important;cursor:not-allowed !important;pointer-events:none !important; }';
        document.head.appendChild(style);
    </script>
    <script src="../../Scripts/hotel-design.js"></script>
</body>
</html>

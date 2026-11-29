<%@ Page Title="Gestión de inventario" ResponseEncoding="utf-8" Language="C#" MasterPageFile="~/Contabilidad.Master" AutoEventWireup="true" CodeBehind="Gestion.aspx.cs" Inherits="trabajo_ing_software.Gestion" %>
<asp:Content ID="Estilos" ContentPlaceHolderID="EstilosPagina" runat="server">
    <style>
        .badge-mov {
            display: inline-block;
            padding: 3px 10px;
            border-radius: 999px;
            font-size: 11.5px;
            font-weight: 600;
            white-space: nowrap;
        }
        .badge-mov-entrada { background: #E8F8F0; color: #1E8449; border: 1px solid #A9DFBF; }
        .badge-mov-salida { background: #EBF3FA; color: #1F618D; border: 1px solid #AED6F1; }
        .badge-mov-ajuste-pos { background: #E8F6F3; color: #148F77; border: 1px solid #A3E4D7; }
        .badge-mov-ajuste-neg { background: #FDEDEC; color: #B03A2E; border: 1px solid #F5B7B1; }
        .badge-alerta-bajo { background: #FEF9E7; color: #9A7D0A; border: 1px solid #F9E79F; }
        .badge-alerta-sin { background: #FDEDEC; color: #B03A2E; border: 1px solid #F5B7B1; }
        .badge-alerta-vencer { background: #FEF5E7; color: #B9770E; border: 1px solid #FAD7A0; }
        .badge-alerta-vencido { background: #F9EBEA; color: #922B21; border: 1px solid #E6B0AA; }
        .badge-mov-nuevo {
            display: inline-block;
            margin-left: 6px;
            padding: 2px 8px;
            border-radius: 999px;
            font-size: 10.5px;
            font-weight: 700;
            letter-spacing: 0.4px;
            text-transform: uppercase;
            background: #7A5E47;
            color: #FFFFFF;
            vertical-align: middle;
        }
        tr.fila-movimiento-nuevo > td {
            background-color: #FDF6E9 !important;
            border-top: 1px solid #E5CFA8;
            border-bottom: 1px solid #E5CFA8;
        }
        tr.fila-movimiento-nuevo > td:first-child {
            border-left: 4px solid #7A5E47;
            font-weight: 700;
        }
        .bodega-autosync {
            border-color: #27AE60 !important;
            box-shadow: 0 0 0 3px rgba(39, 174, 96, 0.16) !important;
            transition: box-shadow 0.25s ease, border-color 0.25s ease;
        }
        .hint-bodega-sync {
            display: block;
            margin-top: 4px;
            font-size: 11.5px;
            color: #1E8449;
            font-weight: 500;
        }
    </style>
</asp:Content>
<asp:Content ID="Contenido" ContentPlaceHolderID="MainContent" runat="server">
    <asp:PlaceHolder ID="Interfaz" runat="server" />
    <script>
        function sincronizarBodegaPorLote(mostrarEfecto) {
            var ddlLote = document.querySelector("select[id$='_Lote']");
            var ddlBodega = document.querySelector("select[id$='_Bodega']");
            if (!ddlLote || !ddlBodega) return;
            var opt = ddlLote.options[ddlLote.selectedIndex];
            if (!opt) return;
            var idBodega = opt.getAttribute('data-bodega');
            if (idBodega && idBodega !== '0') {
                var cambio = ddlBodega.value !== idBodega;
                ddlBodega.value = idBodega;
                if (mostrarEfecto && cambio) {
                    ddlBodega.classList.add('bodega-autosync');
                    setTimeout(function () { ddlBodega.classList.remove('bodega-autosync'); }, 900);
                }
            }
        }
        function sincronizarCamposTipoMovimiento() {
            var ddlTipo = document.querySelector("select[id$='_Tipo']");
            var ddlCompra = document.querySelector("select[id$='_Compra']");
            var ddlVenta = document.querySelector("select[id$='_Venta']");
            if (!ddlTipo || (!ddlCompra && !ddlVenta)) return;
            var tipo = ddlTipo.value;
            if (ddlCompra) {
                var grpCompra = ddlCompra.closest('.contabilidad-campo');
                if (grpCompra) grpCompra.style.display = (tipo === 'Entrada') ? '' : 'none';
            }
            if (ddlVenta) {
                var grpVenta = ddlVenta.closest('.contabilidad-campo');
                if (grpVenta) grpVenta.style.display = (tipo === 'Salida') ? '' : 'none';
            }
        }
        function abrirModalGestion() {
            var m = document.getElementById('modalGestion');
            if (m) m.style.display = 'flex';
            sincronizarBodegaPorLote(false);
            sincronizarCamposTipoMovimiento();
        }
        function cerrarModalGestion(urlBase, esEdicion) {
            if (esEdicion && urlBase) {
                window.location.href = urlBase;
                return;
            }
            var m = document.getElementById('modalGestion');
            if (m) m.style.display = 'none';
        }
        function normalizarTextoGestion(txt) {
            return (txt || '').toString().toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
        }
        function filtrarTablaGestionEnVivo() {
            var input = document.querySelector("input[id$='_Buscar']");
            var tabla = document.querySelector("table[id$='_tabla']");
            if (!input || !tabla) return;
            var termino = normalizarTextoGestion(input.value).trim();
            var filas = tabla.querySelectorAll('tbody tr, tr');
            var filaVacia = tabla.querySelector('tr.fila-sin-coincidencias');
            if (filaVacia) filaVacia.remove();
            var visibles = 0;
            var totalDatos = 0;
            var cols = 1;
            for (var i = 0; i < filas.length; i++) {
                var tr = filas[i];
                if (tr.querySelector('th')) {
                    cols = tr.children.length || cols;
                    continue;
                }
                if (tr.cells.length <= 1) continue;
                totalDatos++;
                var texto = normalizarTextoGestion(tr.textContent);
                var coincide = !termino || texto.indexOf(termino) !== -1;
                tr.style.display = coincide ? '' : 'none';
                if (coincide) visibles++;
            }
            if (totalDatos > 0 && visibles === 0) {
                var tbody = tabla.tBodies && tabla.tBodies.length ? tabla.tBodies[0] : tabla;
                var trEmpty = document.createElement('tr');
                trEmpty.className = 'fila-sin-coincidencias';
                var td = document.createElement('td');
                td.colSpan = cols;
                td.style.textAlign = 'center';
                td.style.padding = '18px';
                td.style.color = '#736E67';
                td.textContent = 'No hay registros que coincidan con "' + input.value.trim() + '".';
                trEmpty.appendChild(td);
                tbody.appendChild(trEmpty);
            }
        }
        document.addEventListener('DOMContentLoaded', function () {
            var ddlLote = document.querySelector("select[id$='_Lote']");
            if (ddlLote) {
                ddlLote.addEventListener('change', function () { sincronizarBodegaPorLote(true); });
                sincronizarBodegaPorLote(false);
            }
            var ddlTipo = document.querySelector("select[id$='_Tipo']");
            if (ddlTipo) {
                ddlTipo.addEventListener('change', sincronizarCamposTipoMovimiento);
                sincronizarCamposTipoMovimiento();
            }
            var txtBuscar = document.querySelector("input[id$='_Buscar']");
            if (txtBuscar) {
                txtBuscar.addEventListener('input', filtrarTablaGestionEnVivo);
                txtBuscar.addEventListener('keydown', function (ev) {
                    if (ev.key === 'Enter') { ev.preventDefault(); filtrarTablaGestionEnVivo(); }
                });
                if (txtBuscar.value && txtBuscar.value.trim().length > 0) {
                    filtrarTablaGestionEnVivo();
                }
            }
        });
    </script>
</asp:Content>

<%@ Page Title="Notas de Crédito y Devoluciones" Language="C#" MasterPageFile="~/Contabilidad.Master" AutoEventWireup="true" CodeBehind="Devoluciones.aspx.cs" Inherits="trabajo_ing_software.Devoluciones" ResponseEncoding="utf-8" %>

<asp:Content ID="Estilos" ContentPlaceHolderID="EstilosPagina" runat="server">
    <style>
        .card-dermocosmetica h2 { font-size: 1.25rem; font-weight: 600; margin-bottom: 14px; }
        .card-dermocosmetica h3 { font-size: 1.05rem; font-weight: 600; margin-bottom: 12px; color: #24211e; }
        .form-label { font-size: 0.875rem; font-weight: 500; color: #24211e; margin-bottom: 6px; }
        .table { font-size: 0.85rem; }
        .table th { font-size: 0.85rem; }
        .table td { font-size: 0.85rem; }
        .badge-nc { background-color: #FDEDEC; color: #C0392B; padding: 4px 10px; border-radius: 12px; font-weight: 600; font-size: 12px; }
        .badge-reingreso-si { background-color: #E8F8F0; color: #27AE60; padding: 4px 10px; border-radius: 12px; font-weight: 600; font-size: 12px; }
        .badge-reingreso-no { background-color: #F8F9FA; color: #6C757D; padding: 4px 10px; border-radius: 12px; font-weight: 600; font-size: 12px; }
        .chk-reingreso-wrap {
            display: flex;
            align-items: flex-start;
            gap: 10px;
        }
        .chk-reingreso-box {
            display: inline-flex;
            align-items: center;
            margin-top: 2px;
        }
        .chk-reingreso-box input[type="checkbox"] {
            width: 18px;
            height: 18px;
            accent-color: #796047;
            cursor: pointer;
            margin: 0;
        }
    </style>
</asp:Content>

<asp:Content ID="Contenido" ContentPlaceHolderID="MainContent" runat="server">
    <div class="dashboard compras-resumen">
        
        <div style="display: flex; justify-content: space-between; align-items: flex-end; margin-bottom: 24px; flex-wrap: wrap; gap: 14px;">
            <div>
                <span class="pill-badge" style="font-size: 10px; padding: 4px 12px; margin-bottom: 8px;">M&Oacute;DULO DE VENTAS - POSTVENTA Y CALIDAD</span>
                <h1>Notas de Cr&eacute;dito y Devoluciones</h1>
                <p class="text-muted" style="margin-top: 4px;">Emisi&oacute;n de notas de cr&eacute;dito totales o parciales con opci&oacute;n de reingreso al inventario.</p>
            </div>
            <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                <a href="ReporteVentas.aspx?tipo=4&amp;origen=devoluciones" class="btn btn-outline-secondary">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"></path><polyline points="14 2 14 8 20 8"></polyline><line x1="16" y1="13" x2="8" y2="13"></line><line x1="16" y1="17" x2="8" y2="17"></line><polyline points="10 9 9 9 8 9"></polyline></svg>
                    Reporte Vendedores y NC
                </a>
                <% if (PuedeGuardarVentas) { %>
                <button type="button" class="btn btn-primary" onclick="abrirModalDevolucion();">+ Nueva Nota de Cr&eacute;dito</button>
                <% } %>
            </div>
        </div>

        <input type="hidden" id="hdnModalDevAbierto" name="modalDevAbierto" value="<%= (Request.Form["modalDevAbierto"] == "1" && lblMensajeDevolucion.ForeColor != System.Drawing.Color.Green) ? "1" : "0" %>" />
        <div id="bannerEstadoDev" style="display:none; margin-bottom: 16px;" class="alert alert-success"></div>

        <!-- MODAL FLOTANTE: FORMULARIO -->
        <div id="modalDevolucion" class="modal-overlay" style="<%= (Request.Form["modalDevAbierto"] == "1" && lblMensajeDevolucion.ForeColor != System.Drawing.Color.Green) ? "display:flex;" : "display:none;" %>">
        <section class="modal-content-card modal-lg-card">
            <div class="modal-header-dermo">
                <div>
                    <span class="pill-badge" style="font-size: 10px; padding: 3px 10px;">POSTVENTA Y CALIDAD</span>
                    <h2 style="font-size: 22px; margin: 6px 0 2px 0; font-family: 'Playfair Display', Georgia, serif; color: var(--color-texto);">Emitir Nota de Cr&eacute;dito / Devoluci&oacute;n</h2>
                    <div style="font-size: 12px; color: var(--color-texto-suave);">Selecci&oacute;n de venta original, &iacute;tems devueltos y reingreso a bodega</div>
                </div>
                <button type="button" class="btn btn-outline-secondary btn-sm modal-close-x" onclick="cerrarModalDevolucion();" title="Cerrar ventana">&times;</button>
            </div>
            <h3 style="margin-bottom: 14px;">1. Seleccionar Venta Original</h3>
            
            <div class="row g-3">
                <div class="col-md-5">
                    <label class="form-label">Venta de Origen (Boleta / Factura) *</label>
                    <asp:DropDownList ID="ddlVentaOrigen" runat="server" CssClass="form-select" AutoPostBack="true"></asp:DropDownList>
                </div>
                <div class="col-md-4">
                    <label class="form-label">Cliente</label>
                    <asp:TextBox ID="txtCliente" runat="server" CssClass="form-control" ReadOnly="true" Placeholder="Se carga automático..."></asp:TextBox>
                </div>
                <div class="col-md-3">
                    <label class="form-label">Total Venta Original</label>
                    <asp:TextBox ID="txtTotalVenta" runat="server" CssClass="form-control" ReadOnly="true" Placeholder="$ 0"></asp:TextBox>
                </div>

                <div class="col-md-4">
                    <label class="form-label">Modalidad de Devolución</label>
                    <asp:DropDownList ID="ddlTipoDevolucion" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlTipoDevolucion_SelectedIndexChanged">
                        <asp:ListItem Text="Devolución Total (Toda la Venta)" Value="Total"></asp:ListItem>
                        <asp:ListItem Text="Devolución Parcial (Seleccionar cantidades)" Value="Parcial"></asp:ListItem>
                    </asp:DropDownList>
                </div>
                <div class="col-md-8">
                    <label class="form-label">Motivo de la Devolución *</label>
                    <asp:TextBox ID="txtMotivo" runat="server" CssClass="form-control" Placeholder="Ej: Producto con empaque dañado, cambio de producto o insatisfacción..."></asp:TextBox>
                </div>
            </div>

            <!-- TABLA DE PRODUCTOS PARA SELECCIONAR DEVOLUCIÓN TOTAL O PARCIAL (RF-VEN-09) -->
            <div class="mt-4">
                <h6 class="text-secondary fw-bold border-bottom pb-2">2. Detalle de Ítems a Devolver</h6>
                <div class="table-responsive">
                    <asp:GridView ID="gvItemsVenta" DataKeyNames="IdVentaDetalle" runat="server" CssClass="table table-hover" AutoGenerateColumns="False" GridLines="None" EmptyDataText="Seleccione una venta para listar los productos adquiridos.">
                        <Columns>
                            <asp:BoundField DataField="IdVariante" HeaderText="ID SKU" />
                            <asp:BoundField DataField="Producto" HeaderText="Producto / Variante" />
                            <asp:BoundField DataField="CantidadOriginal" HeaderText="Saldo Devolvible" />
                            <asp:BoundField DataField="PrecioUnitario" HeaderText="Precio Unit." DataFormatString="${0:N0}" />
                            <asp:TemplateField HeaderText="Cant. a Devolver">
                                <ItemTemplate>
                                    <asp:HiddenField ID="hfIdVariante" runat="server" Value='<%# Eval("IdVariante") %>' />
                                    <asp:HiddenField ID="hfPrecioUnitario" runat="server" Value='<%# Eval("PrecioUnitario") %>' />
                                    <asp:HiddenField ID="hfCantOriginal" runat="server" Value='<%# Eval("CantidadOriginal") %>' />
                                    <asp:TextBox ID="txtCantDevolver" runat="server" CssClass="form-control form-control-sm" TextMode="Number" min="0" max='<%# Eval("CantidadOriginal") %>' Text='<%# Eval("CantidadDevolver") %>' style="width: 100px;"></asp:TextBox>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>

            <!-- CONTROL DE REINGRESO AL INVENTARIO -->
            <div class="mt-4 p-3" style="background-color: #faf8f5; border: 1px solid #e5e0d8; border-radius: 10px;">
                <h3 style="font-size: 1.05rem; font-weight: 600; margin-bottom: 12px; color: #24211e;">3. Reingreso al Inventario (Opcional)</h3>
                <div class="row g-3 align-items-center">
                    <div class="col-md-6">
                        <div class="chk-reingreso-wrap">
                            <asp:CheckBox ID="chkReingresoInventario" runat="server" CssClass="chk-reingreso-box" Checked="true" AutoPostBack="true" OnCheckedChanged="chkReingresoInventario_CheckedChanged" />
                            <div>
                                <label style="font-size: 0.875rem; font-weight: 600; color: #24211e; cursor: pointer; display: block;" for="<%= chkReingresoInventario.ClientID %>">
                                    Reingresar físicamente los productos devueltos a la bodega
                                </label>
                                <small class="text-muted d-block mt-1">Si está marcado, se incrementará el stock y se registrará un movimiento de inventario de entrada.</small>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6" id="secBodegaReingreso" runat="server">
                        <label class="form-label">Bodega de Destino (bodega de salida original)</label>
                        <asp:DropDownList ID="ddlBodegaReingreso" runat="server" CssClass="form-select"></asp:DropDownList>
                        <small class="text-muted d-block mt-1">Se selecciona autom&aacute;ticamente seg&uacute;n la bodega desde donde sali&oacute; la boleta o factura.</small>
                    </div>
                </div>
            </div>

            <div class="col-12 modal-footer-dermo align-items-center justify-content-between">
                <div>
                    <asp:Label ID="lblMensajeDevolucion" runat="server" style="font-weight:600;"></asp:Label>
                </div>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-outline-secondary" onclick="cerrarModalDevolucion();">Cancelar</button>
                    <asp:Button ID="btnGuardarDevolucion" runat="server" Text="Generar Nota de Cr&eacute;dito" CssClass="btn btn-primary" OnClick="btnGuardarDevolucion_Click" />
                </div>
            </div>
        </section>
        </div>

        <script>
            function abrirModalDevolucion() {
                document.getElementById('hdnModalDevAbierto').value = '1';
                document.getElementById('modalDevolucion').style.display = 'flex';
            }
            function cerrarModalDevolucion() {
                document.getElementById('hdnModalDevAbierto').value = '0';
                document.getElementById('modalDevolucion').style.display = 'none';
            }
            (function () {
                var m = document.getElementById('modalDevolucion');
                var lbl = document.getElementById('<%= lblMensajeDevolucion.ClientID %>');
                var b = document.getElementById('bannerEstadoDev');
                if (m && m.style.display === 'none' && lbl && lbl.innerText.trim().length > 0 && b) {
                    b.innerText = lbl.innerText.trim();
                    b.style.display = 'block';
                }
            })();
        </script>

        <!-- TARJETA 2: HISTORIAL -->
        <section class="table-dermo-container">
            <div class="dermo-table-headbar">
                <div class="dermo-table-headbar-title">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#7A5E47" stroke-width="2" aria-hidden="true"><path d="M9 14L4 9l5-5"></path><path d="M4 9h10.5a5.5 5.5 0 0 1 5.5 5.5a5.5 5.5 0 0 1-5.5 5.5H11"></path></svg>
                    <h2>Historial de Notas de Cr&eacute;dito Registradas</h2>
                </div>
                <span class="dermo-pill-danger">Postventa y NC</span>
            </div>
            <div class="table-responsive">
                <asp:GridView ID="gvDevoluciones" runat="server" CssClass="table table-hover align-middle" AutoGenerateColumns="False" GridLines="None" EmptyDataText="No hay devoluciones registradas.">
                    <Columns>
                        <asp:BoundField DataField="IdNotaCredito" HeaderText="ID N.C." HeaderStyle-CssClass="text-center" ItemStyle-CssClass="text-center" />
                        <asp:BoundField DataField="Folio" HeaderText="Folio N.C." NullDisplayText="—" ItemStyle-CssClass="fw-semibold text-nowrap" />
                        <asp:BoundField DataField="VentaRef" HeaderText="Doc. Original" ItemStyle-CssClass="text-nowrap" />
                        <asp:BoundField DataField="Cliente" HeaderText="Cliente" ItemStyle-CssClass="fw-semibold" />
                        <asp:BoundField DataField="Fecha" HeaderText="Fecha Emisi&oacute;n" HtmlEncode="false" DataFormatString="{0:dd/MM/yyyy}" HeaderStyle-CssClass="text-center" ItemStyle-CssClass="text-center text-nowrap" />
                        <asp:BoundField DataField="TotalDevuelto" HeaderText="Total Devuelto" DataFormatString="${0:N0}" HeaderStyle-CssClass="text-end" ItemStyle-CssClass="text-end text-nowrap fw-semibold" />
                        <asp:TemplateField HeaderText="Tipo" HeaderStyle-CssClass="text-center" ItemStyle-CssClass="text-center">
                            <ItemTemplate>
                                <span class="badge-nc">Nota de Cr&eacute;dito</span>
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </section>

    </div>
</asp:Content>

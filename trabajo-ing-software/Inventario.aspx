<%@ Page Title="Resumen de Inventario" Language="C#"
    MasterPageFile="~/Contabilidad.Master"
    AutoEventWireup="true"
    CodeBehind="Inventario.aspx.cs"
    Inherits="trabajo_ing_software.Inventario" %>

<asp:Content ID="EstilosInv" ContentPlaceHolderID="EstilosPagina" runat="server">
    <style>
        .inv-filter-grid-5 {
            display: grid;
            grid-template-columns: minmax(210px, 1.4fr) minmax(150px, 1fr) minmax(165px, 1fr) minmax(140px, 0.9fr) auto;
            gap: 10px 12px;
            align-items: end;
            background: #FAF8F5;
            border: 1px solid #E8E3DA;
            border-radius: 14px;
            padding: 14px 16px;
        }
        .inv-chips-bar {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            margin: 14px 0 14px 0;
        }
        .inv-chips-group {
            display: flex;
            flex-wrap: wrap;
            gap: 8px;
        }
        .inv-chip {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 13px;
            border-radius: 999px;
            border: 1px solid #DCD3CA;
            background: #FFFFFF;
            color: #4A3E35;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.15s ease;
        }
        .inv-chip:hover {
            border-color: #7A5E47;
            background: #FAF6F1;
        }
        .inv-chip.activo {
            background: #7A5E47;
            border-color: #7A5E47;
            color: #FFFFFF;
        }
        .inv-chip-count {
            display: inline-block;
            padding: 1px 7px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 700;
            background: rgba(122, 94, 71, 0.11);
            color: inherit;
        }
        .inv-chip.activo .inv-chip-count {
            background: rgba(255, 255, 255, 0.22);
        }
        .inv-chip-ok .inv-chip-count { background: #E8F8F0; color: #1E8449; }
        .inv-chip-warn .inv-chip-count { background: #FEF5E7; color: #B7791F; }
        .inv-chip-danger .inv-chip-count { background: #FDEDEC; color: #C0392B; }
        .inv-marca-tag {
            display: inline-block;
            padding: 1px 8px;
            border-radius: 999px;
            background: #F4EFEA;
            color: #6B523E;
            font-size: 10.5px;
            font-weight: 700;
            letter-spacing: 0.2px;
        }
        .inv-sku-code {
            font-size: 11px;
            font-weight: 600;
            color: #8A7A6B;
            margin-left: 6px;
        }
        .inv-stock-bar {
            width: 82px;
            height: 5px;
            border-radius: 4px;
            background: #EDE8E1;
            overflow: hidden;
            margin: 4px auto 0 auto;
        }
        .inv-stock-bar-fill {
            height: 100%;
            border-radius: 4px;
        }
        .inv-row-warn td { background-color: #FFFDF6 !important; }
        .inv-row-danger td { background-color: #FFF8F7 !important; }
        @media (max-width: 1120px) {
            .inv-filter-grid-5 { grid-template-columns: repeat(2, minmax(0, 1fr)); }
            .inv-filter-grid-5 .inv-filter-actions { grid-column: 1 / -1; }
        }
        @media (max-width: 640px) {
            .inv-filter-grid-5 { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="BodyContent"
    ContentPlaceHolderID="MainContent"
    runat="server">

    <div class="dashboard compras-resumen">

        <!-- PANTALLA 1: RESUMEN DE INVENTARIO (SEPARADA) -->
        <asp:Panel ID="pnlResumenInventario" runat="server">
            <div class="dashboard-header">
                <div>
                    <p class="dashboard-etiqueta">
                        MÓDULO DE INVENTARIO
                    </p>
                    <h1>Resumen de Inventario</h1>
                    <p class="dashboard-descripcion">
                        Seguimiento de catálogo de productos, stock disponible por bodega, alertas y lotes con criterio FEFO.
                    </p>
                </div>
            </div>

            <div class="compras-indicadores">
                <section class="card-dermocosmetica compras-kpi">
                    <h2>Productos activos</h2>
                    <strong><asp:Literal ID="litInvProductos" runat="server" Mode="Encode" Text="0" /></strong>
                    <span>Catálogo de productos habilitados</span>
                </section>
                <section class="card-dermocosmetica compras-kpi">
                    <h2>Stock disponible</h2>
                    <strong><asp:Literal ID="litInvStockTotal" runat="server" Mode="Encode" Text="0" /></strong>
                    <span>Unidades físicas en bodegas</span>
                </section>
                <section class="card-dermocosmetica compras-kpi">
                    <h2>Alertas de stock</h2>
                    <strong><asp:Literal ID="litInvStockBajo" runat="server" Mode="Encode" Text="0" /></strong>
                    <span>Variantes en nivel mínimo o crítico</span>
                </section>
                <section class="card-dermocosmetica compras-kpi">
                    <h2>Lotes vigentes FEFO</h2>
                    <strong><asp:Literal ID="litInvLotes" runat="server" Mode="Encode" Text="0" /></strong>
                    <span>Lotes activos con control de caducidad</span>
                </section>
            </div>

            <div class="compras-paneles">
                <section class="card-dermocosmetica" aria-labelledby="distribucion-inventario">
                    <h2 id="distribucion-inventario">Existencias por producto</h2>
                    <p class="compras-nota">Principales productos en stock · unidades disponibles</p>
                    <div class="compras-grafico" role="list" aria-label="Unidades en stock por producto">
                        <asp:Repeater ID="rptBarrasInventario" runat="server">
                            <ItemTemplate>
                                <div class="compras-mes" role="listitem">
                                    <span class="compras-importe"><%#: Eval("Unidades") %></span>
                                    <div class="compras-barra-espacio" aria-hidden="true"><span style='height: <%#: Eval("Altura") %>%'></span></div>
                                    <span><%#: Eval("Etiqueta") %></span>
                                </div>
                            </ItemTemplate>
                        </asp:Repeater>
                    </div>
                    <asp:Label ID="lblSinStockGrafico" runat="server" CssClass="compras-nota d-block mt-3" Visible="false"
                        Text="Aún no hay existencias registradas en bodega." />
                </section>

                <section class="card-dermocosmetica" aria-labelledby="lotes-recientes">
                    <h2 id="lotes-recientes">Lotes vigentes (FEFO)</h2>
                    <p class="compras-nota">Próximos lotes según orden de vencimiento</p>
                    <div class="table-responsive">
                        <asp:GridView ID="gvLotesRecientes" runat="server" AutoGenerateColumns="false" GridLines="None"
                            CssClass="table table-hover" EmptyDataText="No hay lotes vigentes registrados.">
                            <Columns>
                                <asp:BoundField DataField="NumeroLote" HeaderText="Lote" />
                                <asp:BoundField DataField="Producto" HeaderText="Producto" />
                                <asp:BoundField DataField="Vencimiento" HeaderText="Vence" />
                                <asp:BoundField DataField="Disponible" HeaderText="Unid." />
                            </Columns>
                        </asp:GridView>
                    </div>
                    <a class="btn btn-outline-secondary" href="<%: ResolveUrl("~/Inventario.aspx?vista=existencias") %>">Ver existencias</a>
                </section>
            </div>
        </asp:Panel>

        <!-- PANTALLA 2: EXISTENCIAS DE INVENTARIO (SEPARADA) -->
        <asp:Panel ID="pnlExistenciasInventario" runat="server" Visible="false">
            <div class="dashboard-header">
                <div>
                    <p class="dashboard-etiqueta">
                        MÓDULO DE INVENTARIO · EXISTENCIAS
                    </p>
                    <h1>Existencias en Bodega</h1>
                    <p class="dashboard-descripcion">
                        Consulta detallada de productos, variantes y existencias disponibles en las distintas bodegas.
                    </p>
                </div>
            </div>

            <section class="dashboard-seccion">
                <div class="card-dermocosmetica">
                    <h2>Productos en inventario</h2>
                    <p class="text-muted mb-3">
                        Filtra y consulta las existencias disponibles por SKU, bodega y estado de reposici&oacute;n.
                    </p>

                    <!-- BUSCADOR Y FILTROS -->
                    <div class="inv-filter-grid-5">
                        <div>
                            <label for="<%= txtBuscar.ClientID %>" class="form-label">Buscar producto, SKU o marca</label>
                            <div style="position: relative; display: flex; align-items: center;">
                                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" style="position: absolute; left: 12px; color: #736E67; pointer-events: none;" aria-hidden="true"><circle cx="11" cy="11" r="8"></circle><line x1="21" y1="21" x2="16.65" y2="16.65"></line></svg>
                                <asp:TextBox
                                    ID="txtBuscar"
                                    runat="server"
                                    CssClass="form-control"
                                    style="padding-left: 36px;"
                                    placeholder="Escribe para filtrar al instante..."
                                    oninput="filtrarExistenciasEnVivo();"
                                    MaxLength="100">
                                </asp:TextBox>
                            </div>
                        </div>

                        <div>
                            <label class="form-label" for="<%= ddlMarca.ClientID %>">Marca</label>
                            <asp:DropDownList
                                ID="ddlMarca"
                                runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="Filtros_Changed">
                            </asp:DropDownList>
                        </div>

                        <div>
                            <label class="form-label" for="<%= ddlBodega.ClientID %>">Bodega</label>
                            <asp:DropDownList
                                ID="ddlBodega"
                                runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="Filtros_Changed">
                            </asp:DropDownList>
                        </div>

                        <div>
                            <label class="form-label" for="<%= ddlEstado.ClientID %>">Estado</label>
                            <asp:DropDownList
                                ID="ddlEstado"
                                runat="server"
                                CssClass="form-select"
                                AutoPostBack="true"
                                OnSelectedIndexChanged="Filtros_Changed">
                                <asp:ListItem Value="">Todos</asp:ListItem>
                                <asp:ListItem Value="Disponible">Disponible</asp:ListItem>
                                <asp:ListItem Value="Stock bajo">Stock bajo</asp:ListItem>
                                <asp:ListItem Value="Sin stock">Sin stock</asp:ListItem>
                            </asp:DropDownList>
                        </div>

                        <div class="inv-filter-actions">
                            <asp:Button
                                ID="btnBuscar"
                                runat="server"
                                Text="Buscar"
                                CssClass="btn btn-primary"
                                OnClick="btnBuscar_Click" />
                            <asp:Button
                                ID="btnLimpiar"
                                runat="server"
                                Text="Limpiar"
                                CssClass="btn btn-outline-secondary"
                                OnClick="btnLimpiar_Click" />
                        </div>
                    </div>

                    <!-- CHIPS RAPIDOS POR ESTADO + CONTADOR EN VIVO -->
                    <div class="inv-chips-bar">
                        <div class="inv-chips-group" role="group" aria-label="Filtro rápido por estado de stock">
                            <button type="button" class="inv-chip activo" data-estado="" onclick="seleccionarChipEstado(this, '');">
                                Todos <span class="inv-chip-count"><asp:Literal ID="litCntTodos" runat="server" Text="0" /></span>
                            </button>
                            <button type="button" class="inv-chip inv-chip-ok" data-estado="Disponible" onclick="seleccionarChipEstado(this, 'Disponible');">
                                Disponibles <span class="inv-chip-count"><asp:Literal ID="litCntDisp" runat="server" Text="0" /></span>
                            </button>
                            <button type="button" class="inv-chip inv-chip-warn" data-estado="Stock bajo" onclick="seleccionarChipEstado(this, 'Stock bajo');">
                                Stock bajo <span class="inv-chip-count"><asp:Literal ID="litCntBajo" runat="server" Text="0" /></span>
                            </button>
                            <button type="button" class="inv-chip inv-chip-danger" data-estado="Sin stock" onclick="seleccionarChipEstado(this, 'Sin stock');">
                                Sin stock <span class="inv-chip-count"><asp:Literal ID="litCntSin" runat="server" Text="0" /></span>
                            </button>
                        </div>
                        <div style="font-size: 12.5px; color: #6B5B4E; font-weight: 600;">
                            <span id="contadorVivoInv"><asp:Label ID="lblMensaje" runat="server" EnableViewState="false" role="status"></asp:Label></span>
                        </div>
                    </div>

                    <!-- TABLA DE INVENTARIO -->
                    <div class="table-dermo-container" style="box-shadow: none;">
                        <div class="dermo-table-headbar">
                            <div class="dermo-table-headbar-title">
                                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="#7A5E47" stroke-width="2" aria-hidden="true"><path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z"></path><polyline points="3.27 6.96 12 12.01 20.73 6.96"></polyline><line x1="12" y1="22.08" x2="12" y2="12"></line></svg>
                                <h3>Detalle de Existencias por Bodega</h3>
                            </div>
                            <span class="dermo-pill-ok">Control de stock</span>
                        </div>
                        <div class="table-responsive">
                            <asp:GridView
                                ID="gvInventario"
                                runat="server"
                                AutoGenerateColumns="False"
                                CssClass="table table-hover align-middle"
                                GridLines="None"
                                OnRowDataBound="gvInventario_RowDataBound"
                                EmptyDataText="No se encontraron productos.">
                                <Columns>
                                    <asp:TemplateField HeaderText="Producto / Marca">
                                        <ItemTemplate>
                                            <div class="fw-semibold" style="color: #24211E; line-height: 1.3;"><%#: Eval("Producto") %></div>
                                            <div style="margin-top: 3px;">
                                                <span class="inv-marca-tag"><%#: Eval("Marca") %></span>
                                                <span class="inv-sku-code"><%#: Eval("SKU") %></span>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="Presentacion" HeaderText="Presentaci&oacute;n" HtmlEncode="false" />
                                    <asp:BoundField DataField="Bodega" HeaderText="Bodega" />
                                    <asp:TemplateField HeaderText="Stock / M&iacute;n." HeaderStyle-CssClass="text-center" ItemStyle-CssClass="text-center text-nowrap">
                                        <ItemTemplate>
                                            <div>
                                                <strong style="font-size: 14px; color: #24211E;"><%#: Eval("StockActual") %></strong>
                                                <span style="font-size: 11px; color: #8A7A6B;"> / m&iacute;n. <%#: Eval("StockMinimo") %></span>
                                            </div>
                                            <div class="inv-stock-bar" aria-hidden="true">
                                                <div class="inv-stock-bar-fill" style='<%# EstiloBarraStock(Eval("StockActual"), Eval("StockMinimo"), Eval("EstadoStock")) %>'></div>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Estado" HeaderStyle-CssClass="text-center" ItemStyle-CssClass="text-center">
                                        <ItemTemplate>
                                            <span class='<%# Convert.ToString(Eval("EstadoStock")) == "Sin stock" ? "dermo-pill-danger" : Convert.ToString(Eval("EstadoStock")) == "Stock bajo" ? "dermo-pill-warn" : "dermo-pill-ok" %>'>
                                                <%#: Eval("EstadoStock") %>
                                            </span>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </div>

                    <script>
                        var _invEstadoChip = '';
                        function normalizarTextoInv(s) {
                            return (s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '');
                        }
                        function seleccionarChipEstado(btn, estado) {
                            _invEstadoChip = estado || '';
                            var chips = document.querySelectorAll('.inv-chip');
                            for (var i = 0; i < chips.length; i++) {
                                chips[i].classList.remove('activo');
                            }
                            if (btn) btn.classList.add('activo');
                            filtrarExistenciasEnVivo();
                        }
                        function filtrarExistenciasEnVivo() {
                            var inp = document.getElementById('<%= txtBuscar.ClientID %>');
                            var q = normalizarTextoInv(inp ? inp.value.trim() : '');
                            var tabla = document.getElementById('<%= gvInventario.ClientID %>');
                            if (!tabla) return;
                            var filas = tabla.querySelectorAll('tbody tr, tr');
                            var total = 0, visibles = 0;
                            for (var i = 0; i < filas.length; i++) {
                                var tr = filas[i];
                                if (tr.querySelector('th')) continue;
                                var estadoFila = tr.getAttribute('data-estado') || '';
                                if (!estadoFila) continue;
                                total++;
                                var textoFila = normalizarTextoInv(tr.innerText || tr.textContent || '');
                                var okTexto = !q || textoFila.indexOf(q) >= 0;
                                var okEstado = !_invEstadoChip || estadoFila === _invEstadoChip;
                                if (okTexto && okEstado) {
                                    tr.style.display = '';
                                    visibles++;
                                } else {
                                    tr.style.display = 'none';
                                }
                            }
                            var cont = document.getElementById('contadorVivoInv');
                            if (cont && total > 0) {
                                cont.textContent = visibles === total
                                    ? ('Mostrando ' + total + ' registros')
                                    : ('Mostrando ' + visibles + ' de ' + total + ' registros');
                            }
                        }
                    </script>
                </div>
            </section>
        </asp:Panel>

    </div>

</asp:Content>

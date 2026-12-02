<%@ Page Title="Network Analysis" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="NetworkAnalysis.aspx.cs" Inherits="Netra.NetworkAnalysis" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .network-layout { display: grid; grid-template-columns: 260px 1fr 290px; gap: 16px; min-height: 76vh; }
        .sidebar-card-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 16px; display: flex; flex-direction: column; justify-content: space-between; }
        .panel-section-title { font-size: 0.72rem; font-weight: 800; color: #64748b; text-transform: uppercase; letter-spacing: 0.8px; margin-bottom: 10px; }
        .form-input-sm, .form-select-sm { width: 100%; background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 8px 10px; color: #f8fafc; font-size: 0.78rem; margin-bottom: 10px; outline: none; }
        .btn-cyan-full { width: 100%; background-color: #00d2ff; color: #070d18; border: none; padding: 9px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 800; cursor: pointer; text-align: center; text-decoration: none; display: inline-block; }
        .graph-canvas-viewport { background: radial-gradient(circle at center, #0e192b 0%, #070d18 100%); border: 1px solid #1e293b; border-radius: 8px; position: relative; overflow: hidden; min-height: 540px; }
        .canvas-tools-stack { position: absolute; top: 14px; right: 14px; display: flex; flex-direction: column; gap: 6px; z-index: 10; }
        .canvas-tool-btn { background: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; width: 32px; height: 32px; border-radius: 6px; cursor: pointer; }
        .canvas-legend-bar { position: absolute; bottom: 14px; left: 14px; background: rgba(11,19,32,0.9); border: 1px solid #1e293b; border-radius: 6px; padding: 6px 12px; display: flex; gap: 14px; font-size: 0.72rem; color: #cbd5e1; }
        .selected-entity-card { background-color: #070d18; border: 1px solid #1e293b; border-radius: 8px; padding: 14px; margin-bottom: 14px; }
        .entity-meta-row { display: flex; justify-content: space-between; padding: 6px 0; border-bottom: 1px solid #162234; font-size: 0.75rem; color: #cbd5e1; }
        .entity-meta-label { color: #64748b; font-weight: 700; }
        @media (max-width: 1050px) { .network-layout { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div style="font-size:1.4rem; font-weight:800; color:#fff; margin-bottom:14px;">Entity Network Analysis</div>

    <div class="network-layout">
        <div class="sidebar-card-panel">
            <div>
                <div class="panel-section-title">Graph Filters</div>
                <input type="text" id="txtFilterNode" class="form-input-sm" placeholder="Highlight entity name..." oninput="renderNetworkSvg()" />
                <label style="display:flex; gap:8px; align-items:center; font-size:0.78rem; color:#cbd5e1; margin-bottom:8px;">
                    <input type="checkbox" id="chkShowPersons" checked onchange="renderNetworkSvg()" /> Show Persons (<%: PersonCount %>)
                </label>
                <label style="display:flex; gap:8px; align-items:center; font-size:0.78rem; color:#cbd5e1; margin-bottom:16px;">
                    <input type="checkbox" id="chkShowCases" checked onchange="renderNetworkSvg()" /> Show Linked Cases (<%: CaseCount %>)
                </label>

                <div class="panel-section-title" style="margin-top:16px;">Add Relationship Edge</div>
                <asp:DropDownList ID="ddlPerson1" runat="server" CssClass="form-select-sm"></asp:DropDownList>
                <asp:DropDownList ID="ddlPerson2" runat="server" CssClass="form-select-sm"></asp:DropDownList>
                <asp:TextBox ID="txtRelType" runat="server" CssClass="form-input-sm" Placeholder="Relationship (e.g. Syndicate)" />
                <asp:Button ID="btnAddEdge" runat="server" Text="+ Create Link" CssClass="btn-cyan-full" OnClick="btnAddEdge_Click" CausesValidation="false" />
                <asp:Label ID="lblEdgeStatus" runat="server" style="display:block; margin-top:8px; font-size:0.72rem; color:#10b981;" />
            </div>
            <div style="font-size:0.7rem; color:#64748b;">Edges loaded from <code>PersonRelationships</code> &amp; <code>CasePersons</code>.</div>
        </div>

        <div class="graph-canvas-viewport">
            <div class="canvas-tools-stack">
                <button type="button" class="canvas-tool-btn" onclick="zoomGraph(1.18)">➕</button>
                <button type="button" class="canvas-tool-btn" onclick="zoomGraph(0.84)">➖</button>
                <button type="button" class="canvas-tool-btn" onclick="resetGraph()">🎯</button>
            </div>

            <svg id="svgGraph" viewBox="0 0 800 540" width="100%" height="100%" style="position:absolute; inset:0; transform-origin:center; transition:transform 0.2s ease;"></svg>

            <div class="canvas-legend-bar">
                <span>🔵 Person Entity</span>
                <span>🟥 Crime Case</span>
                <span>━ Relationship / Case Link</span>
            </div>
        </div>

        <div class="sidebar-card-panel">
            <div>
                <div class="panel-section-title">Selected Entity</div>
                <div class="selected-entity-card">
                    <div style="font-size:1.05rem; font-weight:800; color:#fff;" id="entName">Select a node</div>
                    <div style="font-size:0.7rem; color:#00d2ff; font-weight:700; margin-bottom:10px;" id="entCode">NETRA GRAPH</div>
                    <div class="entity-meta-row"><span class="entity-meta-label">Type</span><span id="entType">—</span></div>
                    <div class="entity-meta-row"><span class="entity-meta-label">Risk / Severity</span><span id="entRisk">—</span></div>
                    <div class="entity-meta-row"><span class="entity-meta-label">Location / Info</span><span id="entInfo">—</span></div>
                    <div class="entity-meta-row" style="border:none;"><span class="entity-meta-label">Connections</span><span id="entDegree">0</span></div>
                </div>
            </div>

            <div>
                <a id="lnkEntityAction" href="PersonsDirectory.aspx" class="btn-cyan-full">Open Entity Record →</a>
            </div>
        </div>
    </div>

    <script>
        var graphData = <%= GraphJson %>;
        var currentScale = 1.0;

        function zoomGraph(f) {
            currentScale = Math.max(0.5, Math.min(2.5, currentScale * f));
            document.getElementById('svgGraph').style.transform = 'scale(' + currentScale + ')';
        }
        function resetGraph() {
            currentScale = 1.0;
            document.getElementById('svgGraph').style.transform = 'scale(1)';
        }

        function renderNetworkSvg() {
            var svg = document.getElementById('svgGraph');
            var showP = document.getElementById('chkShowPersons').checked;
            var showC = document.getElementById('chkShowCases').checked;
            var q = (document.getElementById('txtFilterNode').value || '').toLowerCase();

            var visibleNodes = graphData.nodes.filter(function (n) {
                if (n.kind === 'person' && !showP) return false;
                if (n.kind === 'case' && !showC) return false;
                return true;
            });

            var cx = 400, cy = 270;
            var posMap = {};
            var count = visibleNodes.length;
            visibleNodes.forEach(function (n, idx) {
                if (idx === 0) {
                    posMap[n.key] = { x: cx, y: cy, node: n };
                } else {
                    var angle = (2 * Math.PI * (idx - 1)) / Math.max(1, count - 1);
                    var radius = n.kind === 'case' ? 195 : 135;
                    posMap[n.key] = {
                        x: Math.round(cx + radius * Math.cos(angle)),
                        y: Math.round(cy + radius * Math.sin(angle)),
                        node: n
                    };
                }
            });

            var degMap = {};
            var linesHtml = '';
            graphData.edges.forEach(function (e) {
                var a = posMap[e.source];
                var b = posMap[e.target];
                if (!a || !b) return;
                degMap[e.source] = (degMap[e.source] || 0) + 1;
                degMap[e.target] = (degMap[e.target] || 0) + 1;
                var stroke = e.edgeType === 'case' ? '#f59e0b' : '#00d2ff';
                linesHtml += '<line x1="' + a.x + '" y1="' + a.y + '" x2="' + b.x + '" y2="' + b.y + '" stroke="' + stroke + '" stroke-opacity="0.55" stroke-width="1.8" />' +
                    '<text x="' + ((a.x + b.x) / 2) + '" y="' + ((a.y + b.y) / 2 - 4) + '" fill="#64748b" font-size="9" text-anchor="middle">' + esc(e.label) + '</text>';
            });

            var nodesHtml = '';
            visibleNodes.forEach(function (n, idx) {
                var p = posMap[n.key];
                var match = q && n.name.toLowerCase().indexOf(q) !== -1;
                var stroke = match ? '#facc15' : (n.kind === 'case' ? '#ef4444' : '#00d2ff');
                n.degree = degMap[n.key] || 0;
                if (n.kind === 'case') {
                    nodesHtml += '<g style="cursor:pointer;" onclick="selectNode(' + idx + ')">' +
                        '<rect x="' + (p.x - 11) + '" y="' + (p.y - 11) + '" width="22" height="22" rx="4" fill="#0b1320" stroke="' + stroke + '" stroke-width="2.5" />' +
                        '<text x="' + p.x + '" y="' + (p.y + 24) + '" fill="#f8fafc" font-size="11" font-weight="bold" text-anchor="middle">' + esc(n.name) + '</text></g>';
                } else {
                    nodesHtml += '<g style="cursor:pointer;" onclick="selectNode(' + idx + ')">' +
                        '<circle cx="' + p.x + '" cy="' + p.y + '" r="13" fill="#0b1320" stroke="' + stroke + '" stroke-width="2.5" />' +
                        '<text x="' + p.x + '" y="' + (p.y + 26) + '" fill="#f8fafc" font-size="11" font-weight="bold" text-anchor="middle">' + esc(n.name) + '</text></g>';
                }
            });

            window._visibleGraphNodes = visibleNodes;
            svg.innerHTML = linesHtml + nodesHtml;
            if (visibleNodes.length > 0) selectNode(0);
        }

        function selectNode(idx) {
            var n = (window._visibleGraphNodes || [])[idx];
            if (!n) return;
            document.getElementById('entName').innerText = n.name;
            document.getElementById('entCode').innerText = n.code;
            document.getElementById('entType').innerText = n.kind === 'case' ? 'Crime Case' : 'Person';
            document.getElementById('entRisk').innerText = n.risk || 'Medium';
            document.getElementById('entInfo').innerText = n.info || '—';
            document.getElementById('entDegree').innerText = String(n.degree || 0);
            document.getElementById('lnkEntityAction').href = n.url;
        }

        function esc(s) {
            return String(s || '').replace(/[&<>"']/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
            });
        }

        window.addEventListener('DOMContentLoaded', renderNetworkSvg);
    </script>
</asp:Content>
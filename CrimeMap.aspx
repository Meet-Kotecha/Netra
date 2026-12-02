<%@ Page Title="Crime Intelligence Map" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CrimeMap.aspx.cs" Inherits="Netra.CrimeMap" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
    <style>
        .map-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
        .map-title-main { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .map-wrapper { position: relative; height: 76vh; min-height: 520px; border: 1px solid #1e293b; border-radius: 10px; overflow: hidden; background-color: #070d18; }
        #mapContainer { width: 100%; height: 100%; z-index: 1; }
        .map-toolbar { position: absolute; top: 14px; left: 14px; z-index: 500; display: flex; gap: 8px; align-items: center; background: rgba(11, 19, 32, 0.92); border: 1px solid #1e293b; padding: 8px 12px; border-radius: 8px; flex-wrap: wrap; }
        .map-toolbar-status { font-size: 0.68rem; font-weight: 800; color: #00d2ff; letter-spacing: 0.8px; margin-right: 4px; }
        .map-select { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 6px 10px; border-radius: 6px; font-size: 0.75rem; outline: none; }
        .map-controls-group { position: absolute; top: 14px; right: 14px; z-index: 500; display: flex; flex-direction: column; gap: 6px; }
        .map-action-btn { background: rgba(11, 19, 32, 0.92); border: 1px solid #1e293b; color: #cbd5e1; width: 34px; height: 34px; border-radius: 6px; cursor: pointer; }
        .map-legend { position: absolute; bottom: 16px; left: 16px; z-index: 500; background: rgba(11, 19, 32, 0.92); border: 1px solid #1e293b; border-radius: 8px; padding: 12px; font-size: 0.72rem; color: #cbd5e1; }
        .legend-title { font-size: 0.65rem; font-weight: 800; color: #64748b; margin-bottom: 6px; }
        .legend-row { display: flex; align-items: center; gap: 8px; margin-bottom: 4px; }
        .dot-critical { width: 9px; height: 9px; border-radius: 50%; background: #ef4444; display: inline-block; }
        .dot-high { width: 9px; height: 9px; border-radius: 50%; background: #f97316; display: inline-block; }
        .dot-medium { width: 9px; height: 9px; border-radius: 50%; background: #eab308; display: inline-block; }
        .dot-low { width: 9px; height: 9px; border-radius: 50%; background: #38bdf8; display: inline-block; }
        .map-stats-widget { position: absolute; bottom: 16px; right: 16px; z-index: 500; background: rgba(11, 19, 32, 0.92); border: 1px solid #1e293b; border-radius: 8px; padding: 12px 18px; display: flex; gap: 18px; text-align: center; }
        .stat-num { font-size: 1.25rem; font-weight: 800; color: #00d2ff; }
        .stat-num-red { font-size: 1.25rem; font-weight: 800; color: #ef4444; }
        .stat-lbl { font-size: 0.68rem; color: #94a3b8; }
        .leaflet-popup-content-wrapper { background: #0b1320; color: #f8fafc; border: 1px solid #00d2ff; border-radius: 8px; }
        .leaflet-popup-tip { background: #0b1320; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="map-header-row">
        <div class="map-title-main">Crime Intelligence Map (Live SQL GIS)</div>
        <a href="RegisterCase.aspx" style="background:#00d2ff; color:#070d18; padding:8px 14px; border-radius:6px; font-size:0.78rem; font-weight:800; text-decoration:none;">+ Pin New Case</a>
    </div>

    <div class="map-wrapper">
        <div id="mapContainer"></div>

        <div class="map-toolbar">
            <span class="map-toolbar-status">NETRA GIS | LIVE</span>
            <select id="ddlTimeframe" class="map-select" onchange="filterMapMarkers()">
                <option value="9999" selected>📅 All Dates</option>
                <option value="30">Last 30 Days</option>
                <option value="7">Last 7 Days</option>
                <option value="1">Last 24 Hours</option>
            </select>
            <select id="ddlDistrict" class="map-select" onchange="filterMapMarkers()">
                <option value="all">🗺️ All Districts</option>
            </select>
            <select id="ddlCrimeType" class="map-select" onchange="filterMapMarkers()">
                <option value="all">⚠️ All Crime Types</option>
            </select>
        </div>

        <div class="map-controls-group">
            <button type="button" class="map-action-btn" onclick="map.setView([12.9716, 77.5946], 11)">🎯</button>
            <button type="button" class="map-action-btn" onclick="map.zoomIn()">➕</button>
            <button type="button" class="map-action-btn" onclick="map.zoomOut()">➖</button>
        </div>

        <div class="map-legend">
            <div class="legend-title">RISK SEVERITY</div>
            <div class="legend-row"><span class="dot-critical"></span> Critical Threat</div>
            <div class="legend-row"><span class="dot-high"></span> High Risk</div>
            <div class="legend-row"><span class="dot-medium"></span> Medium Priority</div>
            <div class="legend-row"><span class="dot-low"></span> Low Priority</div>
        </div>

        <div class="map-stats-widget">
            <div>
                <div class="stat-num" id="lblActiveEvents">0</div>
                <div class="stat-lbl">Mapped Cases</div>
            </div>
            <div style="width:1px; background:#1e293b;"></div>
            <div>
                <div class="stat-num-red" id="lblCriticalEvents">0</div>
                <div class="stat-lbl">Critical / High</div>
            </div>
        </div>
    </div>

    <script>
        var map, markerLayerGroup;
        var incidentData = <%= CasesGeoJson %>;

        function createCustomIcon(severity) {
            var s = (severity || '').toLowerCase();
            var color = '#38bdf8';
            if (s === 'critical') color = '#ef4444';
            else if (s === 'high') color = '#f97316';
            else if (s === 'medium') color = '#eab308';

            var svgMarker = '<svg width="30" height="40" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">' +
                '<path d="M12 2C8.13 2 5 5.13 5 9C5 14.25 12 22 12 22C12 22 19 14.25 19 9C19 5.13 15.87 2 12 2Z" fill="' + color + '" stroke="#070d18" stroke-width="1.5"/>' +
                '<circle cx="12" cy="9" r="3.5" fill="#070d18"/></svg>';

            return L.divIcon({ className: 'custom-map-pin', html: svgMarker, iconSize: [30, 40], iconAnchor: [15, 40], popupAnchor: [0, -35] });
        }

        function escHtml(s) {
            return String(s || '').replace(/[&<>"']/g, function (c) {
                return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
            });
        }

        function populateFilterOptions() {
            var distSet = {}, typeSet = {};
            incidentData.forEach(function (item) {
                if (item.district) distSet[item.district] = true;
                if (item.type) typeSet[item.type] = true;
            });
            var ddlD = document.getElementById('ddlDistrict');
            Object.keys(distSet).forEach(function (d) {
                var o = document.createElement('option'); o.value = d; o.textContent = d; ddlD.appendChild(o);
            });
            var ddlT = document.getElementById('ddlCrimeType');
            Object.keys(typeSet).forEach(function (t) {
                var o = document.createElement('option'); o.value = t; o.textContent = t; ddlT.appendChild(o);
            });
        }

        function filterMapMarkers() {
            markerLayerGroup.clearLayers();
            var selectedDays = parseInt(document.getElementById('ddlTimeframe').value, 10);
            var selectedDistrict = document.getElementById('ddlDistrict').value;
            var selectedType = document.getElementById('ddlCrimeType').value;

            var activeCount = 0, criticalCount = 0;
            incidentData.forEach(function (item) {
                var okDays = item.days <= selectedDays;
                var okDist = selectedDistrict === 'all' || item.district === selectedDistrict;
                var okType = selectedType === 'all' || item.type === selectedType;
                if (okDays && okDist && okType) {
                    activeCount++;
                    var sevLow = (item.severity || '').toLowerCase();
                    if (sevLow === 'critical' || sevLow === 'high') criticalCount++;

                    var m = L.marker([item.lat, item.lng], { icon: createCustomIcon(item.severity) });
                    m.bindPopup(
                        '<div style="font-size:0.7rem;font-weight:800;color:#00d2ff;">' + escHtml(item.caseNumber) + ' • ' + escHtml(item.status) + '</div>' +
                        '<div style="font-size:0.86rem;font-weight:800;color:#fff;margin:3px 0;">' + escHtml(item.title) + '</div>' +
                        '<div style="font-size:0.72rem;color:#94a3b8;margin-bottom:8px;">' + escHtml(item.desc) + '</div>' +
                        '<a href="InvestigationWorkspace.aspx?caseId=' + item.caseId + '" style="color:#00d2ff;font-size:0.72rem;font-weight:800;text-decoration:none;">Open Workspace →</a>'
                    );
                    markerLayerGroup.addLayer(m);
                }
            });

            document.getElementById('lblActiveEvents').innerText = activeCount;
            document.getElementById('lblCriticalEvents').innerText = criticalCount;
        }

        window.addEventListener('DOMContentLoaded', function () {
            map = L.map('mapContainer', { zoomControl: false }).setView([12.9716, 77.5946], 11);
            L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', {
                maxZoom: 19,
                subdomains: 'abcd',
                attribution: '&copy; NETRA Neural GIS'
            }).addTo(map);
            markerLayerGroup = L.layerGroup().addTo(map);
            populateFilterOptions();
            filterMapMarkers();
        });
    </script>
</asp:Content>
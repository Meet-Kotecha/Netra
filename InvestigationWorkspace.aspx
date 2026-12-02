<%@ Page Title="Investigation Workspace" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="InvestigationWorkspace.aspx.cs" Inherits="Netra.InvestigationWorkspace" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <link rel="stylesheet" href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css" />
    <script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>
    <style>
        .ws-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 18px; gap: 12px; flex-wrap: wrap; }
        .ws-title { font-size: 1.35rem; font-weight: 800; color: #ffffff; }
        .ws-select, .ws-input { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 8px 12px; border-radius: 6px; font-size: 0.8rem; outline: none; }
        .btn-workspace-cyan { background: #00d2ff; color: #070d18; border: none; padding: 8px 16px; border-radius: 6px; font-size: 0.78rem; font-weight: 800; cursor: pointer; }
        .btn-workspace-dark { background: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .ws-grid { display: grid; grid-template-columns: 1.5fr 1fr; gap: 18px; margin-bottom: 18px; }
        .glass-panel { background: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; margin-bottom: 18px; }
        .panel-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 12px; }
        .panel-title { font-size: 0.9rem; font-weight: 800; color: #ffffff; }
        .note-item { background: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 10px 12px; margin-bottom: 8px; font-size: 0.78rem; }
        .person-card-item { display: flex; justify-content: space-between; align-items: center; background: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 10px 12px; margin-bottom: 8px; text-decoration: none; }
        #locationMap { height: 220px; width: 100%; border-radius: 6px; border: 1px solid #1e293b; }
        @media (max-width: 950px) { .ws-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="ws-header">
        <div>
            <div style="font-size:0.72rem; color:#00d2ff; font-weight:800;"><asp:Label ID="lblCaseHeaderCode" runat="server" /></div>
            <div class="ws-title"><asp:Label ID="lblCaseTitle" runat="server" /></div>
        </div>
        <div style="display:flex; gap:10px; align-items:center;">
            <span style="font-size:0.72rem; color:#64748b; font-weight:700;">ACTIVE CASE:</span>
            <asp:DropDownList ID="ddlSelectCase" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlSelectCase_SelectedIndexChanged" CssClass="ws-select"></asp:DropDownList>
            <asp:DropDownList ID="ddlWorkspaceStatus" runat="server" CssClass="ws-select"></asp:DropDownList>
            <asp:Button ID="btnSaveStatus" runat="server" Text="Save Status" CssClass="btn-workspace-cyan" OnClick="btnSaveStatus_Click" CausesValidation="false" />
        </div>
    </div>

    <asp:Label ID="lblBanner" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;"></asp:Label>

    <div class="ws-grid">
        <div>
            <div class="glass-panel">
                <div class="panel-header-row">
                    <div class="panel-title">📄 Case Summary &amp; Description</div>
                    <span style="font-size:0.72rem; color:#94a3b8;"><asp:Label ID="lblCaseMeta" runat="server" /></span>
                </div>
                <asp:TextBox ID="txtCaseSummary" runat="server" TextMode="MultiLine" Rows="4" CssClass="ws-input" style="width:100%; margin-bottom:10px;" />
                <asp:Button ID="btnUpdateSummary" runat="server" Text="Update Summary" CssClass="btn-workspace-dark" OnClick="btnUpdateSummary_Click" CausesValidation="false" />
            </div>

            <div class="glass-panel">
                <div class="panel-header-row">
                    <div class="panel-title">📝 Investigation Log (CaseNotes)</div>
                </div>
                <div style="display:flex; gap:8px; margin-bottom:12px;">
                    <asp:TextBox ID="txtWorkspaceNote" runat="server" CssClass="ws-input" style="flex:1;" Placeholder="Log field observation, forensic lead, or evidence note..." />
                    <asp:Button ID="btnPostNote" runat="server" Text="+ Post Note" CssClass="btn-workspace-cyan" OnClick="btnPostNote_Click" CausesValidation="false" />
                </div>

                <asp:Repeater ID="rptWorkspaceNotes" runat="server">
                    <ItemTemplate>
                        <div class="note-item">
                            <div style="display:flex; justify-content:space-between; color:#00d2ff; font-size:0.7rem; font-weight:700; margin-bottom:4px;">
                                <span><%#: Eval("AuthorName") %></span>
                                <span><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("yyyy-MM-dd HH:mm") %></span>
                            </div>
                            <div style="color:#cbd5e1;"><%#: Eval("NoteText") %></div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div>
            <div class="glass-panel">
                <div class="panel-header-row">
                    <div class="panel-title">📍 Incident GIS Location</div>
                    <span style="font-size:0.72rem; color:#00d2ff;"><asp:Label ID="lblSector" runat="server" /></span>
                </div>
                <div id="locationMap"></div>
            </div>

            <div class="glass-panel">
                <div class="panel-header-row">
                    <div class="panel-title">👥 Linked Persons of Interest</div>
                    <a href="PersonsDirectory.aspx" style="font-size:0.72rem; color:#00d2ff; text-decoration:none; font-weight:700;">Directory →</a>
                </div>
                <asp:Repeater ID="rptCasePersons" runat="server">
                    <ItemTemplate>
                        <a class="person-card-item" href='PersonProfile.aspx?id=<%# Eval("PersonID") %>'>
                            <div>
                                <div style="font-size:0.8rem; font-weight:800; color:#fff;"><%#: Eval("PersonName") %></div>
                                <div style="font-size:0.68rem; color:#94a3b8;">Role: <%#: Eval("RoleInCase") %></div>
                            </div>
                            <span style="color:#00d2ff;">View →</span>
                        </a>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="glass-panel">
                <div class="panel-header-row">
                    <div class="panel-title">📤 Upload Case Evidence</div>
                </div>
                <asp:FileUpload ID="fileUploadEvidence" runat="server" CssClass="ws-input" style="width:100%; margin-bottom:10px;" />
                <asp:Button ID="btnUploadEvidence" runat="server" Text="Attach Evidence to Case" CssClass="btn-workspace-cyan" OnClick="btnUploadEvidence_Click" CausesValidation="false" />
            </div>
        </div>
    </div>

    <script>
        window.addEventListener('DOMContentLoaded', function () {
            var lat = <%= ActiveLatJson %>;
            var lng = <%= ActiveLngJson %>;
            var map = L.map('locationMap', { zoomControl: true }).setView([lat, lng], 13);
            L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', { maxZoom: 19 }).addTo(map);
            L.circleMarker([lat, lng], { color: '#00d2ff', radius: 9, fillOpacity: 0.85 }).addTo(map)
                .bindPopup(<%= ActivePopupJson %>).openPopup();
        });
    </script>
</asp:Content>
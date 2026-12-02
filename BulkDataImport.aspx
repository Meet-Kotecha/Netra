<%@ Page Title="Bulk Data Import" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="BulkDataImport.aspx.cs" Inherits="Netra.BulkDataImport" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; margin-bottom: 6px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .form-select, .form-input { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 9px 12px; border-radius: 6px; font-size: 0.8rem; width: 100%; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 10px 20px; border-radius: 6px; font-size: 0.82rem; font-weight: 800; cursor: pointer; }
        .hist-table { width: 100%; border-collapse: collapse; }
        .hist-table th { background: #070d18; padding: 12px 14px; font-size: 0.65rem; font-weight: 800; color: #64748b; text-align: left; border-bottom: 1px solid #1e293b; }
        .hist-table td { padding: 12px 14px; font-size: 0.78rem; color: #cbd5e1; border-bottom: 1px solid #1e293b; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Bulk Data Import (CSV Transactional Ingestion)</div>
    <div style="font-size:0.78rem; color:#64748b; margin-bottom:18px;">Ingest batch CSV records directly into <code>CrimeCases</code> or <code>Persons</code> inside a SQL Server transaction.</div>

    <asp:Label ID="lblImportResult" runat="server" Visible="false" style="display:block; margin-bottom:16px; padding:12px 16px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.82rem; font-weight:600;"></asp:Label>

    <div class="glass-panel">
        <div style="display:grid; grid-template-columns: 1fr 1.5fr auto; gap:14px; align-items:end;">
            <div>
                <label style="font-size:0.68rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:6px;">TARGET ENTITY TABLE</label>
                <asp:DropDownList ID="ddlImportType" runat="server" CssClass="form-select">
                    <asp:ListItem Value="CrimeCases" Text="CrimeCases (CaseNumber,Title,CrimeType,Severity,District,LocationSector,Latitude,Longitude)" />
                    <asp:ListItem Value="Persons" Text="Persons (FullName,Alias,NationalID,RiskLevel,LastKnownLocation,Notes)" />
                </asp:DropDownList>
            </div>
            <div>
                <label style="font-size:0.68rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:6px;">CSV DATA FILE</label>
                <asp:FileUpload ID="fuCsvFile" runat="server" CssClass="form-input" />
            </div>
            <asp:Button ID="btnProcessImport" runat="server" Text="☁️ Upload &amp; Import CSV" CssClass="btn-cyan" OnClick="btnProcessImport_Click" CausesValidation="false" />
        </div>
        <div style="font-size:0.72rem; color:#64748b; margin-top:12px;">
            💡 Header row is optional and auto-detected. Uploaded CSV files are archived under <code>App_Data/Uploads</code> and logged to <code>BulkDataImports</code>.
        </div>
    </div>

    <div class="glass-panel">
        <div style="font-size:0.92rem; font-weight:800; color:#fff; margin-bottom:12px;">📋 Import Execution History (BulkDataImports)</div>
        <table class="hist-table">
            <thead>
                <tr>
                    <th>IMPORT ID</th>
                    <th>FILE NAME</th>
                    <th>TARGET</th>
                    <th>TOTAL ROWS</th>
                    <th>SUCCESS</th>
                    <th>FAILED</th>
                    <th>STATUS</th>
                    <th>UPLOADED BY</th>
                    <th>TIMESTAMP</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptImportHistory" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td style="color:#00d2ff; font-weight:700;">#<%# Eval("ImportID") %></td>
                            <td><%#: Eval("FileName") %></td>
                            <td><%#: Eval("FileType") %></td>
                            <td><%# Eval("TotalRecords") %></td>
                            <td style="color:#10b981; font-weight:700;"><%# Eval("SuccessfulRecords") %></td>
                            <td style="color:#f87171; font-weight:700;"><%# Eval("FailedRecords") %></td>
                            <td><%#: Eval("Status") %></td>
                            <td><%#: Eval("UploadedByName") ?? "User" %></td>
                            <td><%# Convert.ToDateTime(Eval("UploadedAt")).ToString("yyyy-MM-dd HH:mm") %></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>
</asp:Content>
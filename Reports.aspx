<%@ Page Title="Intelligence Reports" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="Netra.Reports" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; margin-bottom: 6px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .form-select, .form-input { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 9px 12px; border-radius: 6px; font-size: 0.8rem; width: 100%; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; }
        .btn-outline { background-color: #162234; border: 1px solid #00d2ff; color: #00d2ff; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; }
        .rep-table { width: 100%; border-collapse: collapse; }
        .rep-table th { background: #070d18; padding: 12px 14px; font-size: 0.65rem; font-weight: 800; color: #64748b; text-align: left; border-bottom: 1px solid #1e293b; }
        .rep-table td { padding: 12px 14px; font-size: 0.78rem; color: #cbd5e1; border-bottom: 1px solid #1e293b; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Intelligence Reports &amp; Data Export</div>
    <div style="font-size:0.78rem; color:#64748b; margin-bottom:18px;">Generate live operational reports from <code>CrimeCases</code>, <code>Persons</code>, and <code>AuditLogs</code> with CSV export.</div>

    <div class="glass-panel">
        <div style="display:grid; grid-template-columns: 1.3fr 1fr 1fr auto auto; gap:12px; align-items:end;">
            <div>
                <label style="font-size:0.65rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:4px;">REPORT DATASET</label>
                <asp:DropDownList ID="ddlReportType" runat="server" CssClass="form-select">
                    <asp:ListItem Value="CrimeCases" Text="Crime Cases Summary Report" Selected="True" />
                    <asp:ListItem Value="Persons" Text="Persons & Suspects Intelligence Roster" />
                    <asp:ListItem Value="AuditLogs" Text="Security & System Audit Trail" />
                </asp:DropDownList>
            </div>
            <div>
                <label style="font-size:0.65rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:4px;">FROM DATE</label>
                <asp:TextBox ID="txtFromDate" runat="server" TextMode="Date" CssClass="form-input" />
            </div>
            <div>
                <label style="font-size:0.65rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:4px;">TO DATE</label>
                <asp:TextBox ID="txtToDate" runat="server" TextMode="Date" CssClass="form-input" />
            </div>
            <asp:Button ID="btnPreview" runat="server" Text="🔍 Generate Preview" CssClass="btn-outline" OnClick="btnPreview_Click" CausesValidation="false" />
            <asp:Button ID="btnDownloadCsv" runat="server" Text="📥 Download CSV" CssClass="btn-cyan" OnClick="btnDownloadCsv_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="glass-panel">
        <div style="display:flex; justify-content:space-between; margin-bottom:12px;">
            <div style="font-size:0.92rem; font-weight:800; color:#fff;"><asp:Label ID="lblReportHeading" runat="server" /></div>
            <div style="font-size:0.75rem; color:#00d2ff; font-weight:700;"><asp:Label ID="lblRowCount" runat="server" /></div>
        </div>
        <asp:GridView ID="gvReport" runat="server" CssClass="rep-table" GridLines="None" AutoGenerateColumns="true" EmptyDataText="No records match the selected date range." />
    </div>
</asp:Content>
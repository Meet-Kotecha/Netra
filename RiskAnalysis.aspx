<%@ Page Title="Risk & Anomaly Analysis" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RiskAnalysis.aspx.cs" Inherits="Netra.RiskAnalysis" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .panel-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
        .panel-title { font-size: 0.95rem; font-weight: 800; color: #ffffff; }
        .live-tag { font-size: 0.68rem; font-weight: 800; color: #10b981; }
        .risk-table { width: 100%; border-collapse: collapse; }
        .risk-table th { background: #070d18; padding: 12px 14px; font-size: 0.65rem; font-weight: 800; color: #64748b; text-align: left; border-bottom: 1px solid #1e293b; }
        .risk-table td { padding: 13px 14px; font-size: 0.8rem; color: #cbd5e1; border-bottom: 1px solid #1e293b; }
        .badge-level { padding: 3px 8px; border-radius: 4px; font-size: 0.65rem; font-weight: 800; }
        .badge-critical { background: rgba(239,68,68,0.18); color: #ef4444; border: 1px solid rgba(239,68,68,0.35); }
        .badge-high { background: rgba(245,158,11,0.18); color: #f59e0b; border: 1px solid rgba(245,158,11,0.35); }
        .badge-low { background: rgba(56,189,248,0.18); color: #38bdf8; border: 1px solid rgba(56,189,248,0.35); }
        .anomalies-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .anomaly-card { background: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 16px; }
        @media (max-width: 900px) { .anomalies-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div>
            <div class="page-title">Risk &amp; Anomaly Analysis</div>
            <div style="font-size:0.75rem; color:#64748b; margin-top:4px;">Live district threat scoring computed from SQL Server CrimeCases &amp; Alerts.</div>
        </div>
        <asp:Button ID="btnExportRiskCsv" runat="server" Text="📥 Export Risk CSV" CssClass="btn-cyan" OnClick="btnExportRiskCsv_Click" CausesValidation="false" />
    </div>

    <div class="glass-panel">
        <div class="panel-header">
            <div class="panel-title">🎯 Area Risk Analysis</div>
            <div class="live-tag">• SQL SERVER LIVE COMPUTATION</div>
        </div>

        <table class="risk-table">
            <thead>
                <tr>
                    <th>DISTRICT / REGION</th>
                    <th>TOTAL CASES</th>
                    <th>CRITICAL / HIGH</th>
                    <th>COMPUTED RISK SCORE</th>
                    <th>RISK LEVEL</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptDistrictRisks" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td style="font-weight:800; color:#fff;"><%#: Eval("District") %></td>
                            <td><%# Eval("TotalCount") %></td>
                            <td style="color:#f87171; font-weight:700;"><%# Eval("HighCount") %></td>
                            <td style="font-weight:800; color:#00d2ff;"><%# Eval("RiskScore") %> / 100</td>
                            <td><span class='badge-level <%# Eval("BadgeClass") %>'>• <%#: Eval("RiskLevel") %></span></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>

    <div style="font-size:0.85rem; font-weight:800; color:#fff; margin-bottom:12px;">⚠️ DETECTED ALERT ANOMALIES</div>
    <div class="anomalies-grid">
        <asp:Repeater ID="rptAnomalyAlerts" runat="server">
            <ItemTemplate>
                <div class="anomaly-card">
                    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:6px;">
                        <div style="font-weight:800; color:#fff; font-size:0.86rem;"><%#: Eval("Title") %></div>
                        <span class="badge-level badge-critical"><%#: Eval("Severity") %></span>
                    </div>
                    <div style="font-size:0.76rem; color:#94a3b8; margin-bottom:8px;"><%#: Eval("Message") %></div>
                    <div style="font-size:0.68rem; color:#64748b;">SECTOR: <strong style="color:#00d2ff;"><%#: Eval("Sector") %></strong> • TIME: <%# Convert.ToDateTime(Eval("CreatedAt")).ToString("yyyy-MM-dd HH:mm") %></div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</asp:Content>
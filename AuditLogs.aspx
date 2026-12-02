<%@ Page Title="Audit Logs" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AuditLogs.aspx.cs" Inherits="Netra.AuditLogs" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .page-sub-text { font-size: 0.78rem; color: #64748b; margin-top: 4px; }
        .header-actions { display: flex; gap: 10px; }
        .btn-export-outline { background-color: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .btn-live-feed { background-color: rgba(0, 210, 255, 0.14); border: 1px solid #00d2ff; color: #00d2ff; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .filter-controls-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 16px; margin-bottom: 18px; display: grid; grid-template-columns: 1.3fr 1fr 1fr 1fr auto auto; gap: 12px; align-items: end; }
        .field-group { display: flex; flex-direction: column; gap: 5px; }
        .field-label { font-size: 0.65rem; font-weight: 800; color: #64748b; letter-spacing: 0.8px; }
        .filter-select { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 8px 12px; color: #f8fafc; font-size: 0.78rem; outline: none; width: 100%; }
        .btn-reset { background-color: #162234; border: 1px solid #1e293b; color: #cbd5e1; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .table-container-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; overflow: hidden; }
        .audit-table { width: 100%; border-collapse: collapse; }
        .audit-table th { background-color: #070d18; padding: 12px 14px; font-size: 0.65rem; font-weight: 800; color: #64748b; text-align: left; border-bottom: 1px solid #1e293b; }
        .audit-table td { padding: 12px 14px; font-size: 0.78rem; color: #cbd5e1; border-bottom: 1px solid #1e293b; vertical-align: middle; }
        .row-failed { background-color: rgba(127, 29, 29, 0.18); }
        .user-chip { display: flex; align-items: center; gap: 8px; }
        .user-initials { width: 26px; height: 26px; border-radius: 50%; background-color: #12283e; border: 1px solid #1e293b; color: #00d2ff; font-size: 0.65rem; font-weight: 800; display: flex; align-items: center; justify-content: center; }
        .ip-code { font-family: monospace; color: #64748b; font-size: 0.72rem; }
        .status-dot-cyan { width: 8px; height: 8px; border-radius: 50%; background-color: #00d2ff; box-shadow: 0 0 8px #00d2ff; display: inline-block; }
        .status-dot-red { width: 8px; height: 8px; border-radius: 50%; background-color: #ef4444; box-shadow: 0 0 8px #ef4444; display: inline-block; }
        .table-footer-bar { display: flex; justify-content: space-between; align-items: center; padding: 12px 18px; background-color: #070d18; border-top: 1px solid #1e293b; font-size: 0.72rem; color: #64748b; }
        .pagination-controls { display: flex; align-items: center; gap: 8px; }
        .btn-page-nav { background-color: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 4px 10px; border-radius: 4px; cursor: pointer; font-size: 0.75rem; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div>
            <div class="page-title">System Audit Logs</div>
            <div class="page-sub-text">Monitor live user, case, security, and system activities across the NETRA platform.</div>
        </div>
        <div class="header-actions">
            <asp:Button ID="btnExportCsv" runat="server" Text="📥 Export CSV" CssClass="btn-export-outline" OnClick="btnExportCsv_Click" CausesValidation="false" />
            <asp:Button ID="btnRefresh" runat="server" Text="🔄 Refresh Live" CssClass="btn-live-feed" OnClick="btnFilter_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="filter-controls-card">
        <div class="field-group">
            <label class="field-label">SEARCH</label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="filter-select" placeholder="Search user, action, details, IP..." />
        </div>
        <div class="field-group">
            <label class="field-label">DATE RANGE</label>
            <asp:DropDownList ID="ddlDateRange" runat="server" CssClass="filter-select">
                <asp:ListItem Value="all" Text="All Time" Selected="True" />
                <asp:ListItem Value="24h" Text="Last 24 Hours" />
                <asp:ListItem Value="7d" Text="Last 7 Days" />
                <asp:ListItem Value="30d" Text="Last 30 Days" />
            </asp:DropDownList>
        </div>
        <div class="field-group">
            <label class="field-label">MODULE</label>
            <asp:DropDownList ID="ddlModule" runat="server" CssClass="filter-select">
                <asp:ListItem Value="All" Text="All Modules" />
                <asp:ListItem Value="Auth" Text="Auth" />
                <asp:ListItem Value="Case Management" Text="Case Management" />
                <asp:ListItem Value="Persons" Text="Persons" />
                <asp:ListItem Value="User Management" Text="User Management" />
                <asp:ListItem Value="Bulk Import" Text="Bulk Import" />
                <asp:ListItem Value="Image Investigation" Text="Image Investigation" />
                <asp:ListItem Value="Reports" Text="Reports" />
                <asp:ListItem Value="Settings" Text="Settings" />
            </asp:DropDownList>
        </div>
        <div class="field-group">
            <label class="field-label">ACTION FILTER</label>
            <asp:TextBox ID="txtActionFilter" runat="server" CssClass="filter-select" placeholder="e.g. CASE_CREATED" />
        </div>
        <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn-live-feed" OnClick="btnFilter_Click" CausesValidation="false" />
        <asp:Button ID="btnResetFilters" runat="server" Text="Reset" CssClass="btn-reset" OnClick="btnResetFilters_Click" CausesValidation="false" />
    </div>

    <div class="table-container-card">
        <table class="audit-table">
            <thead>
                <tr>
                    <th style="width:165px;">TIMESTAMP</th>
                    <th style="width:150px;">USER</th>
                    <th style="width:185px;">ACTION</th>
                    <th style="width:140px;">MODULE</th>
                    <th>DESCRIPTION</th>
                    <th style="width:120px;">SESSION IP</th>
                    <th style="width:60px; text-align:center;">STATUS</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptAuditLogs" runat="server">
                    <ItemTemplate>
                        <tr class='<%# IsFailureAction(Eval("Action")) ? "row-failed" : "" %>'>
                            <td style="font-family:monospace; color:#94a3b8;"><%# Convert.ToDateTime(Eval("Timestamp")).ToString("yyyy-MM-dd HH:mm:ss") %></td>
                            <td>
                                <div class="user-chip">
                                    <div class="user-initials"><%#: GetInitials(Eval("UserName")) %></div>
                                    <span><%#: Eval("UserName") %></span>
                                </div>
                            </td>
                            <td style='<%# IsFailureAction(Eval("Action")) ? "font-weight:800; color:#ef4444;" : "font-weight:700; color:#ffffff;" %>'><%#: Eval("Action") %></td>
                            <td style="color:#94a3b8;"><%#: Eval("Module") %></td>
                            <td><%#: Eval("Details") %></td>
                            <td class="ip-code"><%#: Eval("IPAddress") %></td>
                            <td style="text-align:center;">
                                <span class='<%# IsFailureAction(Eval("Action")) ? "status-dot-red" : "status-dot-cyan" %>'></span>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>

        <div class="table-footer-bar">
            <div><asp:Label ID="lblSummary" runat="server" /></div>
            <div class="pagination-controls">
                <asp:HiddenField ID="hfPage" runat="server" Value="1" />
                <asp:Button ID="btnPrev" runat="server" Text="‹ Prev" CssClass="btn-page-nav" OnClick="btnPrev_Click" CausesValidation="false" />
                <asp:Label ID="lblPageIndicator" runat="server" style="color:#cbd5e1; font-weight:700;" />
                <asp:Button ID="btnNext" runat="server" Text="Next ›" CssClass="btn-page-nav" OnClick="btnNext_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
</asp:Content>
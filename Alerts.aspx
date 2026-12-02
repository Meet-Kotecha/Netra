<%@ Page Title="Real-Time Alerts" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Alerts.aspx.cs" Inherits="Netra.Alerts" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 8px 16px; border-radius: 6px; font-size: 0.78rem; font-weight: 800; cursor: pointer; }
        .btn-outline { background-color: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .filter-bar { background: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 14px 16px; margin-bottom: 18px; display: flex; gap: 12px; align-items: center; flex-wrap: wrap; }
        .filter-select, .filter-input { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 8px 12px; border-radius: 6px; font-size: 0.78rem; outline: none; }
        .alert-card { background: #0b1320; border: 1px solid #1e293b; border-left: 4px solid #00d2ff; border-radius: 8px; padding: 16px 18px; margin-bottom: 12px; display: flex; justify-content: space-between; align-items: center; gap: 16px; }
        .alert-unread { border-left-color: #ef4444; background: #0e1729; }
        .badge-sev { font-size: 0.65rem; font-weight: 800; padding: 3px 8px; border-radius: 4px; text-transform: uppercase; background: rgba(239,68,68,0.18); color: #f87171; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div>
            <div class="page-title">Operational Alerts (<%: UnreadCount %> Unread)</div>
            <div style="font-size:0.76rem; color:#64748b; margin-top:4px;">Real-time security and threat intelligence alerts from NetraDB.</div>
        </div>
        <div style="display:flex; gap:10px;">
            <asp:Button ID="btnMarkAllRead" runat="server" Text="✓ Mark All as Read" CssClass="btn-cyan" OnClick="btnMarkAllRead_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="filter-bar">
        <asp:DropDownList ID="ddlSeverityFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="filter-select">
            <asp:ListItem Value="All" Text="All Severities" />
            <asp:ListItem Value="Critical" Text="Critical" />
            <asp:ListItem Value="High" Text="High" />
            <asp:ListItem Value="Medium" Text="Medium" />
            <asp:ListItem Value="Low" Text="Low" />
        </asp:DropDownList>

        <asp:DropDownList ID="ddlReadFilter" runat="server" AutoPostBack="true" OnSelectedIndexChanged="Filter_Changed" CssClass="filter-select">
            <asp:ListItem Value="all" Text="All Alerts" />
            <asp:ListItem Value="unread" Text="Unread Only" />
        </asp:DropDownList>

        <div style="margin-left:auto; display:flex; gap:8px; align-items:center;">
            <asp:TextBox ID="txtNewAlertTitle" runat="server" CssClass="filter-input" Placeholder="Broadcast new alert title..." style="width:210px;" />
            <asp:TextBox ID="txtNewAlertSector" runat="server" CssClass="filter-input" Placeholder="Sector..." style="width:130px;" />
            <asp:DropDownList ID="ddlNewAlertSev" runat="server" CssClass="filter-select">
                <asp:ListItem Value="Critical" Text="Critical" />
                <asp:ListItem Value="High" Text="High" Selected="True" />
                <asp:ListItem Value="Medium" Text="Medium" />
            </asp:DropDownList>
            <asp:Button ID="btnCreateAlert" runat="server" Text="+ Broadcast" CssClass="btn-outline" OnClick="btnCreateAlert_Click" CausesValidation="false" />
        </div>
    </div>

    <asp:Repeater ID="rptAlerts" runat="server" OnItemCommand="rptAlerts_ItemCommand">
        <ItemTemplate>
            <div class='alert-card <%# !(bool)Eval("IsRead") ? "alert-unread" : "" %>'>
                <div>
                    <div style="display:flex; gap:8px; align-items:center; margin-bottom:4px;">
                        <span class="badge-sev"><%#: Eval("Severity") %></span>
                        <span style="font-size:0.92rem; font-weight:800; color:#fff;"><%#: Eval("Title") %></span>
                        <%# !(bool)Eval("IsRead") ? "<span style='color:#00d2ff;font-size:0.68rem;font-weight:800;'>● UNREAD</span>" : "" %>
                    </div>
                    <div style="font-size:0.8rem; color:#cbd5e1; margin-bottom:4px;"><%#: Eval("Message") %></div>
                    <div style="font-size:0.7rem; color:#64748b;">📍 <%#: Eval("Sector") %> • <%# Convert.ToDateTime(Eval("CreatedAt")).ToString("yyyy-MM-dd HH:mm") %></div>
                </div>
                <div>
                    <asp:Button ID="btnMarkRead" runat="server" CommandName="MarkRead" CommandArgument='<%# Eval("AlertID") %>'
                        Text="Mark Read" CssClass="btn-outline" Visible='<%# !(bool)Eval("IsRead") %>' CausesValidation="false" />
                </div>
            </div>
        </ItemTemplate>
    </asp:Repeater>
</asp:Content>
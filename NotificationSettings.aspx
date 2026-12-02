<%@ Page Title="Notification Settings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="NotificationSettings.aspx.cs" Inherits="Netra.NotificationSettings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .settings-container { display: grid; grid-template-columns: 240px 1fr; gap: 20px; margin-top: 18px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; }
        .sub-nav-link { display: block; padding: 10px 12px; border-radius: 6px; color: #94a3b8; text-decoration: none; font-size: 0.82rem; font-weight: 600; margin-bottom: 4px; }
        .sub-nav-link.active, .sub-nav-link:hover { background: #12283e; color: #00d2ff; }
        .pref-row { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid #162234; color: #cbd5e1; font-size: 0.84rem; }
        .form-select { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 8px 12px; border-radius: 6px; font-size: 0.8rem; }
        .btn-cyan { background: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.82rem; font-weight: 800; cursor: pointer; }
        @media (max-width: 900px) { .settings-container { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Notification Settings</div>
    <div style="font-size:0.76rem; color:#64748b;">Configure SQL Server <code>NotificationPreferences</code> triggers and delivery channels.</div>

    <div class="settings-container">
        <div class="glass-panel" style="height:fit-content;">
            <a href="Settings.aspx" class="sub-nav-link">👤 Profile</a>
            <a href="SecuritySettings.aspx" class="sub-nav-link">🛡️ Security &amp; Sessions</a>
            <a href="NotificationSettings.aspx" class="sub-nav-link active">🔔 Notifications</a>
            <a href="AppearanceSettings.aspx" class="sub-nav-link">🎨 Appearance</a>
            <a href="SystemPreferences.aspx" class="sub-nav-link">⚙️ System Preferences</a>
        </div>

        <div class="glass-panel">
            <asp:Label ID="lblStatus" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;" />

            <div style="font-size:0.95rem; font-weight:800; color:#fff; margin-bottom:10px;">🔔 Intelligence Alert Triggers</div>
            <div class="pref-row"><span>High-Risk Area Escalation Alerts</span><asp:CheckBox ID="chkHighRisk" runat="server" /></div>
            <div class="pref-row"><span>Unusual Activity &amp; Spike Alerts</span><asp:CheckBox ID="chkUnusualActivity" runat="server" /></div>
            <div class="pref-row"><span>Automated Pattern Detection Alerts</span><asp:CheckBox ID="chkPatternDetected" runat="server" /></div>
            <div class="pref-row"><span>Case Assignment &amp; Status Change Alerts</span><asp:CheckBox ID="chkCaseAssigned" runat="server" /></div>

            <div style="font-size:0.95rem; font-weight:800; color:#fff; margin:18px 0 10px;">📡 Delivery Channels</div>
            <div class="pref-row"><span>In-App Header &amp; Console Alerts</span><asp:CheckBox ID="chkInApp" runat="server" /></div>
            <div class="pref-row"><span>Email Digest / Immediate Dispatch</span><asp:CheckBox ID="chkEmail" runat="server" /></div>
            <div class="pref-row"><span>Desktop Push Notifications</span><asp:CheckBox ID="chkDesktop" runat="server" /></div>
            <div class="pref-row" style="border:none;">
                <span>Email Dispatch Frequency</span>
                <asp:DropDownList ID="ddlEmailFrequency" runat="server" CssClass="form-select">
                    <asp:ListItem Value="Immediately" Text="Immediately" />
                    <asp:ListItem Value="Hourly Digest" Text="Hourly Digest" />
                    <asp:ListItem Value="Daily Summary" Text="Daily Summary" />
                </asp:DropDownList>
            </div>

            <div style="display:flex; justify-content:flex-end; margin-top:16px;">
                <asp:Button ID="btnSaveNotifications" runat="server" Text="💾 Save Notification Preferences" CssClass="btn-cyan" OnClick="btnSaveNotifications_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
</asp:Content>
<%@ Page Title="Appearance Settings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AppearanceSettings.aspx.cs" Inherits="Netra.AppearanceSettings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .settings-container { display: grid; grid-template-columns: 240px 1fr; gap: 20px; margin-top: 18px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; }
        .sub-nav-link { display: block; padding: 10px 12px; border-radius: 6px; color: #94a3b8; text-decoration: none; font-size: 0.82rem; font-weight: 600; margin-bottom: 4px; }
        .sub-nav-link.active, .sub-nav-link:hover { background: #12283e; color: #00d2ff; }
        .pref-row { display: flex; justify-content: space-between; align-items: center; padding: 12px 0; border-bottom: 1px solid #162234; color: #cbd5e1; font-size: 0.84rem; }
        .form-select { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 8px 12px; border-radius: 6px; font-size: 0.8rem; width: 220px; }
        .btn-cyan { background: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.82rem; font-weight: 800; cursor: pointer; }
        @media (max-width: 900px) { .settings-container { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Appearance Settings</div>
    <div style="font-size:0.76rem; color:#64748b;">Persist theme, accent color, and UI density in SQL Server <code>UserPreferences</code>.</div>

    <div class="settings-container">
        <div class="glass-panel" style="height:fit-content;">
            <a href="Settings.aspx" class="sub-nav-link">👤 Profile</a>
            <a href="SecuritySettings.aspx" class="sub-nav-link">🛡️ Security &amp; Sessions</a>
            <a href="NotificationSettings.aspx" class="sub-nav-link">🔔 Notifications</a>
            <a href="AppearanceSettings.aspx" class="sub-nav-link active">🎨 Appearance</a>
            <a href="SystemPreferences.aspx" class="sub-nav-link">⚙️ System Preferences</a>
        </div>

        <div class="glass-panel">
            <asp:Label ID="lblStatus" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;" />

            <div class="pref-row">
                <span>Interface Theme</span>
                <asp:DropDownList ID="ddlAppTheme" runat="server" CssClass="form-select">
                    <asp:ListItem Value="dark" Text="NETRA Tactical Dark" />
                    <asp:ListItem Value="midnight" Text="Midnight High-Contrast" />
                </asp:DropDownList>
            </div>
            <div class="pref-row">
                <span>Primary Accent Color</span>
                <asp:DropDownList ID="ddlAccentColor" runat="server" CssClass="form-select">
                    <asp:ListItem Value="#00d2ff" Text="Cyan (#00d2ff)" />
                    <asp:ListItem Value="#38bdf8" Text="Sky Blue (#38bdf8)" />
                    <asp:ListItem Value="#10b981" Text="Emerald (#10b981)" />
                    <asp:ListItem Value="#f59e0b" Text="Amber (#f59e0b)" />
                </asp:DropDownList>
            </div>
            <div class="pref-row">
                <span>Display Density</span>
                <asp:DropDownList ID="ddlDisplayDensity" runat="server" CssClass="form-select">
                    <asp:ListItem Value="compact" Text="Compact (Operational)" />
                    <asp:ListItem Value="comfortable" Text="Comfortable" />
                </asp:DropDownList>
            </div>
            <div class="pref-row"><span>Keep Sidebar Expanded</span><asp:CheckBox ID="chkSidebarExpanded" runat="server" /></div>
            <div class="pref-row"><span>Show Case Status Badges</span><asp:CheckBox ID="chkShowBadges" runat="server" /></div>
            <div class="pref-row" style="border:none;"><span>Show Relative Timestamps</span><asp:CheckBox ID="chkShowTimestamps" runat="server" /></div>

            <div style="display:flex; justify-content:flex-end; margin-top:16px;">
                <asp:Button ID="btnSaveAppearance" runat="server" Text="💾 Save Appearance Preferences" CssClass="btn-cyan" OnClick="btnSaveAppearance_Click" CausesValidation="false" />
            </div>
        </div>
    </div>

    <script>
        (function () {
            var accent = '<%= ActiveAccentHex %>';
            if (accent) document.documentElement.style.setProperty('--netra-accent', accent);
        })();
    </script>
</asp:Content>
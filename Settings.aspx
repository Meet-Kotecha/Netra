<%@ Page Title="Settings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="Netra.Settings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .settings-container { display: grid; grid-template-columns: 240px 1fr; gap: 20px; margin-top: 18px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; }
        .sub-nav-link { display: block; padding: 10px 12px; border-radius: 6px; color: #94a3b8; text-decoration: none; font-size: 0.82rem; font-weight: 600; margin-bottom: 4px; }
        .sub-nav-link.active, .sub-nav-link:hover { background: #12283e; color: #00d2ff; }
        .logout-btn-link { width: 100%; text-align: left; background: rgba(239,68,68,0.12); border: 1px solid rgba(239,68,68,0.35); color: #f87171; padding: 10px 12px; border-radius: 6px; font-size: 0.82rem; font-weight: 700; cursor: pointer; margin-top: 12px; }
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; margin-bottom: 18px; }
        .form-group { display: flex; flex-direction: column; gap: 6px; }
        .form-label { font-size: 0.65rem; font-weight: 800; color: #64748b; text-transform: uppercase; }
        .form-input { background: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 9px 12px; color: #ffffff; font-size: 0.82rem; outline: none; }
        .btn-cyan { background: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.82rem; font-weight: 800; cursor: pointer; }
        .asp-val-msg { color: #f87171; font-size: 0.72rem; }
        @media (max-width: 900px) { .settings-container, .form-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Account &amp; Platform Settings</div>
    <div style="font-size:0.76rem; color:#64748b;">Manage your SQL Server user profile, security credentials, notifications, and preferences.</div>

    <div class="settings-container">
        <div class="glass-panel">
            <a href="Settings.aspx" class="sub-nav-link active">👤 Profile</a>
            <a href="SecuritySettings.aspx" class="sub-nav-link">🛡️ Security &amp; Sessions</a>
            <a href="NotificationSettings.aspx" class="sub-nav-link">🔔 Notifications</a>
            <a href="AppearanceSettings.aspx" class="sub-nav-link">🎨 Appearance</a>
            <a href="SystemPreferences.aspx" class="sub-nav-link">⚙️ System Preferences</a>
            <asp:Button ID="btnLogout" runat="server" Text="🚪 Terminate Session &amp; Logout" CssClass="logout-btn-link" OnClick="btnLogout_Click" CausesValidation="false" />
        </div>

        <div class="glass-panel">
            <div style="font-size:1rem; font-weight:800; color:#fff; margin-bottom:14px;">👤 Profile Information</div>

            <asp:Label ID="lblStatusMessage" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;" />

            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label">FULL NAME</label>
                    <asp:TextBox ID="txtFullName" runat="server" CssClass="form-input" />
                    <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName" ErrorMessage="Full Name is required." CssClass="asp-val-msg" Display="Dynamic" ValidationGroup="SettingsGroup" />
                </div>

                <div class="form-group">
                    <label class="form-label">EMAIL ADDRESS</label>
                    <asp:TextBox ID="txtEmailAddress" runat="server" CssClass="form-input" />
                    <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmailAddress" ErrorMessage="Email Address is required." CssClass="asp-val-msg" Display="Dynamic" ValidationGroup="SettingsGroup" />
                    <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmailAddress" ValidationExpression="^[\w-\.]+@([\w-]+\.)+[\w-]{2,8}$" ErrorMessage="Enter a valid email address." CssClass="asp-val-msg" Display="Dynamic" ValidationGroup="SettingsGroup" />
                </div>

                <div class="form-group">
                    <label class="form-label">ASSIGNED ROLE</label>
                    <asp:TextBox ID="txtRole" runat="server" CssClass="form-input" ReadOnly="true" style="color:#00d2ff; font-weight:700;" />
                </div>

                <div class="form-group">
                    <label class="form-label">DEPARTMENT</label>
                    <asp:TextBox ID="txtDepartment" runat="server" CssClass="form-input" />
                </div>
            </div>

            <div style="display:flex; justify-content:flex-end; border-top:1px solid #1e293b; padding-top:14px;">
                <asp:Button ID="btnSaveChanges" runat="server" Text="💾 Save Profile to Database" CssClass="btn-cyan" OnClick="btnSaveChanges_Click" ValidationGroup="SettingsGroup" />
            </div>
        </div>
    </div>
</asp:Content>
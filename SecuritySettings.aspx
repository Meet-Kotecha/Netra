<%@ Page Title="Security Settings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="SecuritySettings.aspx.cs" Inherits="Netra.SecuritySettings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .settings-container { display: grid; grid-template-columns: 240px 1fr; gap: 20px; margin-top: 18px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 18px; }
        .sub-nav-link { display: block; padding: 10px 12px; border-radius: 6px; color: #94a3b8; text-decoration: none; font-size: 0.82rem; font-weight: 600; margin-bottom: 4px; }
        .sub-nav-link.active, .sub-nav-link:hover { background: #12283e; color: #00d2ff; }
        .form-input, .form-select { background: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 9px 12px; color: #ffffff; font-size: 0.82rem; width: 100%; margin-bottom: 10px; }
        .btn-cyan { background: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; }
        .btn-danger-sm { background: rgba(239,68,68,0.15); border: 1px solid rgba(239,68,68,0.4); color: #f87171; padding: 6px 12px; border-radius: 6px; font-size: 0.74rem; font-weight: 700; cursor: pointer; }
        .session-row { display: flex; justify-content: space-between; align-items: center; padding: 10px 12px; background: #070d18; border: 1px solid #1e293b; border-radius: 6px; margin-bottom: 8px; }
        @media (max-width: 900px) { .settings-container { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Security &amp; Active Sessions</div>
    <div style="font-size:0.76rem; color:#64748b;">Manage PBKDF2 password credentials, two-factor preferences, and active SQL Server <code>UserSessions</code>.</div>

    <div class="settings-container">
        <div class="glass-panel" style="height:fit-content;">
            <a href="Settings.aspx" class="sub-nav-link">👤 Profile</a>
            <a href="SecuritySettings.aspx" class="sub-nav-link active">🛡️ Security &amp; Sessions</a>
            <a href="NotificationSettings.aspx" class="sub-nav-link">🔔 Notifications</a>
            <a href="AppearanceSettings.aspx" class="sub-nav-link">🎨 Appearance</a>
            <a href="SystemPreferences.aspx" class="sub-nav-link">⚙️ System Preferences</a>
        </div>

        <div>
            <asp:Label ID="lblSecurityStatus" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;" />

            <div class="glass-panel">
                <div style="font-size:0.95rem; font-weight:800; color:#fff; margin-bottom:12px;">🔑 Change Password (PBKDF2-SHA256)</div>
                <div style="display:grid; grid-template-columns:1fr 1fr 1fr; gap:12px;">
                    <div>
                        <label style="font-size:0.65rem; font-weight:800; color:#64748b;">CURRENT PASSWORD</label>
                        <asp:TextBox ID="txtCurrentPassword" runat="server" TextMode="Password" CssClass="form-input" />
                    </div>
                    <div>
                        <label style="font-size:0.65rem; font-weight:800; color:#64748b;">NEW PASSWORD</label>
                        <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" CssClass="form-input" />
                    </div>
                    <div>
                        <label style="font-size:0.65rem; font-weight:800; color:#64748b;">CONFIRM NEW PASSWORD</label>
                        <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" CssClass="form-input" />
                    </div>
                </div>
                <asp:Button ID="btnChangePassword" runat="server" Text="Update Password" CssClass="btn-cyan" OnClick="btnChangePassword_Click" CausesValidation="false" />
            </div>

            <div class="glass-panel">
                <div style="font-size:0.95rem; font-weight:800; color:#fff; margin-bottom:12px;">🛡️ Two-Factor Authentication Preference</div>
                <div style="display:flex; gap:14px; align-items:center; flex-wrap:wrap;">
                    <label style="color:#cbd5e1; font-size:0.82rem; display:flex; align-items:center; gap:8px;">
                        <asp:CheckBox ID="chkTwoFactor" runat="server" /> Enable Two-Factor Protection
                    </label>
                    <asp:DropDownList ID="ddlTwoFactorMethod" runat="server" CssClass="form-select" style="width:220px; margin-bottom:0;">
                        <asp:ListItem Value="Authenticator App" Text="Authenticator App" />
                        <asp:ListItem Value="Email Verification" Text="Email Verification" />
                        <asp:ListItem Value="Hardware Security Key" Text="Hardware Security Key" />
                    </asp:DropDownList>
                    <asp:Button ID="btnSave2FA" runat="server" Text="Save 2FA Settings" CssClass="btn-cyan" OnClick="btnSave2FA_Click" CausesValidation="false" />
                </div>
            </div>

            <div class="glass-panel">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                    <div style="font-size:0.95rem; font-weight:800; color:#fff;">💻 Active Device Sessions (UserSessions)</div>
                    <asp:Button ID="btnRevokeOthers" runat="server" Text="Revoke All Other Sessions" CssClass="btn-danger-sm" OnClick="btnRevokeOthers_Click" CausesValidation="false" />
                </div>

                <asp:Repeater ID="rptSessions" runat="server" OnItemCommand="rptSessions_ItemCommand">
                    <ItemTemplate>
                        <div class="session-row">
                            <div>
                                <div style="font-size:0.82rem; font-weight:700; color:#fff;">
                                    <%#: Eval("DeviceName") %>
                                    <%# Convert.ToInt32(Eval("SessionID")) == CurrentSessionId ? "<span style='color:#10b981;font-size:0.7rem;margin-left:6px;'>● THIS SESSION</span>" : "" %>
                                </div>
                                <div style="font-size:0.72rem; color:#64748b;">
                                    IP: <%#: Eval("IPAddress") %> • <%#: Eval("Location") %> • Last active: <%# Convert.ToDateTime(Eval("LastActive")).ToString("yyyy-MM-dd HH:mm:ss") %>
                                </div>
                            </div>
                            <asp:Button ID="btnRevoke" runat="server" CommandName="Revoke" CommandArgument='<%# Eval("SessionID") %>'
                                Text="Revoke" CssClass="btn-danger-sm" Visible='<%# Convert.ToInt32(Eval("SessionID")) != CurrentSessionId %>' CausesValidation="false" />
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>
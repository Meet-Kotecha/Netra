<%@ Page Title="Register New Crime Case" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="RegisterCase.aspx.cs" Inherits="Netra.RegisterCase" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; margin-bottom: 18px; }
        .form-grid { display: grid; grid-template-columns: 1.4fr 1fr; gap: 20px; }
        .card-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; margin-bottom: 18px; }
        .panel-header { font-size: 0.9rem; font-weight: 700; color: #ffffff; margin-bottom: 14px; display: flex; align-items: center; gap: 8px; }
        .panel-header-icon { color: #00d2ff; }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-bottom: 12px; }
        .form-group { display: flex; flex-direction: column; gap: 5px; }
        .form-label { font-size: 0.68rem; font-weight: 800; color: #94a3b8; text-transform: uppercase; letter-spacing: 0.6px; }
        .form-control { width: 100%; background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 9px 12px; color: #f8fafc; font-size: 0.82rem; outline: none; }
        .form-control:focus { border-color: #00d2ff; }
        .form-control-readonly { color: #00d2ff; font-weight: 700; background-color: #09111f; }
        .dropzone { border: 2px dashed #1e293b; border-radius: 8px; padding: 24px 16px; text-align: center; background-color: #070d18; cursor: pointer; }
        .dropzone:hover { border-color: #00d2ff; }
        .form-action-bar { display: flex; justify-content: flex-end; align-items: center; gap: 12px; padding-top: 15px; border-top: 1px solid #1e293b; margin-top: 10px; }
        .btn-sec { background-color: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 10px 20px; border-radius: 6px; font-size: 0.82rem; font-weight: 600; cursor: pointer; }
        .btn-submit { background: linear-gradient(135deg, #00d2ff 0%, #00a8cc 100%); color: #070d18; border: none; padding: 10px 22px; border-radius: 6px; font-size: 0.82rem; font-weight: 700; cursor: pointer; }
        .val-msg { color: #ef4444; font-size: 0.72rem; display: block; }
        .status-alert { color: #10b981; font-size: 0.85rem; margin-right: auto; font-weight: 600; }
        @media (max-width: 900px) { .form-grid, .form-row { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-title">Register New Crime Case</div>

    <div class="form-grid">
        <div>
            <div class="card-panel">
                <div class="panel-header"><span class="panel-header-icon">📄</span> Case Information</div>
                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Case Number (Auto-Generated)</label>
                        <asp:TextBox ID="txtCaseNumber" runat="server" CssClass="form-control form-control-readonly" ReadOnly="true" />
                    </div>
                    <div class="form-group">
                        <label class="form-label">Crime Type</label>
                        <asp:DropDownList ID="ddlCrimeType" runat="server" CssClass="form-control">
                            <asp:ListItem Value="" Text="Select Type..." />
                            <asp:ListItem Value="Cybercrime" Text="Cybercrime" />
                            <asp:ListItem Value="Cyber Espionage" Text="Cyber Espionage" />
                            <asp:ListItem Value="Financial Fraud" Text="Financial Fraud" />
                            <asp:ListItem Value="Narcotics Distribution" Text="Narcotics Distribution" />
                            <asp:ListItem Value="Vehicle Theft" Text="Vehicle Theft" />
                            <asp:ListItem Value="Smuggling" Text="Smuggling" />
                            <asp:ListItem Value="Identity Theft" Text="Identity Theft" />
                            <asp:ListItem Value="Armed Robbery" Text="Armed Robbery" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator ID="rfvCrimeType" runat="server" ControlToValidate="ddlCrimeType" InitialValue="" ErrorMessage="Please select a crime type." CssClass="val-msg" Display="Dynamic" />
                    </div>
                </div>

                <div class="form-group" style="margin-bottom:12px;">
                    <label class="form-label">Case Title</label>
                    <asp:TextBox ID="txtTitle" runat="server" CssClass="form-control" Placeholder="Concise incident headline..." />
                    <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle" ErrorMessage="Case title is required." CssClass="val-msg" Display="Dynamic" />
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Incident Date</label>
                        <asp:TextBox ID="txtIncidentDate" runat="server" TextMode="Date" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="txtIncidentDate" ErrorMessage="Incident date required." CssClass="val-msg" Display="Dynamic" />
                    </div>
                    <div class="form-group">
                        <label class="form-label">Incident Time</label>
                        <asp:TextBox ID="txtIncidentTime" runat="server" TextMode="Time" CssClass="form-control" />
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Severity</label>
                        <asp:DropDownList ID="ddlSeverity" runat="server" CssClass="form-control">
                            <asp:ListItem Value="Critical" Text="Critical" />
                            <asp:ListItem Value="High" Text="High" Selected="True" />
                            <asp:ListItem Value="Medium" Text="Medium" />
                            <asp:ListItem Value="Low" Text="Low" />
                        </asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Case Status</label>
                        <asp:DropDownList ID="ddlCaseStatus" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                </div>
            </div>

            <div class="card-panel">
                <div class="panel-header"><span class="panel-header-icon">≡</span> Case Description & Investigation</div>
                <div class="form-group" style="margin-bottom:12px;">
                    <label class="form-label">Detailed Summary</label>
                    <asp:TextBox ID="txtSummary" runat="server" TextMode="MultiLine" Rows="4" CssClass="form-control" Placeholder="Enter comprehensive details of the incident..." />
                    <asp:RequiredFieldValidator ID="rfvSummary" runat="server" ControlToValidate="txtSummary" ErrorMessage="Case summary is required." CssClass="val-msg" Display="Dynamic" />
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Assigned Investigator</label>
                        <asp:DropDownList ID="ddlInvestigator" runat="server" CssClass="form-control"></asp:DropDownList>
                    </div>
                    <div class="form-group">
                        <label class="form-label">Modus Operandi (Tags)</label>
                        <asp:TextBox ID="txtModus" runat="server" CssClass="form-control" Placeholder="e.g. Spear Phishing, Coordinated..." />
                    </div>
                </div>

                <div class="form-group">
                    <label class="form-label">Initial Investigation Notes</label>
                    <asp:TextBox ID="txtNotes" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-control" Placeholder="Preliminary findings and next steps (stored in CaseNotes)..." />
                </div>
            </div>
        </div>

        <div>
            <div class="card-panel">
                <div class="panel-header"><span class="panel-header-icon">📍</span> Location & GIS Coordinates</div>
                <div class="form-group" style="margin-bottom:12px;">
                    <label class="form-label">District / Region</label>
                    <asp:DropDownList ID="ddlDistrict" runat="server" CssClass="form-control">
                        <asp:ListItem Value="Bengaluru Urban" Text="Bengaluru Urban" Selected="True" />
                        <asp:ListItem Value="Bengaluru Rural" Text="Bengaluru Rural" />
                        <asp:ListItem Value="Sector 7G" Text="Sector 7G" />
                        <asp:ListItem Value="Central District" Text="Central District" />
                        <asp:ListItem Value="West District" Text="West District" />
                        <asp:ListItem Value="Mysuru" Text="Mysuru" />
                    </asp:DropDownList>
                </div>

                <div class="form-group" style="margin-bottom:12px;">
                    <label class="form-label">Sector / Street Location</label>
                    <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" Placeholder="e.g. Sector 4, Downtown Tech Corridor" />
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label class="form-label">Latitude</label>
                        <asp:TextBox ID="txtLat" runat="server" CssClass="form-control" Text="12.971600" />
                    </div>
                    <div class="form-group">
                        <label class="form-label">Longitude</label>
                        <asp:TextBox ID="txtLng" runat="server" CssClass="form-control" Text="77.594600" />
                    </div>
                </div>
            </div>

            <div class="card-panel">
                <div class="panel-header"><span class="panel-header-icon">👥</span> Related Persons (Optional)</div>
                <div class="form-group" style="margin-bottom:12px;">
                    <label class="form-label">Victim Name</label>
                    <asp:TextBox ID="txtVictim" runat="server" CssClass="form-control" Placeholder="Link or create victim record..." />
                </div>
                <div class="form-group">
                    <label class="form-label">Suspect / Person of Interest Name</label>
                    <asp:TextBox ID="txtSuspect" runat="server" CssClass="form-control" Placeholder="Link or create suspect record..." />
                </div>
            </div>

            <div class="card-panel">
                <div class="panel-header"><span class="panel-header-icon">📎</span> Evidence Attachment</div>
                <div class="dropzone" onclick="document.getElementById('<%= fileUpload.ClientID %>').click();">
                    <div style="font-size:1.5rem; color:#00d2ff;">☁️</div>
                    <div style="font-size:0.8rem; color:#fff; font-weight:600; margin:4px 0;">Attach Evidence File</div>
                    <div style="font-size:0.7rem; color:#64748b;" id="lblSelectedFile">Click to browse (saved to App_Data/Uploads)</div>
                    <asp:FileUpload ID="fileUpload" runat="server" Style="display:none;" onchange="document.getElementById('lblSelectedFile').innerText = this.files.length ? this.files[0].name : 'No file selected';" />
                </div>
            </div>
        </div>
    </div>

    <div class="form-action-bar">
        <asp:Label ID="lblStatus" runat="server" CssClass="status-alert"></asp:Label>
        <button type="button" class="btn-sec" onclick="window.location.href='CrimeCases.aspx';">View All Cases</button>
        <asp:Button ID="btnSaveDraft" runat="server" Text="Save as Pending Ingestion" CssClass="btn-sec" OnClick="btnSaveDraft_Click" CausesValidation="false" />
        <asp:Button ID="btnRegister" runat="server" Text="✅ Register Case" CssClass="btn-submit" OnClick="btnRegister_Click" />
    </div>
</asp:Content>
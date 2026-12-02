<%@ Page Title="Persons Directory" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PersonsDirectory.aspx.cs" Inherits="Netra.PersonsDirectory" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; }
        .filter-bar { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 14px 16px; margin-bottom: 18px; display: grid; grid-template-columns: 1.6fr 1fr auto auto; gap: 12px; align-items: center; }
        .filter-input, .filter-select { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 8px 12px; color: #f8fafc; font-size: 0.8rem; outline: none; width: 100%; }
        .btn-outline { background-color: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .directory-table-container { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; overflow: hidden; }
        .directory-table { width: 100%; border-collapse: collapse; }
        .directory-table th { background-color: #070d18; padding: 12px 16px; font-size: 0.68rem; font-weight: 800; color: #64748b; text-align: left; border-bottom: 1px solid #1e293b; }
        .directory-table td { padding: 12px 16px; font-size: 0.8rem; color: #cbd5e1; border-bottom: 1px solid #141f30; vertical-align: middle; }
        .person-profile-cell { display: flex; align-items: center; gap: 10px; }
        .person-thumb { width: 36px; height: 36px; border-radius: 50%; object-fit: cover; border: 1px solid #00d2ff; }
        .type-badge { padding: 3px 8px; border-radius: 4px; font-size: 0.65rem; font-weight: 800; text-transform: uppercase; }
        .badge-high { background: rgba(239, 68, 68, 0.15); color: #ef4444; border: 1px solid rgba(239, 68, 68, 0.3); }
        .badge-med { background: rgba(245, 158, 11, 0.15); color: #f59e0b; border: 1px solid rgba(245, 158, 11, 0.3); }
        .badge-low { background: rgba(56, 189, 248, 0.15); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.3); }
        .btn-view-link { color: #00d2ff; font-weight: 700; text-decoration: none; font-size: 0.78rem; }
        .modal-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.75); display: none; align-items: center; justify-content: center; z-index: 9999; }
        .modal-box { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; width: 460px; padding: 22px; }
        .modal-label { font-size: 0.65rem; font-weight: 800; color: #64748b; text-transform: uppercase; display: block; margin-bottom: 4px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div class="page-title">Persons & Suspects Directory</div>
        <button type="button" class="btn-cyan" onclick="document.getElementById('modalAddPerson').style.display='flex';">+ Add Person</button>
    </div>

    <asp:Label ID="lblBanner" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;"></asp:Label>

    <div class="filter-bar">
        <asp:TextBox ID="txtSearchQuery" runat="server" CssClass="filter-input" Placeholder="🔍 Search by Name, Alias, National ID, or Location..." />
        <asp:DropDownList ID="ddlRiskFilter" runat="server" CssClass="filter-select">
            <asp:ListItem Value="All" Text="All Risk Levels" />
            <asp:ListItem Value="Critical" Text="Critical" />
            <asp:ListItem Value="High" Text="High" />
            <asp:ListItem Value="Medium" Text="Medium" />
            <asp:ListItem Value="Low" Text="Low" />
        </asp:DropDownList>
        <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn-cyan" OnClick="btnSearch_Click" CausesValidation="false" />
        <asp:Button ID="btnReset" runat="server" Text="Reset" CssClass="btn-outline" OnClick="btnReset_Click" CausesValidation="false" />
    </div>

    <div class="directory-table-container">
        <table class="directory-table">
            <thead>
                <tr>
                    <th>PROFILE</th>
                    <th>ALIAS</th>
                    <th>NATIONAL ID</th>
                    <th>RISK LEVEL</th>
                    <th>LAST KNOWN LOCATION</th>
                    <th>CREATED</th>
                    <th>PROFILE</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptPersons" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td>
                                <div class="person-profile-cell">
                                    <img src='<%#: ResolvePhoto(Eval("PhotoPath")) %>' class="person-thumb" alt="Profile" onerror="this.src='Images/Keval.jpeg';" />
                                    <div>
                                        <div style="font-weight:800; color:#fff;"><%#: Eval("FullName") %></div>
                                        <div style="font-size:0.68rem; color:#64748b;">DOB: <%# FormatDob(Eval("DateOfBirth")) %></div>
                                    </div>
                                </div>
                            </td>
                            <td style="color:#38bdf8; font-weight:600;"><%#: Eval("Alias") ?? "—" %></td>
                            <td><%#: Eval("NationalID") ?? "—" %></td>
                            <td><span class='type-badge <%# GetRiskCss(Eval("RiskLevel")) %>'><%#: Eval("RiskLevel") %></span></td>
                            <td>📍 <%#: Eval("LastKnownLocation") ?? "Unknown" %></td>
                            <td style="font-size:0.72rem; color:#64748b;"><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("yyyy-MM-dd") %></td>
                            <td><a href='PersonProfile.aspx?id=<%# Eval("PersonID") %>' class="btn-view-link">View Profile →</a></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>

    <div id="modalAddPerson" class="modal-overlay">
        <div class="modal-box">
            <div style="font-size:1.05rem; font-weight:800; color:#fff; margin-bottom:14px;">➕ Add Person Record</div>

            <label class="modal-label">Full Name *</label>
            <asp:TextBox ID="txtNewFullName" runat="server" CssClass="filter-input" style="margin-bottom:10px;" Placeholder="e.g. Vikram Rathore" />

            <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:10px;">
                <div>
                    <label class="modal-label">Alias</label>
                    <asp:TextBox ID="txtNewAlias" runat="server" CssClass="filter-input" Placeholder="e.g. Viper" />
                </div>
                <div>
                    <label class="modal-label">National ID</label>
                    <asp:TextBox ID="txtNewNationalId" runat="server" CssClass="filter-input" Placeholder="e.g. IND-44920" />
                </div>
            </div>

            <div style="display:grid; grid-template-columns:1fr 1fr; gap:10px; margin-bottom:10px;">
                <div>
                    <label class="modal-label">Date of Birth</label>
                    <asp:TextBox ID="txtNewDob" runat="server" TextMode="Date" CssClass="filter-input" />
                </div>
                <div>
                    <label class="modal-label">Risk Level</label>
                    <asp:DropDownList ID="ddlNewRiskLevel" runat="server" CssClass="filter-select">
                        <asp:ListItem Value="Critical" Text="Critical" />
                        <asp:ListItem Value="High" Text="High" Selected="True" />
                        <asp:ListItem Value="Medium" Text="Medium" />
                        <asp:ListItem Value="Low" Text="Low" />
                    </asp:DropDownList>
                </div>
            </div>

            <label class="modal-label">Last Known Location</label>
            <asp:TextBox ID="txtNewLocation" runat="server" CssClass="filter-input" style="margin-bottom:10px;" Placeholder="e.g. Sector 4, Bengaluru" />

            <label class="modal-label">Notes</label>
            <asp:TextBox ID="txtNewNotes" runat="server" TextMode="MultiLine" Rows="2" CssClass="filter-input" style="margin-bottom:14px;" Placeholder="Intelligence background..." />

            <div style="display:flex; justify-content:flex-end; gap:10px;">
                <button type="button" class="btn-outline" onclick="document.getElementById('modalAddPerson').style.display='none';">Cancel</button>
                <asp:Button ID="btnSavePerson" runat="server" Text="Save Entity" CssClass="btn-cyan" OnClick="btnSavePerson_Click" CausesValidation="false" />
            </div>
        </div>
    </div>
</asp:Content>
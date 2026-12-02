<%@ Page Title="Person Investigation Profile" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="PersonProfile.aspx.cs" Inherits="Netra.PersonProfile" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .profile-container { display: grid; grid-template-columns: 310px 1fr; gap: 20px; }
        .glass-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .profile-img-large { width: 100%; height: 260px; object-fit: cover; border-radius: 8px; border: 2px solid #00d2ff; margin-bottom: 12px; background-color: #070d18; display: block; }
        .badge-status { background: rgba(239, 68, 68, 0.2); color: #f87171; border: 1px solid #ef4444; font-size: 0.7rem; font-weight: 800; padding: 6px 10px; border-radius: 4px; text-align: center; display: block; margin-bottom: 10px; }
        .profile-name { font-size: 1.5rem; font-weight: 800; color: #ffffff; margin-bottom: 4px; }
        .profile-role { font-size: 0.75rem; font-weight: 800; color: #38bdf8; letter-spacing: 0.8px; text-transform: uppercase; margin-bottom: 16px; }
        .info-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 16px; }
        .info-box { background-color: #070d18; border: 1px solid #1e293b; padding: 12px; border-radius: 6px; }
        .info-label { font-size: 0.65rem; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 4px; }
        .info-val { font-size: 0.85rem; font-weight: 800; color: #ffffff; }
        .table-custom { width: 100%; border-collapse: collapse; }
        .table-custom th { background: #070d18; color: #64748b; font-size: 0.68rem; padding: 10px; text-align: left; border-bottom: 1px solid #1e293b; }
        .table-custom td { padding: 10px; font-size: 0.78rem; color: #cbd5e1; border-bottom: 1px solid #1e293b; }
        .form-select, .form-input { background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 7px 10px; border-radius: 6px; font-size: 0.78rem; }
        .btn-cyan-sm { background: #00d2ff; color: #070d18; border: none; padding: 7px 14px; border-radius: 6px; font-size: 0.76rem; font-weight: 800; cursor: pointer; }
        @media (max-width: 900px) { .profile-container, .info-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div style="font-size: 0.78rem; margin-bottom: 14px; display:flex; justify-content:space-between;">
        <a href="PersonsDirectory.aspx" style="color:#00d2ff; text-decoration:none; font-weight:700;">← Back to Persons Directory</a>
        <a href="NetworkAnalysis.aspx" style="color:#38bdf8; text-decoration:none; font-weight:700;">🕸️ View in Network Analysis →</a>
    </div>

    <asp:HiddenField ID="hfPersonId" runat="server" />

    <div class="profile-container">
        <div>
            <div class="glass-card" style="text-align: center;">
                <asp:Image ID="imgPersonPhoto" runat="server" CssClass="profile-img-large" AlternateText="Person Profile" />
                <div class="badge-status"><asp:Label ID="lblRiskBadge" runat="server" /></div>
                <div style="font-size: 0.75rem; color: #94a3b8;">Record ID: #<asp:Label ID="lblPersonID" runat="server" /></div>
                <div style="font-size: 0.75rem; color: #64748b; margin-top: 6px;">📍 <asp:Label ID="lblLocation" runat="server" /></div>
            </div>
        </div>

        <div>
            <div class="glass-card">
                <div class="profile-name"><asp:Label ID="lblFullName" runat="server" /></div>
                <div class="profile-role"><asp:Label ID="lblPersonType" runat="server" /></div>

                <div class="info-grid">
                    <div class="info-box">
                        <div class="info-label">Date of Birth</div>
                        <div class="info-val"><asp:Label ID="lblDOB" runat="server" /></div>
                    </div>
                    <div class="info-box">
                        <div class="info-label">National ID</div>
                        <div class="info-val"><asp:Label ID="lblNationalID" runat="server" /></div>
                    </div>
                    <div class="info-box">
                        <div class="info-label">Known Alias</div>
                        <div class="info-val"><asp:Label ID="lblAlias" runat="server" /></div>
                    </div>
                    <div class="info-box">
                        <div class="info-label">Gender</div>
                        <div class="info-val"><asp:Label ID="lblGender" runat="server" /></div>
                    </div>
                </div>

                <div style="background:#070d18; border:1px solid #1e293b; border-radius:6px; padding:12px; font-size:0.8rem; color:#cbd5e1;">
                    <strong style="color:#00d2ff;">Intelligence Notes:</strong> <asp:Label ID="lblNotes" runat="server" />
                </div>
            </div>

            <div class="glass-card">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                    <div style="font-size:0.9rem; font-weight:800; color:#fff;">📁 Linked Crime Cases (CasePersons)</div>
                    <div style="display:flex; gap:8px;">
                        <asp:DropDownList ID="ddlLinkCase" runat="server" CssClass="form-select"></asp:DropDownList>
                        <asp:DropDownList ID="ddlCaseRole" runat="server" CssClass="form-select">
                            <asp:ListItem Value="Suspect" Text="Suspect" />
                            <asp:ListItem Value="Person of Interest" Text="POI" />
                            <asp:ListItem Value="Witness" Text="Witness" />
                            <asp:ListItem Value="Victim" Text="Victim" />
                        </asp:DropDownList>
                        <asp:Button ID="btnLinkCase" runat="server" Text="Link Case" CssClass="btn-cyan-sm" OnClick="btnLinkCase_Click" CausesValidation="false" />
                    </div>
                </div>
                <table class="table-custom">
                    <thead>
                        <tr>
                            <th>CASE NUMBER</th>
                            <th>TITLE</th>
                            <th>ROLE IN CASE</th>
                            <th>SEVERITY</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptLinkedCases" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td><a href='CrimeCases.aspx?caseId=<%# Eval("CaseID") %>' style="color:#00d2ff; font-weight:700; text-decoration:none;"><%#: Eval("CaseNumber") %></a></td>
                                    <td><%#: Eval("CaseTitle") %></td>
                                    <td><%#: Eval("RoleInCase") %></td>
                                    <td><%#: Eval("CaseSeverity") %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>

            <div class="glass-card">
                <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
                    <div style="font-size:0.9rem; font-weight:800; color:#fff;">🕸️ Known Associates (PersonRelationships)</div>
                    <div style="display:flex; gap:8px;">
                        <asp:DropDownList ID="ddlAssociatePerson" runat="server" CssClass="form-select"></asp:DropDownList>
                        <asp:TextBox ID="txtRelationshipType" runat="server" CssClass="form-input" Placeholder="e.g. Co-Conspirator" style="width:140px;" />
                        <asp:Button ID="btnAddAssociate" runat="server" Text="Add Link" CssClass="btn-cyan-sm" OnClick="btnAddAssociate_Click" CausesValidation="false" />
                    </div>
                </div>
                <table class="table-custom">
                    <thead>
                        <tr>
                            <th>ASSOCIATE</th>
                            <th>RELATIONSHIP</th>
                            <th>STRENGTH</th>
                            <th>NOTES</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptAssociates" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td>
                                        <a href='PersonProfile.aspx?id=<%# GetOtherPersonId(Eval("Person1ID"), Eval("Person2ID")) %>' style="color:#00d2ff; font-weight:700; text-decoration:none;">
                                            <%#: GetOtherPersonName(Eval("Person1ID"), Eval("Person1Name"), Eval("Person2Name")) %>
                                        </a>
                                    </td>
                                    <td><%#: Eval("RelationshipType") %></td>
                                    <td><%# Eval("StrengthScore") %></td>
                                    <td><%#: Eval("Notes") %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</asp:Content>
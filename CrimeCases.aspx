<%@ Page Title="Crime Cases" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="CrimeCases.aspx.cs" Inherits="Netra.CrimeCases" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .page-title h2 { font-size: 1.4rem; font-weight: 800; color: #ffffff; margin: 0; }
        .page-title p { font-size: 0.78rem; color: #64748b; margin-top: 4px; }
        .btn-add-case { background-color: #00d2ff; color: #070d18; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; text-decoration: none; border: none; cursor: pointer; }
        .filter-toolbar { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 14px 16px; margin-bottom: 18px; }
        .filter-row { display: grid; grid-template-columns: 1.6fr 1fr 1fr 1fr 1fr auto auto; gap: 10px; align-items: end; }
        .filter-group { display: flex; flex-direction: column; gap: 4px; }
        .filter-label { font-size: 0.65rem; font-weight: 800; color: #64748b; letter-spacing: 0.6px; }
        .filter-input, .filter-select { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 8px 10px; color: #f8fafc; font-size: 0.78rem; outline: none; width: 100%; }
        .btn-filter { background-color: #162234; border: 1px solid #1e293b; color: #00d2ff; padding: 8px 14px; border-radius: 6px; font-size: 0.78rem; font-weight: 700; cursor: pointer; }
        .table-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; overflow: hidden; margin-bottom: 20px; }
        .cases-table { width: 100%; border-collapse: collapse; }
        .cases-table th { text-align: left; font-size: 0.68rem; font-weight: 700; color: #64748b; text-transform: uppercase; padding: 12px 16px; border-bottom: 1px solid #1e293b; background-color: #070d18; }
        .cases-table td { padding: 12px 16px; border-bottom: 1px solid #141f30; font-size: 0.8rem; color: #cbd5e1; vertical-align: middle; }
        .case-id-link { color: #00d2ff; text-decoration: none; font-weight: 700; cursor: pointer; background: none; border: none; padding: 0; font-size: 0.8rem; }
        .badge-severity { display: inline-block; padding: 3px 8px; border-radius: 4px; font-size: 0.65rem; font-weight: 800; text-transform: uppercase; }
        .severity-critical { background-color: rgba(239, 68, 68, 0.15); color: #ef4444; border: 1px solid rgba(239, 68, 68, 0.3); }
        .severity-high { background-color: rgba(245, 158, 11, 0.15); color: #f59e0b; border: 1px solid rgba(245, 158, 11, 0.3); }
        .severity-medium { background-color: rgba(56, 189, 248, 0.15); color: #38bdf8; border: 1px solid rgba(56, 189, 248, 0.3); }
        .severity-low { background-color: rgba(16, 185, 129, 0.15); color: #10b981; border: 1px solid rgba(16, 185, 129, 0.3); }
        .detail-drawer { background-color: #0b1320; border: 1px solid #00d2ff; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .note-item { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 10px 12px; margin-bottom: 8px; font-size: 0.78rem; }
        @media (max-width: 1000px) { .filter-row { grid-template-columns: 1fr 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div class="page-title">
            <h2>Crime Cases</h2>
            <p>Search, inspect, update status, and log investigation notes on registered crime cases.</p>
        </div>
        <a href="RegisterCase.aspx" class="btn-add-case">➕ Add New Case</a>
    </div>

    <asp:Label ID="lblActionStatus" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;"></asp:Label>

    <asp:Panel ID="pnlCaseDetail" runat="server" Visible="false" CssClass="detail-drawer">
        <asp:HiddenField ID="hfSelectedCaseId" runat="server" />
        <div style="display:flex; justify-content:space-between; align-items:flex-start; gap:16px; margin-bottom:14px;">
            <div>
                <div style="font-size:0.72rem; color:#00d2ff; font-weight:800;"><asp:Label ID="lblDetailCaseNumber" runat="server" /></div>
                <div style="font-size:1.15rem; font-weight:800; color:#fff;"><asp:Label ID="lblDetailTitle" runat="server" /></div>
                <div style="font-size:0.78rem; color:#94a3b8; margin-top:4px;"><asp:Label ID="lblDetailDescription" runat="server" /></div>
            </div>
            <div style="display:flex; gap:8px; align-items:center;">
                <asp:DropDownList ID="ddlUpdateStatus" runat="server" CssClass="filter-select" style="width:190px;"></asp:DropDownList>
                <asp:Button ID="btnUpdateStatus" runat="server" Text="Update Status" CssClass="btn-add-case" OnClick="btnUpdateStatus_Click" CausesValidation="false" />
                <asp:Button ID="btnCloseDrawer" runat="server" Text="✕" CssClass="btn-filter" OnClick="btnCloseDrawer_Click" CausesValidation="false" />
            </div>
        </div>

        <div style="border-top:1px solid #1e293b; padding-top:12px;">
            <div style="font-size:0.75rem; font-weight:800; color:#cbd5e1; margin-bottom:8px;">📝 CASE INVESTIGATION NOTES</div>
            <asp:Repeater ID="rptCaseNotes" runat="server">
                <ItemTemplate>
                    <div class="note-item">
                        <div style="display:flex; justify-content:space-between; color:#00d2ff; font-size:0.7rem; font-weight:700; margin-bottom:4px;">
                            <span><%#: Eval("AuthorName") %></span>
                            <span><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("yyyy-MM-dd HH:mm") %></span>
                        </div>
                        <div style="color:#e2e8f0;"><%#: Eval("NoteText") %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>

            <div style="display:flex; gap:8px; margin-top:10px;">
                <asp:TextBox ID="txtNewNote" runat="server" CssClass="filter-input" Placeholder="Add investigation note to this case..." />
                <asp:Button ID="btnAddNote" runat="server" Text="+ Add Note" CssClass="btn-filter" OnClick="btnAddNote_Click" CausesValidation="false" />
            </div>
        </div>
    </asp:Panel>

    <div class="filter-toolbar">
        <div class="filter-row">
            <div class="filter-group">
                <span class="filter-label">SEARCH</span>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="filter-input" Placeholder="🔍 Case #, Title, Description, Location..." />
            </div>
            <div class="filter-group">
                <span class="filter-label">CRIME TYPE</span>
                <asp:DropDownList ID="ddlCrimeType" runat="server" CssClass="filter-select"></asp:DropDownList>
            </div>
            <div class="filter-group">
                <span class="filter-label">DISTRICT</span>
                <asp:DropDownList ID="ddlDistrict" runat="server" CssClass="filter-select"></asp:DropDownList>
            </div>
            <div class="filter-group">
                <span class="filter-label">STATUS</span>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="filter-select"></asp:DropDownList>
            </div>
            <div class="filter-group">
                <span class="filter-label">SEVERITY</span>
                <asp:DropDownList ID="ddlSeverity" runat="server" CssClass="filter-select">
                    <asp:ListItem Value="All" Text="All Severities" />
                    <asp:ListItem Value="Critical" Text="Critical" />
                    <asp:ListItem Value="High" Text="High" />
                    <asp:ListItem Value="Medium" Text="Medium" />
                    <asp:ListItem Value="Low" Text="Low" />
                </asp:DropDownList>
            </div>
            <asp:Button ID="btnFilter" runat="server" Text="Filter" CssClass="btn-add-case" OnClick="btnFilter_Click" CausesValidation="false" />
            <asp:Button ID="btnReset" runat="server" Text="Reset" CssClass="btn-filter" OnClick="btnReset_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="table-card">
        <table class="cases-table">
            <thead>
                <tr>
                    <th>CASE ID</th>
                    <th>TITLE</th>
                    <th>CRIME TYPE</th>
                    <th>DATE</th>
                    <th>LOCATION</th>
                    <th>DISTRICT</th>
                    <th>SEVERITY</th>
                    <th>STATUS</th>
                    <th>INVESTIGATOR</th>
                    <th>MANAGE</th>
                </tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptCases" runat="server" OnItemCommand="rptCases_ItemCommand">
                    <ItemTemplate>
                        <tr>
                            <td>
                                <asp:LinkButton ID="lnkInspect" runat="server" CommandName="Inspect" CommandArgument='<%# Eval("CaseID") %>' CssClass="case-id-link" CausesValidation="false">
                                    <%#: Eval("CaseNumber") %>
                                </asp:LinkButton>
                            </td>
                            <td style="font-weight:600; color:#fff;"><%#: Eval("Title") %></td>
                            <td><%#: Eval("CrimeType") %></td>
                            <td><%# Convert.ToDateTime(Eval("IncidentDate")).ToString("yyyy-MM-dd") %></td>
                            <td><%#: Eval("LocationSector") %></td>
                            <td><%#: Eval("District") %></td>
                            <td>
                                <span class='badge-severity <%# GetSeverityCss(Eval("Severity")) %>'><%#: Eval("Severity") %></span>
                            </td>
                            <td><%#: Eval("StatusName") %></td>
                            <td><%#: Eval("AssignedOfficerName") ?? "Unassigned" %></td>
                            <td>
                                <asp:LinkButton ID="btnInspectBtn" runat="server" CommandName="Inspect" CommandArgument='<%# Eval("CaseID") %>' CssClass="case-id-link" CausesValidation="false">
                                    Inspect / Notes
                                </asp:LinkButton>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>

        <div style="padding:12px 18px; border-top:1px solid #1e293b; font-size:0.75rem; color:#64748b;">
            <asp:Label ID="lblCaseCounter" runat="server" />
        </div>
    </div>
</asp:Content>
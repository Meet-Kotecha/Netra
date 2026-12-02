<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UserManagement.aspx.cs" Inherits="Netra.UserManagement" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; transition: all 0.2s ease; display: inline-flex; align-items: center; gap: 6px; }
        .btn-cyan:hover { box-shadow: 0 0 12px rgba(0, 210, 255, 0.4); }
        .btn-outline { background-color: #0b1320; border: 1px solid #1e293b; color: #cbd5e1; padding: 7px 14px; border-radius: 6px; font-size: 0.76rem; font-weight: 700; cursor: pointer; transition: all 0.2s ease; text-decoration: none; }
        .btn-danger-sm { background-color: rgba(239, 68, 68, 0.15); border: 1px solid rgba(239, 68, 68, 0.4); color: #f87171; padding: 5px 10px; border-radius: 5px; font-size: 0.72rem; font-weight: 700; cursor: pointer; }
        .btn-success-sm { background-color: rgba(16, 185, 129, 0.15); border: 1px solid rgba(16, 185, 129, 0.4); color: #34d399; padding: 5px 10px; border-radius: 5px; font-size: 0.72rem; font-weight: 700; cursor: pointer; }
        .filter-bar-container { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 14px 18px; margin-bottom: 20px; display: grid; grid-template-columns: 1fr 180px 160px; gap: 12px; align-items: center; }
        .search-input { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 9px 14px; color: #ffffff; font-size: 0.8rem; outline: none; width: 100%; }
        .filter-select { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 9px 12px; color: #ffffff; font-size: 0.78rem; outline: none; cursor: pointer; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .user-table { width: 100%; border-collapse: collapse; }
        .user-table th { background-color: #070d18; padding: 12px 14px; font-size: 0.65rem; font-weight: 800; color: #64748b; text-transform: uppercase; text-align: left; border-bottom: 1px solid #1e293b; }
        .user-table td { padding: 14px; font-size: 0.78rem; color: #cbd5e1; border-bottom: 1px solid #1e293b; vertical-align: middle; }
        .user-avatar { width: 32px; height: 32px; border-radius: 50%; background-color: #00d2ff; color: #070d18; font-weight: 800; font-size: 0.75rem; display: flex; align-items: center; justify-content: center; }
        .badge-role { background: rgba(0, 210, 255, 0.15); color: #00d2ff; border: 1px solid rgba(0, 210, 255, 0.3); font-size: 0.65rem; font-weight: 800; padding: 3px 8px; border-radius: 4px; }
        .badge-status-active { color: #10b981; font-weight: 700; font-size: 0.75rem; }
        .badge-status-suspended { color: #ef4444; font-weight: 700; font-size: 0.75rem; }
        .modal-overlay { position: fixed; top: 0; left: 0; width: 100%; height: 100%; background: rgba(0, 0, 0, 0.75); display: none; align-items: center; justify-content: center; z-index: 9999; }
        .modal-box { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; width: 460px; padding: 22px; box-shadow: 0 10px 30px rgba(0, 0, 0, 0.5); }
        .modal-label { font-size: 0.65rem; font-weight: 800; color: #64748b; text-transform: uppercase; margin-bottom: 4px; display: block; }
        .modal-input { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 8px 12px; color: #ffffff; font-size: 0.8rem; width: 100%; margin-bottom: 12px; outline: none; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div>
            <div class="page-title">User Management</div>
            <div style="font-size:0.75rem; color:#64748b; margin-top:4px;">Manage platform access, assign roles, and monitor active intelligence personnel.</div>
        </div>
        <button type="button" class="btn-cyan" onclick="openUserModal(0,'','','2','Crime Intelligence Unit')">👤+ Add User</button>
    </div>

    <asp:Label ID="lblBanner" runat="server" Visible="false" style="display:block; margin-bottom:14px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;"></asp:Label>

    <div class="filter-bar-container">
        <input type="text" id="txtSearchUser" class="search-input" placeholder="🔍 Search by name, email, or department..." onkeyup="filterUserList()" />
        <select id="ddlRoleFilter" class="filter-select" onchange="filterUserList()">
            <option value="ALL">Role: All</option>
            <option value="Administrator">Administrator</option>
            <option value="Intelligence Analyst">Intelligence Analyst</option>
            <option value="Investigating Officer">Investigating Officer</option>
        </select>
        <select id="ddlStatusFilter" class="filter-select" onchange="filterUserList()">
            <option value="ALL">Status: All</option>
            <option value="Active">Active</option>
            <option value="Suspended">Suspended</option>
        </select>
    </div>

    <div class="glass-panel">
        <table class="user-table" id="tblUsers">
            <thead>
                <tr>
                    <th>USER</th>
                    <th>EMAIL</th>
                    <th>ROLE</th>
                    <th>DEPARTMENT</th>
                    <th>STATUS</th>
                    <th>CREATED</th>
                    <th style="text-align:right;">ACTIONS</th>
                </tr>
            </thead>
            <tbody id="userTableBody">
                <asp:Repeater ID="rptUsers" runat="server" OnItemCommand="rptUsers_ItemCommand">
                    <ItemTemplate>
                        <tr class="user-row" data-role="<%# Eval("RoleName") %>" data-status="<%# (bool)Eval("IsActive") ? "Active" : "Suspended" %>">
                            <td>
                                <div style="display:flex; align-items:center; gap:10px;">
                                    <div class="user-avatar"><%# GetInitials(Eval("FullName")) %></div>
                                    <span style="font-weight:800; color:#fff;" class="usr-name"><%#: Eval("FullName") %></span>
                                </div>
                            </td>
                            <td class="usr-email" style="color:#00d2ff; font-weight:700;"><%#: Eval("Email") %></td>
                            <td><span class="badge-role"><%#: Eval("RoleName") %></span></td>
                            <td class="usr-dept"><%#: Eval("Department") %></td>
                            <td>
                                <%# (bool)Eval("IsActive")
                                    ? "<span class='badge-status-active'>• Active</span>"
                                    : "<span class='badge-status-suspended'>• Suspended</span>" %>
                            </td>
                            <td style="color:#64748b;"><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("yyyy-MM-dd") %></td>
                            <td style="text-align:right; display:flex; gap:6px; justify-content:flex-end;">
                                <button type="button" class="btn-outline"
                                    onclick='<%# string.Format("openUserModal({0}, {1}, {2}, {3}, {4})",
                                        Eval("UserID"),
                                        Newtonsoft.Json.JsonConvert.SerializeObject(Eval("FullName")),
                                        Newtonsoft.Json.JsonConvert.SerializeObject(Eval("Email")),
                                        Newtonsoft.Json.JsonConvert.SerializeObject(Eval("RoleID").ToString()),
                                        Newtonsoft.Json.JsonConvert.SerializeObject(Eval("Department"))) %>'>Edit</button>
                                <asp:Button ID="btnToggle" runat="server" CommandName="ToggleActive" CommandArgument='<%# Eval("UserID") + "|" + Eval("IsActive") %>'
                                    Text='<%# (bool)Eval("IsActive") ? "Deactivate" : "Activate" %>'
                                    CssClass='<%# (bool)Eval("IsActive") ? "btn-danger-sm" : "btn-success-sm" %>'
                                    CausesValidation="false" />
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <div style="display:flex; justify-content:space-between; align-items:center; margin-top:16px; font-size:0.72rem; color:#64748b;">
            <div id="lblEntryCount">Total Personnel: <%: TotalUsersCount %></div>
        </div>
    </div>

    <div id="modalUser" class="modal-overlay">
        <div class="modal-box">
            <div id="modalUserTitle" style="font-size:1rem; font-weight:800; color:#fff; margin-bottom:16px;">👤 Add Personnel User</div>
            <asp:HiddenField ID="hfEditUserId" runat="server" Value="0" />

            <label class="modal-label">Full Name</label>
            <asp:TextBox ID="txtModalFullName" runat="server" CssClass="modal-input" placeholder="e.g. Rohan Siddhpura" />

            <label class="modal-label">Email Address</label>
            <asp:TextBox ID="txtModalEmail" runat="server" TextMode="Email" CssClass="modal-input" placeholder="e.g. rohan@netra.gov" />

            <label class="modal-label">Role</label>
            <asp:DropDownList ID="ddlModalRole" runat="server" CssClass="modal-input"></asp:DropDownList>

            <label class="modal-label">Department</label>
            <asp:TextBox ID="txtModalDepartment" runat="server" CssClass="modal-input" placeholder="e.g. Crime Intelligence Unit" />

            <label class="modal-label">Password (Required for new user; leave blank when editing to keep existing)</label>
            <asp:TextBox ID="txtModalPassword" runat="server" TextMode="Password" CssClass="modal-input" placeholder="Minimum 6 characters" />

            <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:10px;">
                <button type="button" class="btn-outline" onclick="closeUserModal()">Cancel</button>
                <asp:Button ID="btnSaveUser" runat="server" Text="Save User" CssClass="btn-cyan" OnClick="btnSaveUser_Click" CausesValidation="false" />
            </div>
        </div>
    </div>

    <script>
        function openUserModal(id, name, email, roleId, dept) {
            document.getElementById('<%= hfEditUserId.ClientID %>').value = id;
            document.getElementById('<%= txtModalFullName.ClientID %>').value = name || '';
            document.getElementById('<%= txtModalEmail.ClientID %>').value = email || '';
            document.getElementById('<%= ddlModalRole.ClientID %>').value = roleId || '2';
            document.getElementById('<%= txtModalDepartment.ClientID %>').value = dept || 'Crime Intelligence Unit';
            document.getElementById('<%= txtModalPassword.ClientID %>').value = '';
            document.getElementById('modalUserTitle').innerText = id > 0 ? '✏️ Edit Personnel User' : '👤 Add Personnel User';
            document.getElementById('modalUser').style.display = 'flex';
        }
        function closeUserModal() {
            document.getElementById('modalUser').style.display = 'none';
        }
        function filterUserList() {
            var q = document.getElementById('txtSearchUser').value.toLowerCase();
            var r = document.getElementById('ddlRoleFilter').value;
            var s = document.getElementById('ddlStatusFilter').value;
            var rows = document.querySelectorAll('.user-row');
            var count = 0;
            rows.forEach(function (row) {
                var text = row.innerText.toLowerCase();
                var role = row.getAttribute('data-role');
                var status = row.getAttribute('data-status');
                var show = text.indexOf(q) !== -1 && (r === 'ALL' || role === r) && (s === 'ALL' || status === s);
                row.style.display = show ? '' : 'none';
                if (show) count++;
            });
            document.getElementById('lblEntryCount').innerText = 'Showing ' + count + ' personnel record(s)';
        }
    </script>
</asp:Content>
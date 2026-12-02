<%@ Page Title="Intelligence Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="Netra.Default" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
    <style>
        .page-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 22px; }
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; }
        .page-sub-text { font-size: 0.78rem; color: #64748b; margin-top: 4px; }
        .btn-export-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; display: inline-flex; align-items: center; gap: 6px; }
        .metrics-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 22px; }
        .metric-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; }
        .metric-top-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px; }
        .metric-title { font-size: 0.68rem; font-weight: 800; color: #64748b; letter-spacing: 0.8px; }
        .metric-value { font-size: 1.8rem; font-weight: 800; color: #ffffff; margin-bottom: 6px; }
        .metric-sub { font-size: 0.72rem; color: #10b981; font-weight: 600; }
        .charts-main-grid { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; margin-bottom: 20px; }
        .glass-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; margin-bottom: 18px; }
        .card-header-row { display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px; }
        .card-title { font-size: 0.9rem; font-weight: 700; color: #ffffff; }
        .link-view-all { font-size: 0.75rem; color: #00d2ff; text-decoration: none; font-weight: 700; }
        .risk-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #162234; font-size: 0.78rem; color: #cbd5e1; }
        .risk-score-high { color: #f87171; font-weight: 800; }
        .alert-item { padding: 10px; background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; margin-bottom: 8px; }
        .alert-item-title { font-size: 0.78rem; font-weight: 800; color: #ffffff; margin-bottom: 4px; }
        .alert-item-sub { font-size: 0.68rem; color: #64748b; display: flex; justify-content: space-between; }
        .charts-sub-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        @media (max-width: 900px) { .metrics-grid, .charts-main-grid, .charts-sub-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-row">
        <div>
            <div class="page-title">Intelligence Dashboard</div>
            <div class="page-sub-text">Real-time SQL Server threat assessment and case analytics overview.</div>
        </div>
        <a href="Reports.aspx" class="btn-export-cyan" style="text-decoration:none;">
            <span>📥</span> Generate Report
        </a>
    </div>

    <div class="metrics-grid">
        <div class="metric-card">
            <div class="metric-top-row">
                <span class="metric-title">TOTAL CASES</span>
                <span>📁</span>
            </div>
            <div class="metric-value"><%: TotalCases %></div>
            <div class="metric-sub">Closed: <%: ClosedCases %> | Persons: <%: TotalPersons %></div>
        </div>

        <div class="metric-card">
            <div class="metric-top-row">
                <span class="metric-title">OPEN / ACTIVE CASES</span>
                <span>⚡</span>
            </div>
            <div class="metric-value"><%: OpenCases %></div>
            <div class="metric-sub">Active investigations in NetraDB</div>
        </div>

        <div class="metric-card">
            <div class="metric-top-row">
                <span class="metric-title">CRITICAL / HIGH CASES</span>
                <span>⚠️</span>
            </div>
            <div class="metric-value"><%: HighSeverityCases %></div>
            <div class="metric-sub" style="color:#f87171;">Priority attention required</div>
        </div>

        <div class="metric-card">
            <div class="metric-top-row">
                <span class="metric-title">UNREAD ALERTS</span>
                <span>📢</span>
            </div>
            <div class="metric-value"><%: ActiveAlerts %></div>
            <div class="metric-sub" style="color:#facc15;"><a href="Alerts.aspx" style="color:#facc15;text-decoration:none;">Review active alerts →</a></div>
        </div>
    </div>

    <div class="charts-main-grid">
        <div class="glass-card">
            <div class="card-header-row">
                <div class="card-title">📈 Monthly Crime Incident Trend (Last 6 Months)</div>
                <a href="RegisterCase.aspx" class="link-view-all">+ Register Case</a>
            </div>
            <div style="height: 290px;">
                <canvas id="trendChart"></canvas>
            </div>
        </div>

        <div>
            <div class="glass-card">
                <div class="card-header-row">
                    <div class="card-title">🛡️ District Case Volume</div>
                    <span style="font-size:0.68rem; color:#64748b;">Cases</span>
                </div>
                <asp:Repeater ID="rptDistricts" runat="server">
                    <ItemTemplate>
                        <div class="risk-row">
                            <span>📍 <%#: Eval("Key") %></span>
                            <span class="risk-score-high"><%#: Eval("Value") %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="glass-card">
                <div class="card-header-row">
                    <div class="card-title">🔔 Recent Alerts</div>
                    <a href="Alerts.aspx" class="link-view-all">View All</a>
                </div>
                <asp:Repeater ID="rptRecentAlerts" runat="server">
                    <ItemTemplate>
                        <div class="alert-item">
                            <div class="alert-item-title"><%#: Eval("Title") %></div>
                            <div class="alert-item-sub">
                                <span><%#: Eval("Sector") %> [<%#: Eval("Severity") %>]</span>
                                <span><%# Convert.ToDateTime(Eval("CreatedAt")).ToString("MMM dd HH:mm") %></span>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>

    <div class="charts-sub-grid">
        <div class="glass-card">
            <div class="card-title" style="margin-bottom:14px;">📊 Distribution by Crime Type</div>
            <div style="height: 220px;">
                <canvas id="typeChart"></canvas>
            </div>
        </div>

        <div class="glass-card">
            <div class="card-title" style="margin-bottom:14px;">🏛️ District Comparison</div>
            <div style="height: 220px;">
                <canvas id="districtChart"></canvas>
            </div>
        </div>
    </div>

    <script>
        window.addEventListener('DOMContentLoaded', function () {
            var trendLabels = <%= TrendLabelsJson %>;
            var trendValues = <%= TrendValuesJson %>;
            var typeLabels = <%= TypeLabelsJson %>;
            var typeValues = <%= TypeValuesJson %>;
            var distLabels = <%= DistrictLabelsJson %>;
            var distValues = <%= DistrictValuesJson %>;

            new Chart(document.getElementById('trendChart').getContext('2d'), {
                type: 'line',
                data: {
                    labels: trendLabels,
                    datasets: [{
                        label: 'Incidents',
                        data: trendValues,
                        borderColor: '#00d2ff',
                        backgroundColor: 'rgba(0, 210, 255, 0.12)',
                        borderWidth: 3,
                        tension: 0.35,
                        fill: true
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } },
                    scales: {
                        x: { grid: { color: '#1a2536' }, ticks: { color: '#64748b' } },
                        y: { beginAtZero: true, grid: { color: '#1a2536' }, ticks: { color: '#64748b', precision: 0 } }
                    }
                }
            });

            new Chart(document.getElementById('typeChart').getContext('2d'), {
                type: 'doughnut',
                data: {
                    labels: typeLabels,
                    datasets: [{
                        data: typeValues,
                        backgroundColor: ['#00d2ff', '#3b82f6', '#facc15', '#ef4444', '#10b981', '#a855f7'],
                        borderWidth: 0
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { position: 'right', labels: { color: '#cbd5e1' } } }
                }
            });

            new Chart(document.getElementById('districtChart').getContext('2d'), {
                type: 'bar',
                data: {
                    labels: distLabels,
                    datasets: [{
                        data: distValues,
                        backgroundColor: '#00d2ff',
                        borderRadius: 4
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: { legend: { display: false } },
                    scales: {
                        x: { grid: { display: false }, ticks: { color: '#64748b' } },
                        y: { beginAtZero: true, grid: { color: '#1a2536' }, ticks: { color: '#64748b', precision: 0 } }
                    }
                }
            });
        });
    </script>
</asp:Content>
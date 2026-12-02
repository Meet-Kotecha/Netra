<%@ Page Title="Crime Analytics" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Analytics.aspx.cs" Inherits="Netra.Analytics" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
    <style>
        .page-header-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; margin-bottom: 18px; }
        .filter-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 16px; margin-bottom: 20px; display: grid; grid-template-columns: repeat(5, 1fr); gap: 12px; align-items: end; }
        .filter-label { display: block; font-size: 0.65rem; font-weight: 800; color: #64748b; margin-bottom: 5px; }
        .filter-control { width: 100%; background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 8px 10px; color: #f8fafc; font-size: 0.78rem; outline: none; }
        .btn-apply-filter { background-color: #00d2ff; color: #070d18; border: none; padding: 9px 18px; border-radius: 6px; font-size: 0.8rem; font-weight: 800; cursor: pointer; width: 100%; }
        .metrics-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 18px; margin-bottom: 20px; }
        .metric-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; }
        .metric-title { font-size: 0.68rem; font-weight: 800; color: #64748b; margin-bottom: 8px; }
        .metric-value { font-size: 1.6rem; font-weight: 800; color: #ffffff; }
        .metric-subtext { font-size: 0.72rem; color: #94a3b8; margin-top: 4px; }
        .analytics-main-grid { display: grid; grid-template-columns: 2fr 1fr; gap: 20px; margin-bottom: 20px; }
        .glass-card, .ai-card { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; }
        .card-header-title { font-size: 0.92rem; font-weight: 700; color: #ffffff; margin-bottom: 14px; }
        .ai-insight-item { background-color: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 12px; margin-bottom: 10px; }
        .ai-item-tag { font-size: 0.65rem; font-weight: 800; margin-bottom: 4px; }
        .ai-item-text { font-size: 0.76rem; color: #cbd5e1; line-height: 1.45; }
        .charts-sub-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        @media (max-width: 900px) { .filter-panel, .metrics-grid, .analytics-main-grid, .charts-sub-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-header-title">Crime Analytics</div>

    <div class="filter-panel">
        <div>
            <label class="filter-label">DATE RANGE</label>
            <asp:DropDownList ID="ddlDateRange" runat="server" CssClass="filter-control">
                <asp:ListItem Value="all" Text="All Time" Selected="True" />
                <asp:ListItem Value="7" Text="Last 7 Days" />
                <asp:ListItem Value="30" Text="Last 30 Days" />
                <asp:ListItem Value="90" Text="Last 90 Days" />
            </asp:DropDownList>
        </div>
        <div>
            <label class="filter-label">DISTRICT</label>
            <asp:DropDownList ID="ddlDistrict" runat="server" CssClass="filter-control"></asp:DropDownList>
        </div>
        <div>
            <label class="filter-label">CRIME CATEGORY</label>
            <asp:DropDownList ID="ddlCategory" runat="server" CssClass="filter-control"></asp:DropDownList>
        </div>
        <div>
            <label class="filter-label">SEVERITY LEVEL</label>
            <asp:DropDownList ID="ddlSeverity" runat="server" CssClass="filter-control">
                <asp:ListItem Value="All" Text="All Severities" />
                <asp:ListItem Value="Critical" Text="Critical" />
                <asp:ListItem Value="High" Text="High" />
                <asp:ListItem Value="Medium" Text="Medium" />
                <asp:ListItem Value="Low" Text="Low" />
            </asp:DropDownList>
        </div>
        <div>
            <asp:Button ID="btnApply" runat="server" Text="⚡ Apply Filters" CssClass="btn-apply-filter" OnClick="btnApply_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="metrics-grid">
        <div class="metric-card">
            <div class="metric-title">MATCHING CASES</div>
            <div class="metric-value"><%: FilteredCount %></div>
            <div class="metric-subtext">Filtered from NetraDB</div>
        </div>
        <div class="metric-card">
            <div class="metric-title">AVG CASES / DAY</div>
            <div class="metric-value"><%: AvgPerDay %></div>
            <div class="metric-subtext">Over selected window</div>
        </div>
        <div class="metric-card">
            <div class="metric-title">MOST COMMON CRIME</div>
            <div style="font-size: 1.15rem; font-weight: 800; color: #fff;"><%: TopCrimeType %></div>
            <div class="metric-subtext"><%: TopCrimeShare %></div>
        </div>
        <div class="metric-card">
            <div class="metric-title">HIGHEST CRIME DISTRICT</div>
            <div style="font-size: 1.15rem; font-weight: 800; color: #fff;"><%: TopDistrict %></div>
            <div class="metric-subtext" style="color:#f87171;">⚠️ Primary operational focus</div>
        </div>
    </div>

    <div class="analytics-main-grid">
        <div class="glass-card">
            <div class="card-header-title">📈 Incident Timeline</div>
            <div style="height: 270px;">
                <canvas id="chartTrend"></canvas>
            </div>
        </div>

        <div class="ai-card">
            <div class="card-header-title">📍 Live Database Insights</div>
            <div class="ai-insight-item">
                <div class="ai-item-tag" style="color:#f87171;">⚡ SEVERITY CONCENTRATION</div>
                <div class="ai-item-text"><%: InsightSeverity %></div>
            </div>
            <div class="ai-insight-item">
                <div class="ai-item-tag" style="color:#38bdf8;">⚙️ CATEGORY TREND</div>
                <div class="ai-item-text"><%: InsightCategory %></div>
            </div>
            <div class="ai-insight-item">
                <div class="ai-item-tag" style="color:#facc15;">👁️ DISTRICT HOTSPOT</div>
                <div class="ai-item-text"><%: InsightDistrict %></div>
            </div>
        </div>
    </div>

    <div class="charts-sub-grid">
        <div class="glass-card">
            <div class="card-header-title">📊 Crime Type Distribution</div>
            <div style="height: 220px;">
                <canvas id="chartDistribution"></canvas>
            </div>
        </div>
        <div class="glass-card">
            <div class="card-header-title">🏛️ Severity Breakdown</div>
            <div style="height: 220px;">
                <canvas id="chartSeverity"></canvas>
            </div>
        </div>
    </div>

    <script>
        window.addEventListener('DOMContentLoaded', function () {
            new Chart(document.getElementById('chartTrend').getContext('2d'), {
                type: 'line',
                data: {
                    labels: <%= TrendLabelsJson %>,
                    datasets: [{
                        label: 'Cases',
                        data: <%= TrendValuesJson %>,
                        borderColor: '#00d2ff',
                        backgroundColor: 'rgba(0, 210, 255, 0.12)',
                        borderWidth: 3,
                        tension: 0.35,
                        fill: true
                    }]
                },
                options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { color: '#162234' }, ticks: { color: '#64748b' } }, y: { beginAtZero: true, grid: { color: '#162234' }, ticks: { color: '#64748b', precision: 0 } } } }
            });

            new Chart(document.getElementById('chartDistribution').getContext('2d'), {
                type: 'doughnut',
                data: {
                    labels: <%= CategoryLabelsJson %>,
                    datasets: [{ data: <%= CategoryValuesJson %>, backgroundColor: ['#00d2ff', '#3b82f6', '#ef4444', '#facc15', '#10b981', '#a855f7'], borderWidth: 0 }]
                },
                options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'right', labels: { color: '#cbd5e1' } } } }
            });

            new Chart(document.getElementById('chartSeverity').getContext('2d'), {
                type: 'bar',
                data: {
                    labels: <%= SeverityLabelsJson %>,
                    datasets: [{ data: <%= SeverityValuesJson %>, backgroundColor: ['#ef4444', '#f97316', '#facc15', '#38bdf8'], borderRadius: 4 }]
                },
                options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { display: false }, ticks: { color: '#64748b' } }, y: { beginAtZero: true, grid: { color: '#162234' }, ticks: { color: '#64748b', precision: 0 } } } }
            });
        });
    </script>
</asp:Content>
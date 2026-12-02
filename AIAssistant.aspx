<%@ Page Title="AI Intelligence Assistant" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="AIAssistant.aspx.cs" Inherits="Netra.AIAssistant" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .ai-layout { display: grid; grid-template-columns: 280px 1fr; gap: 18px; min-height: 76vh; }
        .glass-panel { background: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 18px; display: flex; flex-direction: column; }
        .prompt-chip { background: #070d18; border: 1px solid #1e293b; color: #cbd5e1; padding: 9px 12px; border-radius: 6px; font-size: 0.76rem; cursor: pointer; text-align: left; margin-bottom: 8px; width: 100%; }
        .prompt-chip:hover { border-color: #00d2ff; color: #00d2ff; }
        .chat-stream { flex: 1; overflow-y: auto; max-height: 56vh; padding-right: 6px; margin-bottom: 14px; }
        .msg-ai { background: #070d18; border: 1px solid #1e293b; border-left: 3px solid #00d2ff; border-radius: 8px; padding: 12px 14px; margin-bottom: 12px; font-size: 0.82rem; color: #e2e8f0; white-space: pre-wrap; line-height: 1.5; }
        .msg-user { background: #12283e; border: 1px solid rgba(0,210,255,0.35); border-radius: 8px; padding: 10px 14px; margin-bottom: 12px; font-size: 0.82rem; color: #ffffff; align-self: flex-end; }
        .chat-input-row { display: flex; gap: 10px; }
        .chat-textarea { flex: 1; background: #070d18; border: 1px solid #1e293b; border-radius: 6px; padding: 10px 12px; color: #f8fafc; font-size: 0.82rem; resize: none; height: 52px; outline: none; }
        .btn-send { background: #00d2ff; color: #070d18; border: none; padding: 0 22px; border-radius: 6px; font-weight: 800; font-size: 0.82rem; cursor: pointer; }
        @media (max-width: 900px) { .ai-layout { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px;">
        <div style="font-size:1.4rem; font-weight:800; color:#fff;">🤖 NETRA Neural AI Assistant</div>
        <span id="lblAiMode" style="font-size:0.72rem; color:#00d2ff; font-weight:700;">Connected to Live NetraDB Context</span>
    </div>

    <div class="ai-layout">
        <div class="glass-panel">
            <div style="font-size:0.72rem; font-weight:800; color:#64748b; text-transform:uppercase; margin-bottom:10px;">Quick Intelligence Prompts</div>
            <button type="button" class="prompt-chip" onclick="askPreset('Summarize all Critical and High severity crime cases currently in NetraDB.')">⚡ Summarize High/Critical Cases</button>
            <button type="button" class="prompt-chip" onclick="askPreset('List active unread security alerts and affected sectors.')">🔔 Review Unread Alerts</button>
            <button type="button" class="prompt-chip" onclick="askPreset('Cybercrime')">💻 Search Cybercrime Cases</button>
            <button type="button" class="prompt-chip" onclick="askPreset('Keval')">👤 Lookup Person: Keval</button>

            <div style="margin-top:auto; padding-top:14px; border-top:1px solid #1e293b; font-size:0.74rem; color:#94a3b8;">
                <div>Live Cases: <strong style="color:#fff;"><%: TotalCases %></strong></div>
                <div>Unread Alerts: <strong style="color:#f87171;"><%: ActiveAlerts %></strong></div>
                <div>Tracked Persons: <strong style="color:#00d2ff;"><%: TotalPersons %></strong></div>
            </div>
        </div>

        <div class="glass-panel">
            <div id="chatStream" class="chat-stream">
                <div class="msg-ai">NETRA Neural Intelligence Assistant online. Live SQL Server telemetry (<%: TotalCases %> cases, <%: TotalPersons %> persons, <%: ActiveAlerts %> unread alerts) is loaded. Ask about any case, suspect, crime type, or operational summary.</div>
            </div>

            <div class="chat-input-row">
                <textarea id="txtPrompt" class="chat-textarea" placeholder="Ask NETRA about crime cases, suspects, alerts, or trends..." onkeydown="if(event.key==='Enter' && !event.shiftKey){event.preventDefault();sendPrompt();}"></textarea>
                <button type="button" class="btn-send" onclick="sendPrompt()">Send ➔</button>
            </div>
        </div>
    </div>

    <script>
        function askPreset(text) {
            document.getElementById('txtPrompt').value = text;
            sendPrompt();
        }

        function sendPrompt() {
            var input = document.getElementById('txtPrompt');
            var text = input.value.trim();
            if (!text) return;
            input.value = '';

            var stream = document.getElementById('chatStream');
            var userDiv = document.createElement('div');
            userDiv.className = 'msg-user';
            userDiv.textContent = text;
            stream.appendChild(userDiv);

            var aiDiv = document.createElement('div');
            aiDiv.className = 'msg-ai';
            aiDiv.textContent = 'Querying NetraDB intelligence context...';
            stream.appendChild(aiDiv);
            stream.scrollTop = stream.scrollHeight;

            fetch('AIAssistantHandler.ashx', {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ prompt: text })
            })
            .then(function (r) { return r.json(); })
            .then(function (data) {
                aiDiv.textContent = data.reply || data.error || 'No response received.';
                if (data.mode) document.getElementById('lblAiMode').textContent = data.mode;
                stream.scrollTop = stream.scrollHeight;
            })
            .catch(function (err) {
                aiDiv.textContent = 'Error contacting AIAssistantHandler: ' + err;
            });
        }
    </script>
</asp:Content>
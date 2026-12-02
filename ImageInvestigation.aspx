<%@ Page Title="Image Investigation" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ImageInvestigation.aspx.cs" Inherits="Netra.ImageInvestigation" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
    <style>
        .page-title { font-size: 1.4rem; font-weight: 800; color: #ffffff; margin-bottom: 6px; }
        .img-grid { display: grid; grid-template-columns: 1fr 1.2fr; gap: 20px; }
        .glass-panel { background-color: #0b1320; border: 1px solid #1e293b; border-radius: 8px; padding: 20px; margin-bottom: 20px; }
        .form-input, .form-select { width: 100%; background: #070d18; border: 1px solid #1e293b; color: #f8fafc; padding: 9px 12px; border-radius: 6px; font-size: 0.8rem; margin-bottom: 12px; }
        .btn-cyan { background-color: #00d2ff; color: #070d18; border: none; padding: 10px 20px; border-radius: 6px; font-size: 0.82rem; font-weight: 800; cursor: pointer; width: 100%; }
        .meta-row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #162234; font-size: 0.8rem; color: #cbd5e1; }
        .meta-key { color: #64748b; font-weight: 700; }
        @media (max-width: 900px) { .img-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-title">Forensic Image Investigation &amp; EXIF Analyzer</div>
    <div style="font-size:0.78rem; color:#64748b; margin-bottom:18px;">Upload evidentiary imagery to extract dimensions, SHA-256 hash, EXIF camera/timestamp/GPS metadata, and attach forensic findings to a case.</div>

    <asp:Label ID="lblStatus" runat="server" Visible="false" style="display:block; margin-bottom:16px; padding:10px 14px; border-radius:6px; background:rgba(16,185,129,0.12); border:1px solid rgba(16,185,129,0.35); color:#34d399; font-size:0.8rem; font-weight:600;"></asp:Label>

    <div class="img-grid">
        <div class="glass-panel">
            <div style="font-size:0.92rem; font-weight:800; color:#fff; margin-bottom:14px;">📤 Upload Evidentiary Image</div>

            <label style="font-size:0.68rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:4px;">IMAGE FILE (.JPG, .JPEG, .PNG, .BMP, .GIF)</label>
            <asp:FileUpload ID="fuImage" runat="server" CssClass="form-input" />

            <label style="font-size:0.68rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:4px;">LINK TO CRIME CASE</label>
            <asp:DropDownList ID="ddlCaseLink" runat="server" CssClass="form-select"></asp:DropDownList>

            <label style="font-size:0.68rem; font-weight:800; color:#94a3b8; display:block; margin-bottom:4px;">FORENSIC ANALYST NOTES</label>
            <asp:TextBox ID="txtForensicNotes" runat="server" TextMode="MultiLine" Rows="3" CssClass="form-input" Placeholder="Enter visual identification or scene observations..." />

            <asp:Button ID="btnAnalyzeImage" runat="server" Text="🔍 Analyze Image &amp; Save to Case" CssClass="btn-cyan" OnClick="btnAnalyzeImage_Click" CausesValidation="false" />
        </div>

        <div class="glass-panel">
            <div style="font-size:0.92rem; font-weight:800; color:#fff; margin-bottom:14px;">🧬 Extracted Forensic Metadata</div>
            <asp:Panel ID="pnlResults" runat="server" Visible="false">
                <asp:Image ID="imgPreview" runat="server" style="max-width:100%; max-height:240px; border-radius:6px; border:1px solid #00d2ff; margin-bottom:14px; display:block;" />
                <div class="meta-row"><span class="meta-key">File Name</span><span><asp:Label ID="lblFileName" runat="server" /></span></div>
                <div class="meta-row"><span class="meta-key">File Size</span><span><asp:Label ID="lblFileSize" runat="server" /></span></div>
                <div class="meta-row"><span class="meta-key">Dimensions / Format</span><span><asp:Label ID="lblDimensions" runat="server" /></span></div>
                <div class="meta-row"><span class="meta-key">SHA-256 Digest</span><span style="font-family:monospace; font-size:0.7rem;"><asp:Label ID="lblSha256" runat="server" /></span></div>
                <div class="meta-row"><span class="meta-key">EXIF Camera Make / Model</span><span><asp:Label ID="lblCamera" runat="server" /></span></div>
                <div class="meta-row"><span class="meta-key">EXIF Capture Timestamp</span><span><asp:Label ID="lblExifTime" runat="server" /></span></div>
                <div class="meta-row" style="border:none;"><span class="meta-key">EXIF GPS Coordinates</span><span><asp:Label ID="lblExifGps" runat="server" /></span></div>
            </asp:Panel>
            <asp:Panel ID="pnlPlaceholder" runat="server">
                <div style="padding:40px 20px; text-align:center; color:#64748b; font-size:0.82rem;">
                    Upload an image on the left to inspect dimensions, cryptographic SHA-256 hash, and embedded EXIF headers.
                </div>
            </asp:Panel>
        </div>
    </div>
</asp:Content>
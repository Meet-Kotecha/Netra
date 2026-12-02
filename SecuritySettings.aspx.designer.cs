namespace Netra
{
    public partial class SecuritySettings
    {
        protected global::System.Web.UI.WebControls.Label lblSecurityStatus;
        protected global::System.Web.UI.WebControls.TextBox txtCurrentPassword;
        protected global::System.Web.UI.WebControls.TextBox txtNewPassword;
        protected global::System.Web.UI.WebControls.TextBox txtConfirmPassword;
        protected global::System.Web.UI.WebControls.Button btnChangePassword;
        protected global::System.Web.UI.WebControls.CheckBox chkTwoFactor;
        protected global::System.Web.UI.WebControls.DropDownList ddlTwoFactorMethod;
        protected global::System.Web.UI.WebControls.Button btnSave2FA;
        protected global::System.Web.UI.WebControls.Button btnRevokeOthers;
        protected global::System.Web.UI.WebControls.Repeater rptSessions;
    }
}

using System;
using System.Configuration;
using System.Data.SqlClient;

namespace Netra.DAL
{
    public static class DbConnectionFactory
    {
        public static SqlConnection CreateOpenConnection()
        {
            var connSetting = ConfigurationManager.ConnectionStrings["NetraDB"];
            if (connSetting == null || string.IsNullOrWhiteSpace(connSetting.ConnectionString))
            {
                throw new InvalidOperationException("Connection string 'NetraDB' is not configured in Web.config.");
            }

            var connection = new SqlConnection(connSetting.ConnectionString);
            connection.Open();
            return connection;
        }
    }
}

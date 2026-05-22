using System;
using System.Configuration;

namespace Vocademy_WAPP_Assignment.Helpers
{
    public static class SafeActions
    {
        public static string safeValue(object value)
        {
            return value == null || value == DBNull.Value
                ? "-"
                : value.ToString();
        }

        public static string safeDate(object value)
        {
            return value == null || value == DBNull.Value
                ? "-"
                : Convert.ToDateTime(value)
                    .ToString("dd MMM yyyy");
        }


    public static string safeDateTime(object value)
        {
            return value == null || value == DBNull.Value
                ? "-"
                : Convert.ToDateTime(value)
                    .ToString("dd MMM yyyy hh:mm tt");
        }
    }
}
using Microsoft.Owin;
using Owin;

[assembly: OwinStartup(typeof(Vocademy___WAPP_Assignment.Startup))]

namespace Vocademy___WAPP_Assignment
{
    public class Startup
    {
        public void Configuration(IAppBuilder app)
        {
            app.MapSignalR();
        }
    }
}
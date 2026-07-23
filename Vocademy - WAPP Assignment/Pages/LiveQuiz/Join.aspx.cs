using Microsoft.AspNet.SignalR;
using Microsoft.AspNet.SignalR.Infrastructure;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using Vocademy___WAPP_Assignment.SignalR.Lobby;

namespace Vocademy___WAPP_Assignment.Pages.LiveQuiz
{
    public partial class Join : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Pages/Auth/Login.aspx");
                return;
            }
        }
        protected void btnJoin_Click(object sender, EventArgs e)
        {
            int userId = Convert.ToInt32(Session["UserId"]);
            string roomCode = txtRoomCode.Text.Trim();

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                SqlCommand roomCmd = new SqlCommand(@"
                    SELECT RoomId
                    FROM QuizRooms
                    WHERE RoomCode = @RoomCode
                ", connection);       

                roomCmd.Parameters.AddWithValue("@RoomCode", roomCode);

                object roomObj = roomCmd.ExecuteScalar();

                if (roomObj == null)
                {
                    return;
                }

                Guid roomId = (Guid)roomObj;

                SqlCommand countCmd = new SqlCommand(@"
                    SELECT COUNT(*)
                    FROM RoomParticipants
                    WHERE RoomId = @RoomId
                ", connection);

                countCmd.Parameters.AddWithValue("@RoomId", roomId);

                int count = (int)countCmd.ExecuteScalar();

                if (count >= 10)
                {
                    return;
                }

                SqlCommand joinCmd = new SqlCommand(@"
                    IF NOT EXISTS
                    (
                        SELECT *
                        FROM RoomParticipants
                        WHERE RoomId = @RoomId
                        AND UserId = @UserId
                    )
                    INSERT INTO RoomParticipants
                    (
                        RoomId,
                        UserId
                    )
                    VALUES
                    (
                        @RoomId,
                        @UserId
                    )
                ", connection);

                joinCmd.Parameters.AddWithValue("@RoomId", roomId);
                joinCmd.Parameters.AddWithValue("@UserId",userId);

                joinCmd.ExecuteNonQuery();

                string username = "";

                SqlCommand userCmd = new SqlCommand(
                    "SELECT Username FROM Users WHERE UserId=@UserId",
                    connection
                );

                userCmd.Parameters.AddWithValue("@UserId", userId);
                username = userCmd.ExecuteScalar()?.ToString();

                var hubContext = GlobalHost.ConnectionManager.GetHubContext<QuizHub>();

                hubContext.Clients.Group(roomCode).participantJoined(username);
            }

            Response.Redirect($"Waiting.aspx?roomCode={roomCode}");
        }
    }
}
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
    public partial class Room : System.Web.UI.Page
    {
        private readonly string DATABASE_KEY = ConfigurationManager.ConnectionStrings["DefaultConnection"].ConnectionString;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Pages/Auth/Login.aspx");
                return;
            }

            if (IsPostBack)
                return;

            bool roomExists =
                Request.QueryString["roomCode"] != null;

            panelSetup.Visible = !roomExists;
            panelLobby.Visible = roomExists;

            if (!roomExists)
                return;

            string roomCode =
                Request.QueryString["roomCode"];

            hiddenRoomCode.Value = roomCode;
            litRoomCode.Text = roomCode;

            LoadParticipants();
        }

        protected void btnStartQuiz_Click(object sender, EventArgs e)
        {
            string roomCode = Request.QueryString["roomCode"];

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                SqlCommand command =
                    new SqlCommand(@"
                        UPDATE QuizRooms
                        SET Status = 'ACTIVE'
                        WHERE RoomCode = @RoomCode
                    ", connection);

                command.Parameters.AddWithValue("@RoomCode", roomCode);

                command.ExecuteNonQuery();
            }

            var hubContext = GlobalHost.ConnectionManager.GetHubContext<QuizHub>();
            hubContext.Clients.Group(roomCode).quizStarted();

            Response.Redirect($"Live.aspx?roomCode={roomCode}");
        }

        private string GenerateRoomCode()
        {
            const string chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

            Random random = new Random();

            return new string(
                Enumerable.Range(0, 6)
                    .Select(x =>
                        chars[random.Next(chars.Length)])
                    .ToArray());
        }

        private void CreateRoom()
        {
            int quizId = Convert.ToInt32(Request.QueryString["quizId"]);
            int hostUserId = Session["UserId"] == null ? 1 : Convert.ToInt32(Session["UserId"]);
            string roomCode = GenerateRoomCode();
            Guid roomId = Guid.NewGuid();
            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                SqlCommand command =
                    new SqlCommand(@"
                        INSERT INTO QuizRooms
                        (
                            RoomId,
                            QuizId,
                            HostUserId,
                            RoomCode,
                            PointsPerQuestion,
                            QuestionTimerSeconds
                        )
                        VALUES
                        (
                            @RoomId,
                            @QuizId,
                            @HostUserId,
                            @RoomCode,
                            @Points,
                            @Timer
                        )"
                    , connection);

                command.Parameters.AddWithValue("@RoomId", roomId);
                command.Parameters.AddWithValue("@QuizId", quizId);
                command.Parameters.AddWithValue("@HostUserId", hostUserId);
                command.Parameters.AddWithValue("@RoomCode",roomCode);
                command.Parameters.AddWithValue("@Points", Convert.ToInt32(txtPoints.Text));
                command.Parameters.AddWithValue("@Timer", Convert.ToInt32(txtTimer.Text));

                command.ExecuteNonQuery();
            }

            Response.Redirect($"Room.aspx?roomCode={roomCode}");
        }

        private void LoadParticipants()
        {
            string roomCode = Request.QueryString["roomCode"];

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                SqlCommand command =
                    new SqlCommand(@"
            SELECT
                u.Username
            FROM RoomParticipants rp
            INNER JOIN Users u
                ON rp.UserId = u.UserId
            INNER JOIN QuizRooms qr
                ON rp.RoomId = qr.RoomId
            WHERE qr.RoomCode = @RoomCode
            ORDER BY rp.JoinedAt
        ", connection);

                command.Parameters.AddWithValue("@RoomCode", roomCode);

                SqlDataReader reader = command.ExecuteReader();

                string html = "";
                int count = 0;

                while (reader.Read())
                {
                    count++;
                    html += $@"
                <div class='
                        card
                        flex items-center gap-3
                        w-full
                        px-4 py-3
                        bg-gradient gradient-hover
                        text-left text-[var(--text)]
                        rounded-[var(--square)] border-[var(--border)]
                        transition-all duration-150
                    '>

                    <i data-lucide=""user-round""
                       class=""w-4 h-4 text-[var(--primary)]"">
                    </i>

                    <span>
                        {reader["Username"]}
                    </span>

                </div>";
                }

                participantList.InnerHtml = html;
                participantCount.InnerText = count.ToString();
            }
        }

        protected void btnCreateRoom_Click(object sender, EventArgs e)
        {
            CreateRoom();
        }
    }
}
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace Vocademy___WAPP_Assignment.Pages.LiveQuiz
{
    public partial class Waiting : System.Web.UI.Page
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
            {
                return;
            }

            string code = Request.QueryString["roomCode"];

            if (string.IsNullOrEmpty(code))
            {
                Response.Redirect("~/");
                return;
            }

            hiddenRoomCode.Value = code;
            litRoomCode.Text = code;

            LoadRoomDetails();
            LoadParticipants();
        }

        private void LoadParticipants()
        {
            string code = Request.QueryString["roomCode"];

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                SqlCommand command = new SqlCommand(@"
                    SELECT
                        Users.Username
                    FROM RoomParticipants
                    INNER JOIN Users
                    ON RoomParticipants.UserId = Users.UserId
                    INNER JOIN QuizRooms
                    ON RoomParticipants.RoomId = QuizRooms.RoomId
                    WHERE QuizRooms.RoomCode = @Code
                    ORDER BY RoomParticipants.JoinedAt
                ", connection);

                command.Parameters.AddWithValue("@Code", code);

                SqlDataReader reader = command.ExecuteReader();

                StringBuilder html = new StringBuilder();

                while (reader.Read())
                {
                    html.Append($@"
                        <div class='card 
                                flex items-center gap-3 
                                w-full
                                px-4 py-3
                                bg-gradient gradient-hover
                                text-left text-[var(--text)]
                                rounded-[var(--square)] border-[var(--border)]
                                transition-all duration-150""
                            '
                        >
                                {reader["Username"]}
                        </div>"
                    );
                }

                participantList.InnerHtml = html.ToString();
            }
        }

        private void LoadRoomDetails()
        {
            string code = Request.QueryString["roomCode"];

            using (SqlConnection connection = new SqlConnection(DATABASE_KEY))
            {
                connection.Open();

                SqlCommand command = new SqlCommand(@"
                    SELECT
                        Quizzes.Title,
                        Users.Username
                    FROM QuizRooms
                    INNER JOIN Quizzes
                    ON QuizRooms.QuizId = Quizzes.QuizId
                    INNER JOIN Users
                    ON QuizRooms.HostUserId = Users.UserId
                    WHERE QuizRooms.RoomCode = @Code
                ", connection);

                command.Parameters.AddWithValue("@Code", code);
                SqlDataReader reader = command.ExecuteReader();

                if (reader.Read())
                {
                    litQuizTitle.Text = reader["Title"].ToString();
                    litHostName.Text = reader["Username"].ToString();
                }
            }
        }
    }
}
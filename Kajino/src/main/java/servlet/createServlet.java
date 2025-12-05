package servlet;

import java.io.IOException;
import java.sql.SQLIntegrityConstraintViolationException;

import dao.UserDao;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.User;

@WebServlet("/createServlet")
public class createServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;
       
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/register.jsp" );
		dispatcher.forward(request, response);
	}

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		
		// デフォルトはログイン画面へ
		String forward = "/WEB-INF/jsp/index.jsp";
		
		String id = request.getParameter("id");
		String pass = request.getParameter("pass");
		
		User user = new User(id, pass);
		UserDao userdao = new UserDao();
		
		try {
			userdao.CreateData(user);
			
			// ★追加: 登録成功時のメッセージをセット
			request.setAttribute("successMsg", "登録が完了しました！ログインしてください。");
			
		} catch (SQLIntegrityConstraintViolationException e) {
			// エラー時は登録画面に戻す
			request.setAttribute("message", "このIDはすでに使われています。");
			forward = "/WEB-INF/jsp/register.jsp";
		}
		
		RequestDispatcher dispatcher = request.getRequestDispatcher(forward);
		dispatcher.forward(request, response);
	}
}
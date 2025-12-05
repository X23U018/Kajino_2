package servlet;

import java.io.IOException;

import dao.UserDao;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.LoginLogic;
import model.User;

@WebServlet("/loginServlet")
public class loginServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String forward = null;
		HttpSession session = request.getSession();

		if (session.getAttribute("loginUser") == null) {
			forward = "index.jsp";
		} else {
			forward = "loginResult.jsp";
		}
			System.out.println("get2");
		RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/" + forward);
		dispatcher.forward(request, response);
		
	}

	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		System.out.println("post2");
		request.setCharacterEncoding("UTF-8");
		
		String id = request.getParameter("user_id");
		String pass = request.getParameter("pass");

		UserDao dao=new UserDao();
		User user = dao.getUser(id, pass);
		
		LoginLogic loginLogic = new LoginLogic();

		boolean isLogin = loginLogic.execute(user);

		String forward = null;

		if (isLogin) {
			System.out.println(1);
			HttpSession session = request.getSession();

			session.setAttribute("loginUser", user);

			forward = "loginResult.jsp";
		} else {
			System.out.println(3);
			request.setAttribute("errorMsg"	, "入力に誤りがあります。");

			forward = "index.jsp";
		}
		RequestDispatcher dispatcher = request.getRequestDispatcher("/WEB-INF/jsp/" + forward);
		dispatcher.forward(request, response);
	}

}
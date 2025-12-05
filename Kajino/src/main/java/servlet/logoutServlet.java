package servlet;

import java.io.IOException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/logoutServlet")
public class logoutServlet extends HttpServlet {
	private static final long serialVersionUID = 1L;

	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		// 1. セッションを取得（なければnull）
		HttpSession session = request.getSession(false);
		
		if (session != null) {
			// 2. セッションを破棄する（ログアウト処理）
			session.invalidate();
		}

		// 3. ログインサーブレットへリダイレクト（これでログイン画面が表示される）
		response.sendRedirect("loginServlet");
	}
}
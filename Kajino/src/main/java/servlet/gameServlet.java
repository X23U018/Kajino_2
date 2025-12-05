package servlet;

import java.io.IOException;
import java.util.List;

import dao.UserDao;
import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import model.User;

@WebServlet("/gameServlet")
public class gameServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("loginUser");
        
        if (loginUser == null) {
            response.sendRedirect("loginServlet");
            return;
        }

        String action = request.getParameter("action");
        String forwardPath = "/WEB-INF/jsp/home.jsp"; // 基本はホーム

        if ("ranking".equals(action)) {
            // --- ランキング画面 ---
            UserDao dao = new UserDao();
            List<User> rankingList = dao.getTop10RankingByMoney();
            request.setAttribute("rankingList", rankingList);
            forwardPath = "/WEB-INF/jsp/ranking.jsp";
            
        } else if ("roulette".equals(action)) {
            // ★追加: ルーレット画面への移動
            forwardPath = "/WEB-INF/jsp/roulette.jsp";
        }else if ("slot".equals(action)) {
        	forwardPath = "/WEB-INF/jsp/slot.jsp";
        }

        RequestDispatcher dispatcher = request.getRequestDispatcher(forwardPath);
        dispatcher.forward(request, response);
    }


	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
		
	    request.setCharacterEncoding("UTF-8");
	    request.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession();
        User loginUser = (User) session.getAttribute("loginUser");
        
        String moneyStr = request.getParameter("money");
        
        if (loginUser != null && moneyStr != null) {
            try {
                // 所持金の更新処理
                int newMoney = Integer.parseInt(moneyStr);
                UserDao dao = new UserDao();
                loginUser.setMoney(newMoney);
                dao.changeData(loginUser);
                session.setAttribute("loginUser",loginUser);
            } catch (NumberFormatException e) {
                e.printStackTrace();
            }
        }
        
        // 保存後はホーム画面を表示 (doGetを呼ぶ)
        response.sendRedirect("gameServlet?action=home");	}
	}



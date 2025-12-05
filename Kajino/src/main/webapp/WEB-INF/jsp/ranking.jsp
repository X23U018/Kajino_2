<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, model.User" %>
<%
    // gameServletから送られてきたランキングデータを受け取る
    // (UserDaoでトップ10に絞る？)
    List<User> rankingList = (List<User>) request.getAttribute("rankingList");
%>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>玉ランキング - KAJINO</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" crossorigin="anonymous" />
    <style>
        body { font-family:'Inter',sans-serif; background: #072b16; color:#f3f3f3; padding:2rem; }
        .panel { background: rgba(0,0,0,0.45); border:1px solid #145c35; padding:1.25rem; border-radius:1rem; max-width:900px; margin:0 auto; }
        table { width:100%; border-collapse:collapse; }
        th { background:#145c35; color:#fff; padding:.75rem; text-align:left; }
        td { padding:.75rem; border-bottom:1px solid rgba(255,255,255,0.03); }
        .home-btn { background: linear-gradient(135deg,#d4a017,#b8860b); padding:.5rem 1rem; border-radius:.5rem; color:#000; font-weight:700; text-decoration:none; }
    </style>
</head>
<body>

<div class="panel">
    <div class="flex items-center justify-between mb-6">
        <h2 class="text-3xl font-bold text-yellow-300"><i class="fas fa-trophy"></i> 玉ランキング</h2>
        <a href="gameServlet" class="home-btn"><i class="fas fa-home mr-2"></i> ホームへ戻る</a>
    </div>

    <table>
        <thead>
            <tr><th>順位</th><th>ユーザー</th><th class="text-right">玉</th></tr>
        </thead>
        <tbody id="ranking-list">
            <% 
            // データが存在するかチェック
            if (rankingList != null && !rankingList.isEmpty()) {
                int rank = 1;
                // リストの中身をループして表示（最大10件）
                for (User u : rankingList) {
            %>
                <tr>
                    <td><%= rank %></td>
                    
                    <td><%= u.getUser_id() %></td>
                    
                    <td style="text-align:right;color:#ffd24d;font-weight:700">
                        <%= String.format("%,d", u.getMoney()) %>
                    </td>
                </tr>
            <% 
                    rank++;
                }
            } else {
            %>
                <tr>
                    <td colspan="3" class="text-center text-gray-400">データがありません</td>
                </tr>
            <% } %>
        </tbody>
    </table>
</div>

</body>
</html>
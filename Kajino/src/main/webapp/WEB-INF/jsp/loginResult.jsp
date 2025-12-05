<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
    User loginUser = (User) session.getAttribute("loginUser");
    // セッション切れ対策
    if (loginUser == null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>ログイン成功</title>
<style>
    body {
        font-family: "Arial", sans-serif;
        background-color: #0b4020; /* カジノグリーン */
        color: #fff;
        margin: 0;
        padding: 0;
        text-align: center;
    }
 
    .container {
        margin: 100px auto;
        max-width: 600px;
        background-color: rgba(0,0,0,0.8);
        border: 2px solid #ffd700;
        border-radius: 8px;
        padding: 40px;
        box-shadow: 0 0 20px rgba(255, 215, 0, 0.3);
    }
 
    h1 {
        color: #ffcc00;
        font-size: 28px;
        margin-bottom: 20px;
    }
 
    a {
        display: inline-block;
        text-decoration: none;
        background: linear-gradient(135deg, #d4a017, #b8860b);
        color: #000;
        padding: 15px 30px;
        border-radius: 5px;
        margin: 10px;
        font-size: 18px;
        font-weight: bold;
        transition: transform 0.2s ease;
    }
 
    a:hover {
        transform: scale(1.05);
        color: #fff;
    }
</style>
</head>
<body>
<div class="container">
    <h1>ログイン成功</h1>
    <p>ようこそ <%= loginUser.getUser_id() %> さん！</p>
    <br>
    <!-- ここを gameServlet に修正しました -->
    <a href="gameServlet?action=home">カジノへ入場する</a>
    <br><br>
    <a href="logoutServlet" style="background: #555; color: #ccc; font-size: 14px;">ログアウト</a>
</div>
</body>
</html>
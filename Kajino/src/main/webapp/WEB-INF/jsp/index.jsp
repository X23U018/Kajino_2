<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>ログイン - Kajino</title>
<style>
    body { font-family: Arial, Helvetica, sans-serif; background: radial-gradient(circle,#0b0b0b,#1b1b1b); color:#fff; }
    .container { max-width:420px; margin:60px auto; background:#111; padding:24px; border-radius:8px; box-shadow:0 4px 20px rgba(0,0,0,0.6); }
    h1 { text-align:center; color:#ffd700; margin-bottom:8px; }
    label { display:block; margin-top:12px; font-size:14px; }
    input[type=text], input[type=password] { width:100%; padding:10px; margin-top:6px; border-radius:4px; border:1px solid #333; background:#222; color:#fff; }
    button { width:100%; padding:10px; margin-top:18px; background:#e67e22; border:none; color:#fff; font-weight:bold; border-radius:4px; cursor:pointer; }
    .error { color:#ff6b6b; margin-top:12px;  }
    .links { margin-top:12px; text-align:center; }
    a { color:#ffd700; text-decoration:none; }
</style>
</head>
<body>
<div class="container">
    <h1>Kajino ログイン</h1>

    <form action="loginServlet" method="post">
        <label for="username">ユーザー名</label>
        <input id="username" name="user_id" type="text" required maxlength="50">

        <label for="pass">パスワード</label>
        <input id="pass" name="pass" type="password" required maxlength="50">

        <button type="submit">ログイン</button>
    </form>

    <div class="links">
        <p><a href="createServlet">新規登録</a></p>
    </div>
	
    <% if (request.getAttribute("errorMsg") != null) { %>
        <div class="error"><%= request.getAttribute("errorMsg") %></div>
    <% } %>
</div>

</body>
</html>
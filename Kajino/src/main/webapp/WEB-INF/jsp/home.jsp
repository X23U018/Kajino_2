<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // --- ログインチェック ---
    if(session.getAttribute("loginUser") == null) {
        response.sendRedirect("loginServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Kajino - Home</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css" />
    <style>
        /* デザイン設定 */
        body {
            font-family: 'Inter', sans-serif;
            background: #0b4020 url('https://upload.wikimedia.org/wikipedia/commons/0/07/Poker_table_texture.jpg');
            background-size: cover;
            color: #f3f3f3;
        }
        .felt-card {
            background: rgba(15, 60, 30, 0.8);
            border: 2px solid #1f7a3a;
            transition: 0.3s;
            overflow: hidden; /* アニメーションのはみ出し防止 */
        }
        .felt-card:hover {
            transform: translateY(-8px) scale(1.02);
            border-color: #ffd700;
            box-shadow: 0 0 20px rgba(255, 215, 0, 0.5);
        }
        .gold-btn {
            background: linear-gradient(135deg, #d4a017, #b8860b);
            box-shadow: 0 4px 12px rgba(212, 160, 23, 0.4);
        }
        .gold-btn:hover {
            transform: scale(1.05);
            box-shadow: 0 6px 20px rgba(212, 160, 23, 0.6);
        }

        /* --- 追加アニメーション --- */
        
        /* ブラックジャック用: ふわふわ浮くアニメーション */
        @keyframes float {
            0% { transform: translateY(0px) rotate(0deg); }
            50% { transform: translateY(-10px) rotate(2deg); }
            100% { transform: translateY(0px) rotate(0deg); }
        }
        .floating-icon {
            animation: float 3s ease-in-out infinite;
        }

        /* スロット用: ガタガタ揺れるアニメーション */
        @keyframes slot-shake {
            0% { transform: translateY(0); }
            25% { transform: translateY(-3px); }
            50% { transform: translateY(3px); }
            75% { transform: translateY(-3px); }
            100% { transform: translateY(0); }
        }
        .slot-icon {
            animation: slot-shake 0.5s linear infinite; /* 速く動かす */
        }
        
        
    </style>
</head>
<body class="p-6 md:p-10">

<header class="flex flex-col md:flex-row justify-between items-center mb-10 bg-black/40 p-5 rounded-xl border border-green-900 shadow-xl">
    <h1 class="text-4xl font-black text-yellow-400 flex items-center gap-3">
        <i class="fas fa-diamond fa-beat" style="--fa-beat-scale: 1.2;"></i> KAJINO
    </h1>

    <div class="flex gap-4 items-center">
        <div class="flex items-center gap-4 bg-black/30 p-3 rounded-lg border border-green-800">
            <i class="fas fa-user-circle text-3xl text-green-300"></i>
            <div>
                <p class="text-sm text-gray-300">ようこそ</p>
                <p class="text-lg font-bold">${loginUser.user_id}</p>
            </div>
            <div class="ml-4 pl-4 border-l border-green-800">
                <p class="text-sm text-gray-300">所持玉</p>
                <p class="text-lg font-bold text-yellow-400 flex items-center gap-1">
                    <i class="fas fa-coins text-yellow-300"></i> ${loginUser.money}
                </p>
            </div>
        </div>

        <a href="gameServlet?action=ranking" class="px-4 py-2 bg-green-700 hover:bg-green-800 text-white rounded-lg font-bold"><i class="fas fa-trophy"></i> ランキング</a>
        
        <a href="logoutServlet" class="px-4 py-2 bg-red-600 hover:bg-red-700 text-white rounded-lg font-bold"><i class="fas fa-sign-out-alt"></i> ログアウト</a>
    </div>
</header>

<div id="home-screen">
    <div class="text-center mb-12">
        <h2 class="text-5xl font-bold mb-4 text-yellow-300 drop-shadow-md">Another Sky</h2>
        <p class="text-lg text-gray-200">お好きなゲームで玉を増やそう！</p>
    </div>

    <div class="grid grid-cols-1 md:grid-cols-3 gap-10">

        <!-- ブラックジャック -->
        <!-- KAJINO.jsp になっているリンクはそのまま-->
        <a href="KAJINO.jsp" class="felt-card p-6 rounded-2xl shadow-xl text-center group">
            
            <div class="text-7xl text-green-300 mb-4 floating-icon">
                <i class="fas fa-layer-group"></i>
            </div>
            <h3 class="text-3xl font-bold mb-2 group-hover:text-yellow-300 transition">ブラックジャック</h3>
            
            <span class="gold-btn inline-block px-10 py-3 text-black rounded-full font-bold">PLAY</span>
        </a>

        <!-- スロット -->
        <a href="gameServlet?action=slot" class="felt-card p-6 rounded-2xl shadow-xl text-center group">
            
            
            <div class="text-7xl text-red-500 mb-4 slot-icon animate-pulse">
                <i class="fas fa-7"></i>
            </div>
            <h3 class="text-3xl font-bold mb-2 group-hover:text-yellow-300 transition">スロット</h3>
           
            <span class="gold-btn inline-block px-10 py-3 text-black rounded-full font-bold">PLAY</span>
        </a>

        <!-- ルーレット -->
        <a href="gameServlet?action=roulette" class="felt-card p-6 rounded-2xl shadow-xl text-center group">
            <!-- fa-spin はそのまま。色をゴールド系 -->
            <div class="text-7xl text-yellow-300 mb-4">
                <i class="fas fa-compact-disc fa-spin"></i>
            </div>
            <h3 class="text-3xl font-bold mb-2 group-hover:text-yellow-300 transition">ルーレット</h3>

            <span class="gold-btn inline-block px-10 py-3 text-black rounded-full font-bold">PLAY</span>
        </a>

    </div>
</div>

</body>
</html>
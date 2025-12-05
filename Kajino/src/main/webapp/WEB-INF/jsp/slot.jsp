<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ page import="model.User"%> 
<% 
User loginUser = (User) session.getAttribute("loginUser");

%>  
<!DOCTYPE html>
<html lang="ja">
<head>
  <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>カジノスロット</title>
  <link rel="stylesheet" href="css/slotStyle.css">
</head>

<body>
     <form id="saveForm" action="gameServlet" method="post" style="display:none;">
        <input type="hidden" name="money" id="finalMoney">
    </form>
    
  <div class="header">
    <div class="user-box">
      <div class="user-name">ユーザー名: <%=loginUser.getUser_id() %></div>
      <div class="user-ball">所持金: <%=loginUser.getMoney() %>円</div>
    </div>

    <div class="title">SLOT</div>

    <div class="menu-icon" onclick="toggleMenu()">
    			 <span></span>
                 <span></span>
                 <span></span>
    </div>
  </div>
    <div class="menu-dropdown" id="menuDropdown">
                <!-- 修正: saveAndGoHome関数を呼ぶように変更 -->
                <div class="menu-item" onclick="saveAndGoHome()">💾 保存してホームへ</div>
                <div class="menu-item" onclick="backToGame()">🎰 ゲームに戻る</div>
               
            </div>
<style>
.title {
	 
	  text-align: center;
	  font-size: 24px;
	  font-weight: bold;
	  color: yellow;
	  letter-spacing: 2px;
	}

.header{background-color:  rgb(64, 128, 128);
}
  .menu-icon { position: absolute; top: 15px; right: 30px; width: 24px; height: 24px; cursor: pointer; display: flex; flex-direction: column; justify-content: space-around; padding: 8px; background: rgba(0,0,0,0.3) !important	; border-radius: 5px; transition: all 0.3s; z-index: 1001; }
        .menu-icon:hover { background: rgba(0,0,0,0.5)!important; }
        .menu-icon span { width: 100%; height: 3px; background: #000; border-radius: 2px; }
        .menu-dropdown { position: absolute; top: 60px; right: 30px; background: #1a1a1a; border-radius: 10px; box-shadow: 0 5px 20px rgba(0,0,0,0.5); display: none; z-index: 1000; overflow: hidden; border: 1px solid #333; }
        .menu-dropdown.show { display: block; }
        .menu-item { padding: 15px 30px; cursor: pointer; border-bottom: 1px solid #333; transition: background 0.2s; color: #fff; font-weight: bold; white-space: nowrap; }
        .menu-item:last-child { border-bottom: none; }
        .menu-item:hover { background: #333 !important; }	
        
        
        

	
	#payoutTable {
	  position: absolute;
	  left: 20px;
	  top: 80px;
	  width: 200px;
	  background: rgba(255, 255, 255, 0.8);
	  border: 2px solid #f39c12;
	  border-radius: 10px;
	  padding: 10px;
	  box-shadow: 0 0 10px #f39c12;
	  color: #000;
	  font-size: 0.9rem;
	  text-align: left;
	 
	}
	#payoutTable ul{
	   list-style: none;
	   padding-left: 5px;
  	   margin-left: 0;
	}
</style>

  <div id="container">
    <div id="payoutTable">
      <h2>🎰 配当表</h2>
      <ul>
        <li>🌈 <b>777</b>：+300pt（通常） </li>
        <li>🔵 <b>偶数ぞろ目</b>：+150pt（子役）</li>
        <li>🔴 <b>奇数ぞろ目</b>：+200pt（高配当）</li>
        <li>🍒 <b>チェリー10pt×個数</b></li>
        <li>🍒 <b>チェリー１列</b>：+50pt</li>
        <li>💤 <b>ハズレ</b>：-10pt</li>
      </ul>
    </div>

    <div id="slot-container">
      <div class="reel"><div class="reel-strip" id="strip1"></div></div>
      <div class="reel"><div class="reel-strip" id="strip2"></div></div>
      <div class="reel"><div class="reel-strip" id="strip3"></div></div>
      <div class="reel"><div class="reel-strip" id="strip4"></div></div>
      <div class="reel"><div class="reel-strip" id="strip5"></div></div>
      <div class="reel"><div class="reel-strip" id="strip6"></div></div>
      <div class="reel"><div class="reel-strip" id="strip7"></div></div>
      <div class="reel"><div class="reel-strip" id="strip8"></div></div>
      <div class="reel"><div class="reel-strip" id="strip9"></div></div>
    </div>
    <!-- 強制固定チェック -->
<style>
	#useTable {
	  position: absolute;
	  right: 20px;
	  top: 80px;
	  width: 250px;
	  background: rgba(255, 255, 255, 0.8);
	  border: 2px solid #f39c12;
	  border-radius: 10px;
	  padding: 10px;
	  box-shadow: 0 0 10px #f39c12;
	  color: #000;
	  font-size: 0.9rem;
	  text-align: left;
	}
	
	#useTable ul{
	
  list-style: none;
  padding-left: 0;
  margin-left: 0;
}
	
	}
</style>
    
        <div id="useTable">
  
  <h2>🎮 操作説明</h2>

  <ul>
    <li>🎰 <b>Enterキー</b>：スタート</li>
    <li>🕹️ <b>←キー</b>：左リールストップ</li>
    <li>🕹️ <b>↑/↓キー</b>：中リールストップ</li>
    <li>🕹️ <b>→キー</b>：右リールストップ</li>
    <li>💫 <b>テンキー 1～9</b>：BET倍率変更</li>
    <li>⚙️ <b>Shiftキー</b>：レンコON/OFF</li>
    <li>⚡ <b>Ctrlキー</b>：スタート（手動）</li>
    <li>🎭 <b>Spaceキー</b>：EASY/HARD切替</li>
    <li>💀 <b>ポイント0未満</b>でゲーム終了</li>
  </ul>
</div>
  </div>




  <div id="controlPanel">
    <button id="betBtn" type="button">BET倍率 ×1</button>
    <button id="renkoBtn" type="button">レンコ：OFF</button>
  </div>

  <div id="message">準備中…</div>	
  <div id="playCount">プレイ回数: 0</div>
  <div id="points">POINT: <span id=pointsValue><%=loginUser.getMoney() %></span></div>
  <div id="stCounter">ST状態: 通常</div>

  <div id="buttons">
    <button id="startBtn" type="button">スタート</button>
    <button id="stop1Btn" type="button"  disabled>リール1停止</button>
    <button id="stop2Btn" type="button" disabled>リール2停止</button>
    <button id="stop3Btn"  type="button" disabled>リール3停止</button>
  </div>

  <div id="modeLabel">MODE: HARD</div>
  <button id="modeBtn" type="button">モード：HARD</button>
  
  

  <script src="js/slotScript.js"></script>
</body>
</html>
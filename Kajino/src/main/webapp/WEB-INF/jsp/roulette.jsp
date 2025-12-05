<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="model.User" %>
<%
//変更：User モデルをインポートして、ログインユーザーの所持金 (loginUser.getMoney()) を初期値に
//変更：saveAndGoHome() 関数を作成し、現在の所持金をフォーム送信でサーバーに送るようにした。>
    // ログインチェックとユーザー情報の取得
    User loginUser = (User) session.getAttribute("loginUser");
    if(loginUser == null) {
        response.sendRedirect("loginServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🎰 カジノルーレット</title>
    <style>
        
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: 'Arial', sans-serif; background: linear-gradient(135deg, #0a1628 0%, #1a2332 50%, #0f172a 100%); height: 100vh; overflow: hidden; }
        .container { height: 100vh; display: flex; flex-direction: column; }
        .header { background: linear-gradient(135deg, #92702d 0%, #b8941e 100%); padding: 15px 30px; box-shadow: 0 5px 15px rgba(0,0,0,0.7); border-bottom: 3px solid #6b5416; position: relative; }
        .menu-icon { position: absolute; top: 15px; right: 30px; width: 40px; height: 40px; cursor: pointer; display: flex; flex-direction: column; justify-content: space-around; padding: 8px; background: rgba(0,0,0,0.3); border-radius: 5px; transition: all 0.3s; z-index: 1001; }
        .menu-icon:hover { background: rgba(0,0,0,0.5); }
        .menu-icon span { width: 100%; height: 3px; background: #000; border-radius: 2px; }
        .menu-dropdown { position: absolute; top: 60px; right: 30px; background: #1a1a1a; border-radius: 10px; box-shadow: 0 5px 20px rgba(0,0,0,0.5); display: none; z-index: 1000; overflow: hidden; border: 1px solid #333; }
        .menu-dropdown.show { display: block; }
        .menu-item { padding: 15px 30px; cursor: pointer; border-bottom: 1px solid #333; transition: background 0.2s; color: #fff; font-weight: bold; white-space: nowrap; }
        .menu-item:last-child { border-bottom: none; }
        .menu-item:hover { background: #333; }
        .header h1 { text-align: center; color: #000; font-size: 1.8em; margin-bottom: 10px; text-shadow: 2px 2px 4px rgba(255,255,255,0.2); }
        .stats { display: flex; justify-content: space-around; color: #000; font-size: 1.5em; font-weight: bold; }
        .main-content { display: flex; flex: 1; overflow: hidden; padding: 20px; gap: 20px; }
        .left-section { flex: 0 0 45%; display: flex; flex-direction: column; gap: 15px; }
        .wheel-container { flex: 1; display: flex; align-items: center; justify-content: center; position: relative; }
        .wheel-pointer { position: absolute; top: 10px; left: 50%; transform: translateX(-50%); width: 0; height: 0; border-left: 15px solid transparent; border-right: 15px solid transparent; border-top: 30px solid #b8941e; z-index: 10; filter: drop-shadow(0 2px 8px rgba(0,0,0,0.8)); }
        .wheel-outer { width: 350px; height: 350px; border-radius: 50%; background: linear-gradient(145deg, #1a1108 0%, #3d2a0f 50%, #1a1108 100%); box-shadow: inset 0 0 30px rgba(0,0,0,0.8), 0 0 50px rgba(0,0,0,0.9), 0 10px 40px rgba(0,0,0,0.7); display: flex; align-items: center; justify-content: center; padding: 10px; }
        .wheel { width: 330px; height: 330px; border-radius: 50%; border: 5px solid #b8941e; box-shadow: inset 0 0 20px rgba(0,0,0,0.9), 0 0 30px rgba(184, 148, 30, 0.3); position: relative; transition: transform 6s cubic-bezier(0.17, 0.67, 0.12, 0.99); background: #1a1a1a; }
        .wheel-numbers { position: absolute; width: 100%; height: 100%; border-radius: 50%; }
        .wheel-slot { position: absolute; width: 100%; height: 100%; left: 0; top: 0; transform-origin: 50% 50%; }
        .wheel-slot::before { content: ''; position: absolute; width: 100%; height: 50%; top: 0; left: 0; clip-path: polygon(50% 100%, 45% 0%, 55% 0%); }
        .wheel-slot.red-slot::before { background: linear-gradient(to bottom, #dc2626, #991b1b); }
        .wheel-slot.black-slot::before { background: linear-gradient(to bottom, #2a2a2a, #000); }
        .wheel-slot.green-slot::before { background: linear-gradient(to bottom, #16a34a, #0d5c2d); }
        .wheel-number { position: absolute; width: 100%; height: 50%; display: flex; align-items: flex-start; justify-content: center; font-size: 0.75em; font-weight: bold; color: #fff; text-shadow: 0 1px 3px rgba(0,0,0,0.8); left: 0; top: 0; padding-top: 15px; transform-origin: 50% 100%; pointer-events: none; }
        .wheel-center { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 90px; height: 90px; background: radial-gradient(circle at 30% 30%, #d4af37, #8b7428); border-radius: 50%; border: 4px solid #4a3e1a; display: flex; align-items: center; justify-content: center; font-size: 2em; font-weight: bold; color: #000; box-shadow: 0 0 20px rgba(0,0,0,0.9), inset 0 -5px 15px rgba(0,0,0,0.3), inset 0 5px 15px rgba(255,255,255,0.2); }
        .message-box { text-align: center; color: #fff; font-size: 1.1em; font-weight: bold; background: rgba(0,0,0,0.7); padding: 15px; border-radius: 10px; height: 60px; display: flex; align-items: center; justify-content: center; border: 1px solid rgba(255,255,255,0.1); }
        .control-buttons { display: flex; gap: 15px; justify-content: center; }
        .control-btn { padding: 15px 40px; border: none; border-radius: 10px; font-weight: bold; font-size: 1.1em; cursor: pointer; transition: all 0.3s; box-shadow: 0 5px 15px rgba(0,0,0,0.5); }
        .spin-btn { background: linear-gradient(145deg, #b8941e, #d4af37); color: #000; }
        .clear-btn { background: linear-gradient(145deg, #8b0000, #b91c1c); color: #fff; }
        .control-btn:hover:not(:disabled) { transform: translateY(-3px); box-shadow: 0 8px 20px rgba(0,0,0,0.6); }
        .control-btn:disabled { opacity: 0.5; cursor: not-allowed; }
        .right-section { flex: 1; background: linear-gradient(145deg, #0a3d1f, #0f4d27); border-radius: 15px; padding: 20px; overflow-y: auto; box-shadow: 0 5px 20px rgba(0,0,0,0.7); border: 1px solid rgba(255,255,255,0.1); }
        .right-section h2 { color: #d4af37; margin-bottom: 15px; font-size: 1.5em; }
        .chip-selector { display: flex; gap: 8px; margin-bottom: 15px; }
        .chip-btn { padding: 10px 20px; border: none; border-radius: 8px; font-weight: bold; font-size: 0.9em; cursor: pointer; transition: all 0.3s; background: #2a2a2a; color: #fff; border: 1px solid #444; }
        .chip-btn.active { background: linear-gradient(145deg, #b8941e, #d4af37); color: #000; transform: scale(1.05); border: 1px solid #d4af37; }
        .roulette-table { background: linear-gradient(145deg, #0d3d20, #104d28); padding: 10px; border-radius: 10px; border: 3px solid #6b5416; }
        .table-layout { display: grid; grid-template-columns: 60px repeat(12, 1fr) 60px; gap: 2px; }
        .zero-cell { grid-column: 1; grid-row: 1 / 4; background: linear-gradient(145deg, #0d5c2d, #16a34a); color: #fff; font-weight: bold; display: flex; align-items: center; justify-content: center; font-size: 1.5em; border: 2px solid #4a4a4a; cursor: pointer; writing-mode: vertical-lr; position: relative; }
        .zero-cell:hover { background: linear-gradient(145deg, #0a4a24, #15803d); }
        .number-cell { padding: 15px 5px; border: 2px solid #4a4a4a; font-weight: bold; font-size: 1em; cursor: pointer; transition: all 0.2s; color: #fff; text-align: center; position: relative; }
        .number-cell:hover { transform: scale(1.05); box-shadow: 0 0 15px rgba(212, 175, 55, 0.5); z-index: 5; }
        .number-cell.red { background: linear-gradient(145deg, #991b1b, #dc2626); }
        .number-cell.black { background: linear-gradient(145deg, #000, #1a1a1a); }
        .chip { position: absolute; width: 24px; height: 24px; border-radius: 50%; background: radial-gradient(circle at 30% 30%, #ffd700, #d4af37); border: 2px solid #fff; display: flex; align-items: center; justify-content: center; font-size: 0.6em; font-weight: bold; color: #000; box-shadow: 0 3px 8px rgba(0,0,0,0.7); top: 5px; right: 5px; transform: none; z-index: 100; pointer-events: none; }
        .split-h, .split-v, .corner, .street { position: absolute; background: rgba(212, 175, 55, 0.3); cursor: pointer; z-index: 10; transition: background 0.2s; }
        .split-h:hover, .split-v:hover, .corner:hover, .street:hover { background: rgba(212, 175, 55, 0.6); }
        .split-h { height: 100%; width: 8px; right: -5px; top: 0; }
        .split-v { width: 100%; height: 8px; bottom: -5px; left: 0; }
        .corner { width: 12px; height: 12px; right: -6px; bottom: -6px; border-radius: 50%; }
        .street { height: 100%; width: 8px; left: -5px; top: 0; }
        .dozen-cell, .outside-cell { grid-column: span 4; padding: 12px; background: linear-gradient(145deg, #b45309, #ea580c); color: #fff; font-weight: bold; text-align: center; cursor: pointer; border: 2px solid #4a4a4a; transition: all 0.2s; position: relative; }
        .dozen-cell:hover, .outside-cell:hover { background: linear-gradient(145deg, #92400e, #c2410c); transform: scale(1.02); }
        .outside-row { display: grid; grid-template-columns: repeat(6, 1fr); gap: 2px; margin-top: 10px; }
        .outside-cell { grid-column: span 2; background: linear-gradient(145deg, #5b21b6, #7c3aed); position: relative; }
        .outside-cell:hover { background: linear-gradient(145deg, #4c1d95, #6d28d9); }
        .column-cell { grid-column: span 1; grid-row: 1 / 4; background: linear-gradient(145deg, #b45309, #ea580c); color: #fff; font-weight: bold; display: flex; align-items: center; justify-content: center; cursor: pointer; border: 2px solid #4a4a4a; writing-mode: vertical-lr; position: relative; }
        .column-cell:hover { background: linear-gradient(145deg, #92400e, #c2410c); }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <div class="menu-icon" onclick="toggleMenu()">
                <span></span>
                <span></span>
                <span></span>
            </div>
            <div class="menu-dropdown" id="menuDropdown">
                <!-- 修正: saveAndGoHome関数を呼ぶように変更 -->
                <div class="menu-item" onclick="saveAndGoHome()">💾 保存してホームへ</div>
                <div class="menu-item" onclick="backToGame()">🎰 ゲームに戻る</div>
                //ここにランキングもつける
            </div>
            <h1>🎰 カジノルーレット 🎰</h1>
            <div class="stats">
                <!-- 修正: 初期値をJSPで埋め込み -->
                <div>💰 残高: <span id="balance"><%= loginUser.getMoney() %></span>玉</div>
                <div>🎯 ベット: <span id="currentBet">0</span>玉</div>
            </div>
        </div>

       
        <div class="main-content">
            <div class="left-section">
                <div class="wheel-container">
                    <div class="wheel-pointer"></div>
                    <div class="wheel-outer">
                        <div class="wheel" id="wheel">
                            <div class="wheel-numbers" id="wheelNumbers"></div>
                            <div class="wheel-center" id="result">?</div>
                        </div>
                    </div>
                </div>
                <div class="message-box" id="message">ベットしてスピンボタンを押してください！</div>
                <div class="control-buttons">
                    <button class="control-btn spin-btn" id="spinBtn" onclick="spin()">スピン！</button>
                    <button class="control-btn clear-btn" id="clearBtn" onclick="clearBets()">クリア</button>
                </div>
            </div>

            <div class="right-section">
                <h2>🎲 ベッティングテーブル</h2>
                
                <div class="chip-selector">
                    <button class="chip-btn active" onclick="selectChip(10)">10玉</button>
                    <button class="chip-btn" onclick="selectChip(50)">50玉</button>
                    <button class="chip-btn" onclick="selectChip(100)">100玉</button>
                    <button class="chip-btn" onclick="selectChip(500)">500玉</button>
                </div>

                <div class="roulette-table">
                    <div class="table-layout">
                        <div class="zero-cell" onclick="placeBet('number', 0)" data-bet="number-0">0</div>
                        
                        <% 
                        int[] redNumbers = {1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36};
                        int[][] grid = new int[3][12];
                        for(int col = 0; col < 12; col++) {
                            grid[0][col] = 3 + col * 3;
                            grid[1][col] = 2 + col * 3;
                            grid[2][col] = 1 + col * 3;
                        }
                        
                        for(int row = 0; row < 3; row++) {
                            for(int col = 0; col < 12; col++) {
                                int num = grid[row][col];
                                boolean isRed = false;
                                for(int red : redNumbers) {
                                    if(red == num) { isRed = true; break; }
                                }
                                String colorClass = isRed ? "red" : "black";
                        %>
                                <div class="number-cell <%= colorClass %>" onclick="placeBet('number', <%= num %>)" data-bet="number-<%= num %>">
                                    <%= num %>
                                    <% if(col < 11) { %>
                                        <div class="split-h" onclick="event.stopPropagation(); placeBet('split', '<%= num %>-<%= grid[row][col+1] %>')" data-bet="split-<%= num %>-<%= grid[row][col+1] %>"></div>
                                    <% } %>
                                    <% if(row < 2) { %>
                                        <div class="split-v" onclick="event.stopPropagation(); placeBet('split', '<%= num %>-<%= grid[row+1][col] %>')" data-bet="split-<%= num %>-<%= grid[row+1][col] %>"></div>
                                    <% } %>
                                    <% if(col < 11 && row < 2) { %>
                                        <div class="corner" onclick="event.stopPropagation(); placeBet('corner', '<%= num %>-<%= grid[row][col+1] %>-<%= grid[row+1][col] %>-<%= grid[row+1][col+1] %>')" data-bet="corner-<%= num %>-<%= grid[row][col+1] %>-<%= grid[row+1][col] %>-<%= grid[row+1][col+1] %>"></div>
                                    <% } %>
                                    <% if(row == 0) { %>
                                        <div class="street" onclick="event.stopPropagation(); placeBet('street', '<%= grid[0][col] %>-<%= grid[1][col] %>-<%= grid[2][col] %>')" data-bet="street-<%= grid[0][col] %>-<%= grid[1][col] %>-<%= grid[2][col] %>"></div>
                                    <% } %>
                                </div>
                        <%
                            }
                        }
                        %>
                        
                        <div class="column-cell" onclick="placeBet('column', 3)" data-bet="column-3">2:1</div>
                    </div>
                    
                    <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 2px; margin-top: 10px;">
                        <div class="dozen-cell" onclick="placeBet('dozen', 1)" data-bet="dozen-1">1st 12</div>
                        <div class="dozen-cell" onclick="placeBet('dozen', 2)" data-bet="dozen-2">2nd 12</div>
                        <div class="dozen-cell" onclick="placeBet('dozen', 3)" data-bet="dozen-3">3rd 12</div>
                    </div>

                    <div class="outside-row">
                        <div class="outside-cell" onclick="placeBet('low', 'low')" data-bet="low-low">1-18</div>
                        <div class="outside-cell" onclick="placeBet('even', 'even')" data-bet="even-even">偶数</div>
                        <div class="outside-cell" style="background: linear-gradient(145deg, #991b1b, #dc2626);" onclick="placeBet('color', 'red')" data-bet="color-red">赤</div>
                        <div class="outside-cell" style="background: linear-gradient(145deg, #000, #1a1a1a);" onclick="placeBet('color', 'black')" data-bet="color-black">黒</div>
                        <div class="outside-cell" onclick="placeBet('odd', 'odd')" data-bet="odd-odd">奇数</div>
                        <div class="outside-cell" onclick="placeBet('high', 'high')" data-bet="high-high">19-36</div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 保存用の隠しフォーム これがよく分からない-->
    <form id="saveForm" action="gameServlet" method="post" style="display:none;">
        <input type="hidden" name="money" id="finalMoney">
    </form>

    <script>
        // 修正: Javaの所持金を初期値に設定
        var balance = <%= loginUser.getMoney() %>;
        
        var currentBet = 0;
        var betAmount = 10;
        var bets = {};
        var isSpinning = false;
        var rotation = 0;

        var numbers = [0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26];
        var redNumbers = [1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36];

        function createWheelNumbers() {
            var wheelNumbers = document.getElementById('wheelNumbers');
            wheelNumbers.innerHTML = '';
            
            for(var i = 0; i < numbers.length; i++) {
                var num = numbers[i];
                var angle = (360 / numbers.length) * i;
                var slot = document.createElement('div');
                slot.className = 'wheel-slot';
                if (num === 0) slot.classList.add('green-slot');
                else if (redNumbers.indexOf(num) !== -1) slot.classList.add('red-slot');
                else slot.classList.add('black-slot');
                slot.style.transform = 'rotate(' + angle + 'deg)';
                var numberDiv = document.createElement('div');
                numberDiv.className = 'wheel-number';
                numberDiv.textContent = num;
                slot.appendChild(numberDiv);
                wheelNumbers.appendChild(slot);
            }
        }

        function toggleMenu() {
            var menu = document.getElementById('menuDropdown');
            if(menu.classList.contains('show')) menu.classList.remove('show');
            else menu.classList.add('show');
        }

        // 修正: データを保存してホームに戻る関数
        function saveAndGoHome() {
            if(isSpinning) {
                alert("スピン中は移動できません");
                return;
            }
            if(!confirm('現在の所持金を保存してホームに戻りますか？')) return;
            
            document.getElementById('finalMoney').value = balance;
            document.getElementById('saveForm').submit();
        }

        function backToGame() {
            toggleMenu();
            showMessage('ゲームに戻りました！');
        }

        document.addEventListener('click', function(e) {
            var menu = document.getElementById('menuDropdown');
            var menuIcon = document.querySelector('.menu-icon');
            if (!menu.contains(e.target) && !menuIcon.contains(e.target)) {
                menu.classList.remove('show');
            }
        });

        function getColor(num) {
            if (num === 0) return 'green';
            for(var i = 0; i < redNumbers.length; i++) {
                if(redNumbers[i] === num) return 'red';
            }
            return 'black';
        }

        function updateDisplay() {
            document.getElementById('balance').textContent = balance;
            document.getElementById('currentBet').textContent = currentBet;
        }

        function showMessage(msg) {
            document.getElementById('message').textContent = msg;
        }

        function selectChip(amount) {
            betAmount = amount;
            var btns = document.querySelectorAll('.chip-btn');
            for(var i = 0; i < btns.length; i++) btns[i].classList.remove('active');
            event.target.classList.add('active');
        }

        function updateChipDisplay() {
            var chips = document.querySelectorAll('.chip');
            for(var i = 0; i < chips.length; i++) chips[i].remove();
            for (var betKey in bets) {
                var bet = bets[betKey];
                var element = document.querySelector('[data-bet="' + betKey + '"]');
                if (element) {
                    var chip = document.createElement('div');
                    chip.className = 'chip';
                    chip.textContent = bet.amount;
                    element.appendChild(chip);
                }
            }
        }

        function placeBet(type, value) {
            if (isSpinning) return;
            if (balance < betAmount) {
                showMessage('❌ 残高が不足しています！');
                return;
            }
            var betKey = type + '-' + value;
            if (!bets[betKey]) bets[betKey] = { type: type, value: value, amount: 0 };
            bets[betKey].amount += betAmount;
            balance -= betAmount;
            currentBet += betAmount;
            updateDisplay();
            updateChipDisplay();
            showMessage('✅ ベットしました');
        }

        function clearBets() {
            if (isSpinning) return;
            balance += currentBet;
            bets = {};
            currentBet = 0;
            updateDisplay();
            updateChipDisplay();
            showMessage('🔄 ベットをクリアしました');
        }

        function spin() {
            if (isSpinning) return;
            if (currentBet === 0) {
                showMessage('❌ ベットしてください！');
                return;
            }
            isSpinning = true;
            document.getElementById('spinBtn').disabled = true;
            document.getElementById('clearBtn').disabled = true;
            showMessage('🎰 ルーレット回転中...');
            
            var winningNumber = numbers[Math.floor(Math.random() * numbers.length)];
            var spins = 8; // 基本の回転数
            var winningIndex = numbers.indexOf(winningNumber);
            var degreesPerNumber = 360 / numbers.length;
            
            // 当たり番号の位置（マイナス値で反時計回りの位置を指定）
            var targetAngle = -(winningIndex * degreesPerNumber);
            
            // 【修正箇所】
            // 現在の回転角度(rotation)に「追加で回す分」を足し合わせます。
            // (rotation % 360) を引くことで、現在の端数を一度リセットし、
            // そこから「8回転 + 目的の角度」を確実に回します。
            rotation += (360 * spins) + targetAngle - (rotation % 360);
            
            var wheel = document.getElementById('wheel');
            wheel.style.transform = 'rotate(' + rotation + 'deg)';
            
            setTimeout(function() {
                document.getElementById('result').textContent = winningNumber;
                calculateWinnings(winningNumber);
                isSpinning = false;
                document.getElementById('spinBtn').disabled = false;
                document.getElementById('clearBtn').disabled = false;
            }, 6000);
        }
        

        function calculateWinnings(winningNumber) {
            var totalWin = 0;
            var winningColor = getColor(winningNumber);
            for (var betKey in bets) {
                var bet = bets[betKey];
                var isWin = false;
                var payout = 0;
                if (bet.type === 'number' && bet.value === winningNumber) { isWin = true; payout = 36; }
                else if (bet.type === 'split') {
                    var nums = bet.value.split('-').map(function(n) { return parseInt(n); });
                    for(var i = 0; i < nums.length; i++) if(nums[i] === winningNumber) { isWin = true; payout = 18; break; }
                } else if (bet.type === 'street') {
                    var nums = bet.value.split('-').map(function(n) { return parseInt(n); });
                    for(var i = 0; i < nums.length; i++) if(nums[i] === winningNumber) { isWin = true; payout = 12; break; }
                } else if (bet.type === 'corner') {
                    var nums = bet.value.split('-').map(function(n) { return parseInt(n); });
                    for(var i = 0; i < nums.length; i++) if(nums[i] === winningNumber) { isWin = true; payout = 9; break; }
                } else if (bet.type === 'column') {
                    if (winningNumber % 3 === 0 && winningNumber !== 0) { isWin = true; payout = 3; }
                } else if (bet.type === 'color' && bet.value === winningColor) { isWin = true; payout = 2; }
                else if (bet.type === 'even' && winningNumber !== 0 && winningNumber % 2 === 0) { isWin = true; payout = 2; }
                else if (bet.type === 'odd' && winningNumber !== 0 && winningNumber % 2 === 1) { isWin = true; payout = 2; }
                else if (bet.type === 'low' && winningNumber >= 1 && winningNumber <= 18) { isWin = true; payout = 2; }
                else if (bet.type === 'high' && winningNumber >= 19 && winningNumber <= 36) { isWin = true; payout = 2; }
                else if (bet.type === 'dozen') {
                    var dozen = Math.ceil(winningNumber / 12);
                    if (dozen === bet.value && winningNumber !== 0) { isWin = true; payout = 3; }
                }
                if (isWin) totalWin += bet.amount * payout;
            }
            balance += totalWin;
            var colorText = winningColor === 'red' ? '赤' : winningColor === 'black' ? '黒' : '緑';
            if (totalWin > 0) showMessage('🎉 ' + winningNumber + ' (' + colorText + ') 当たり！ ' + totalWin + '玉獲得！');
            else showMessage('😢 ' + winningNumber + ' (' + colorText + ') 次回頑張りましょう！');
            bets = {};
            currentBet = 0;
            updateDisplay();
            updateChipDisplay();
        }

        createWheelNumbers();
        updateDisplay();
    </script>
</body>
</html>
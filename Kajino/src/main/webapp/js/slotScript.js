const strips = [];
for (let i = 1; i <= 9; i++) strips.push(document.getElementById("strip" + i));
const message = document.getElementById("message");
const playCountElem = document.getElementById("playCount");
const pointsElem=document.getElementById("pointsValue");
let pointsValue = parseInt(pointsElem.textContent, 10);                               

const stCounterElem = document.getElementById("stCounter");
const startBtn = document.getElementById("startBtn");
const stopBtns = [document.getElementById("stop1Btn"), document.getElementById("stop2Btn"), document.getElementById("stop3Btn")];
const betBtn = document.getElementById("betBtn");
const renkoBtn = document.getElementById("renkoBtn");
const bodyEl = document.body;

const columns = [[0, 3, 6], [1, 4, 7], [2, 5, 8]];
let playCount = 0;
let reelPositions = Array(9).fill(0);
let reelSpinning = Array(9).fill(false);
let stoppedNumbers = Array(9).fill(null);
let isPlaying = false;

let isST = false;
let stGames = 0;

const maxStGames = 100;
let sevenTotalCount = 0;
let evenTotalCount = 0;
let stSevenCount = 0;
let stEvenCount = 0;

/* BET倍率 */
let currentBet = 1;

/* レンコモード */
let renkoMode = false;
let renkoTimer = null;

// /* チェリー行をランダムに選択 */
// const cherryRow = Math.floor(Math.random() * 3); 
function backToGame() {
          toggleMenu();
          showMessage('ゲームに戻りました！');
      }

function saveAndGoHome() {
      
        if(!confirm('現在の所持金を保存してホームに戻りますか？')) return;
        
        document.getElementById('finalMoney').value = pointsValue;
        document.getElementById('saveForm').submit();
    }


function toggleMenu() {
       var menu = document.getElementById('menuDropdown');
       if(menu.classList.contains('show')) menu.classList.remove('show');
       else menu.classList.add('show');
   }
/* リール初期化 */
for (let r = 0; r < strips.length; r++) {
  const strip = strips[r];
  const base = [];
  // ★変更点1: 0を除外し、♩を追加
  for (let i = 1; i < 10; i++) base.push(i.toString()); // '1'から'9'
  base.push("♩"); // チェリーシンボルを追加（全10種類）

  for (let cycle = 0; cycle < 3; cycle++) {
    for (let i = 0; i < 10; i++) {
      const d = document.createElement("div");
      const symbol = base[i];
      d.textContent = symbol;
      // ★変更点2: ♩を赤、それ以外を緑に
      d.style.color = (symbol === "♩") ? "#f00" : "#0f0"; 
      strip.appendChild(d);
    }
  }
}

/* 表示系 */
function showMessage(t) {
  message.textContent = t;
  message.classList.remove('flash');
  void message.offsetWidth;
  message.classList.add('flash');
}

function updatePoints() { 
	pointsElem.textContent = pointsValue;                   

//	document.getElementById('finalMoney').value = pointsValue;
//	          document.getElementById('saveForm').submit();

}
function updatePlayCount() { playCountElem.textContent = "プレイ回数: " + playCount; }
function updateST() { stCounterElem.textContent = isST ? `ST残り: ${stGames}G` : "ST状態: 通常"; bodyEl.classList.toggle('st-bg', isST); }

/* 回転アニメーション（reelSpeed に mode の speedRate を掛ける形で対応） */
const reelSpeed = 25;

/* =============
   ここからモード系変数追加
   ============= */
let currentMode = "HARD"; // HARD または EASY
let rewardRate = 1;       // EASY=1/5, HARD=1
let speedRate = 1;        // EASY=0.5, HARD=1

/* WebAudioで簡易SE（外部ファイル不要） */
const audioCtx = (typeof window.AudioContext !== 'undefined') ? new AudioContext() : null;
function playTone(type = "easy") {
  if (!audioCtx) return;
  const now = audioCtx.currentTime;
  if (type === "easy") {
    const o = audioCtx.createOscillator();
    const g = audioCtx.createGain();
    o.type = 'sine';
    o.frequency.setValueAtTime(880, now);
    g.gain.setValueAtTime(0.0001, now);
    g.gain.exponentialRampToValueAtTime(0.08, now + 0.01);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.45);
    o.connect(g); g.connect(audioCtx.destination);
    o.start(now); o.stop(now + 0.5);
  } else if (type === "hard") {
    const o = audioCtx.createOscillator();
    const g = audioCtx.createGain();
    o.type = 'square';
    o.frequency.setValueAtTime(220, now);
    g.gain.setValueAtTime(0.0001, now);
    g.gain.exponentialRampToValueAtTime(0.12, now + 0.01);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.35);
    o.connect(g); g.connect(audioCtx.destination);
    o.start(now); o.stop(now + 0.4);
  } else if (type === "st") {
    // brief rising tone
    const o = audioCtx.createOscillator();
    const g = audioCtx.createGain();
    o.type = 'sawtooth';
    o.frequency.setValueAtTime(300, now);
    o.frequency.linearRampToValueAtTime(900, now + 0.25);
    g.gain.setValueAtTime(0.0001, now);
    g.gain.exponentialRampToValueAtTime(0.14, now + 0.02);
    g.gain.exponentialRampToValueAtTime(0.0001, now + 0.5);
    o.connect(g); g.connect(audioCtx.destination);
    o.start(now); o.stop(now + 0.5);
  }
}

/* モードUI要素参照 */
const modeLabel = document.getElementById("modeLabel");
const modeBtn = document.getElementById("modeBtn");

/* animate の定義（モードの speedRate を反映） */
function animate() {
  for (let i = 0; i < 9; i++) {
    if (reelSpinning[i]) {
      reelPositions[i] = (reelPositions[i] + reelSpeed * speedRate) % 3000;
      strips[i].style.transform = `translateY(${-reelPositions[i]}px)`;
    }
  }
  requestAnimationFrame(animate);
}
requestAnimationFrame(animate);

function startReel(i, delay = 0) {
  setTimeout(() => { reelSpinning[i] = true; }, delay);
}
/* 停止処理 (中段基準で上下を連動させる形に変更) */
function stopColumn(colIndex) {
  if (!isPlaying) return;
  const reelIdxs = columns[colIndex]; // [0, 3, 6] (左) or [1, 4, 7] (中) or [2, 5, 8] (右)
  
  // この列の3つのリールがまだ回っているかチェック (reelIdxs[0]は上段)
  if (!reelSpinning[reelIdxs[0]]) return;

  // この列のすべてのリールを停止状態にする
  for (const i of reelIdxs) {
    reelSpinning[i] = false;
  }

  // --- 停止位置の計算 ---
  
  // 1. まず「中段」(reelIdxs[1]) の位置を目押し位置から決定
  const midReelIdx = reelIdxs[1]; // 3 (左中) or 4 (中中) or 5 (右中)
  let midSnapPos = Math.round(reelPositions[midReelIdx] / 100) * 100;
  midSnapPos = Math.max(0, Math.min(midSnapPos, 2900)); // 0-2900に丸める

  // 2. 中段を基準に「上段」(reelIdxs[0]) の位置を決定 (Y-1)
  // (midSnapPos - 100) が基本。+3000 % 3000 はループ（0未満になった時）の処理
  let topSnapPos = (midSnapPos - 100 + 3000) % 3000; 

  // 3. 中段を基準に「下段」(reelIdxs[2]) の位置を決定
  let botSnapPos;
  
  if (colIndex === 0) {
   // ★中(Y)・右(Z)リールの場合：標準の (Y+1), (Z+1) を適用
    // (midSnapPos + 100) = 中段より1コマ下
    botSnapPos = (midSnapPos + 100) % 3000; 
  } else {
    // ★中(Y)・右(Z)リールの場合：標準の (Y+1), (Z+1) を適用
    // (midSnapPos + 100) = 中段より1コマ下
    botSnapPos = (midSnapPos + 100) % 3000;
  }
  
  // 4. 決定した位置を [上, 中, 下] の配列にまとめる
  const positions = [topSnapPos, midSnapPos, botSnapPos];
  
  // --- 決定した位置を適用 ---
  for (let k = 0; k < 3; k++) {
    const i = reelIdxs[k]; // 上(0,1,2), 中(3,4,5), 下(6,7,8) のインデックス
    const snapPos = positions[k]; // 適用するスナップ位置
    
    reelPositions[i] = snapPos;
    strips[i].style.transform = `translateY(${-snapPos}px)`;
    
    // 停止したシンボルを記録
    const idx = Math.floor(snapPos / 100);
    const len = strips[i].children.length || 1;
    const safeIndex = ((idx % len) + len) % len;
    stoppedNumbers[i] = strips[i].children[safeIndex]?.textContent || "1"; // '0'はもうないので'1'に
  }

  // 後処理
  stopBtns[colIndex].disabled = true;
  if (stoppedNumbers.every(n => n !== null)) onAllReelsStopped();
}


/* 当たり判定など */
function checkLines() {
  // ★斜めラインも含む3ラインの当たりをチェック
  const lines = [
    [3, 4, 5], // 中央横一列
    [0, 4, 8], // 左上から右下への対角線
    [2, 4, 6]  // 右上から左下への対角線
  ];
  for (const line of lines) {
    const [a, b, c] = line;
    if (stoppedNumbers[a] === stoppedNumbers[b] && stoppedNumbers[b] === stoppedNumbers[c]) {
      return stoppedNumbers[a];
    }
  }
  return null;
}

/* ST制御 */
function startST(games) {
  isST = true;
  stGames = Math.min(stGames + games, maxStGames);
  stSevenCount = 0; stEvenCount = 0;
  showMessage(`🔥 チャンスタイム突入！ 残り ${stGames}G 🔥`);
  updateST();

  const prevMode = currentMode;
  
  currentMode = "HARD";
  rewardRate = 1;
  speedRate = 1;
  modeBtn.textContent = "モード：HARD（ST中）";
  modeLabel.textContent = "MODE: HARD (ST)";
  modeLabel.style.color = "yellow";
  document.body.style.background = "#8b2b2b"; // ST中の色変化（目立つ色）
  try { playTone("st"); } catch (e) {/*ignore*/ }

  const restoreWatcher = setInterval(() => {
    if (!isST) {
      clearInterval(restoreWatcher);
      if (prevMode === "EASY") {
        currentMode = "EASY";
        rewardRate = 0.5; 
        speedRate = 0.6;
        modeBtn.textContent = "モード：EASY";
        modeLabel.textContent = "MODE: EASY";
        modeLabel.style.color = "#00ff00";
        document.body.style.background = "#1b4d99"; // EASY色
      } else {
        currentMode = "HARD";
        rewardRate = 1;
        speedRate = 1;
        modeBtn.textContent = "モード：HARD";
        modeLabel.textContent = "MODE: HARD";
        modeLabel.style.color = "yellow";
        document.body.style.background = "#1c6b29"; // 元の色
      }
      showMessage("🔁 ST終了。モード変更可能。");
    }
  }, 300);
}

function extendST(add) {
  stGames = Math.min(stGames + add, maxStGames);
  showMessage(`✨ ST延長 +${add}G！ 残り ${stGames}G`);
  updateST();
}

/* 停止後処理 */
function onAllReelsStopped() {
  isPlaying = false;
  playCount++; updatePlayCount();
  let totalGain = 0;
  let resultText = "";

  const winNum = checkLines();

  let gotLine = false;
  if (winNum !== null) {
    gotLine = true;
    if (winNum === '7') {
      totalGain += isST ? 500 : 300;
      resultText += isST ? "🌈 ST中大当たり！+500pt\n" : "🎉 大当たり！+300pt\n";
      if (!isST) {
        sevenTotalCount++;
        startST(15);
      } else {
        stSevenCount++;
        if (stSevenCount >= 3) { stSevenCount = 0; extendST(10); resultText += "🔁 ST中7が3回で+10G！\n"; }
        else { resultText += `ST中7カウント: ${stSevenCount}/3\n`; }
      }
    } else if (winNum === '♩') { // ★変更点3: '♩'揃いの処理を追加
        totalGain += 150; 
        resultText += "🍒 チェリーぞろ目！ +150pt\n"; // 偶数と同じ報酬

        // ST抽選: '0'の代わりの役割として、ST抽選を付与
        if (!isST) {
          startST(10);
          resultText += "🔥 ST突入 (10G)！\n";
        } else {
          extendST(5);
        }
    } else {
      const n = Number(winNum);
      if (!isNaN(n)) {
        // 偶数は '2', '4', '6', '8' のみ
        if (n % 2 === 0) {
          totalGain += 150;
          resultText += `${winNum}ぞろ目 偶数子役 +150pt\n`;
        } else {
          // 奇数は '1', '3', '5', '9' のみ
          totalGain += 200;
          resultText += `${winNum}ぞろ目 奇数！ +200pt\n`;
        }
      }
    }
  }

  if (!gotLine) { totalGain -= 10; resultText += "ハズレ… -10pt\n"; }

  if (isST) {
    stGames--;
    if (stGames <= 0) {
      isST = false; stGames = 0; stSevenCount = 0; stEvenCount = 0;
      resultText += "\n💤 チャンスタイム終了…通常モードへ戻ります\n";
    } else { resultText += `（ST残り ${stGames}G）\n`; }
  }

  // ★ BET倍率適用
  totalGain *= currentBet;
  if (currentBet > 1) resultText += `\n💰 BET倍率 ×${currentBet} 適用！`;

  // ★ モード補正（EASYなら報酬1/2に）
  if (totalGain > 0 && currentMode === "EASY") {
    const before = totalGain;
    totalGain = Math.floor(totalGain * 0.5); 
    resultText += `\n🐢 EASY補正：報酬1/2（${before} → ${totalGain}）`;
    try { playTone("easy"); } catch (e) {/*ignore*/ }
  } else if (totalGain > 0 && currentMode === "HARD") {
    try { playTone("hard"); } catch (e) {/*ignore*/ }
  }

  pointsValue += totalGain;
  updatePoints(); updateST();
  startBtn.disabled = false;
  showMessage(resultText.trim());

  // ★レンコONなら自動再スタート
  if (renkoMode) {
    clearTimeout(renkoTimer);
    renkoTimer = setTimeout(() => {
      if (pointsValue >= 0) startBtn.click();
    }, 1000);
  }

  /* =======================================================
     ★追加：ポイントがマイナスになったらゲーム終了
     ======================================================= */
  if (pointsValue < 0) {
    isPlaying = false;
    isST = false;
    renkoMode = false;
    updateST();
    renkoBtn.textContent = "レンコ：OFF";
    renkoBtn.classList.remove("on");
    startBtn.disabled = true;
    stopBtns.forEach(b => b.disabled = true);
    showMessage("💀 ポイントがなくなりました…\nゲーム終了です。再スタート不可。");
  }
}

/* スタートボタン */
startBtn.addEventListener("click", () => {
  if (isPlaying) return;
  isPlaying = true;
  reelPositions = Array(9).fill(0);
  stoppedNumbers = Array(9).fill(null);
  stopBtns.forEach(b => b.disabled = false);
  startBtn.disabled = true;
  showMessage("回転中…目押しで止めてね！");
  for (let i = 0; i < 9; i++) {
    const col = i % 3;
    const delay = col * 120;
    startReel(i, delay);
  }
});
stopBtns.forEach((b, idx) => b.addEventListener("click", () => stopColumn(idx)));

/* --- BET倍率ボタン --- */
betBtn.addEventListener("click", () => {
  if (isPlaying || renkoMode) return;
  currentBet = currentBet === 9 ? 1 : currentBet + 1;
  betBtn.textContent = `BET倍率 ×${currentBet}`;
  showMessage(`💰 BET倍率が ×${currentBet} に変更されました`);
});

/* --- レンコボタン --- */
renkoBtn.addEventListener("click", () => {
  renkoMode = !renkoMode;
  renkoBtn.textContent = `レンコ：${renkoMode ? "ON" : "OFF"}`;
  renkoBtn.classList.toggle("on", renkoMode);
  showMessage(`🔁 レンコモード：${renkoMode ? "ON（自動連続）" : "OFF（手動）"}`);
});

/* =======================================================
   キーボード操作対応（テンキー・矢印・Ctrl・Shift・Fn）
   ======================================================= */
document.addEventListener("keydown", (e) => {
  // Shiftキーでレンコ切替（ON/OFF）
  if (e.key === "Shift" && !e.repeat) {
    renkoMode = !renkoMode;
    renkoBtn.textContent = `レンコ：${renkoMode ? "ON" : "OFF"}`;
    renkoBtn.classList.toggle("on", renkoMode);
    showMessage(`🔁 レンコモード：${renkoMode ? "ON（自動連続）" : "OFF（手動）"}`);
    return;
  }

  // Ctrlキーでスタート（開始）
  if (e.ctrlKey && !e.repeat) {
    if (!isPlaying) startBtn.click();
    return;
  }

  // テンキー（1〜9）でBET倍率設定
  if (!isPlaying && !renkoMode) {
    if (["1", "2", "3", "4", "5", "6", "7", "8", "9"].includes(e.key)) {
      currentBet = parseInt(e.key);
      betBtn.textContent = `BET倍率 ×${currentBet}`;
      showMessage(`💰 BET倍率が ×${currentBet} に変更されました（テンキー操作）`);
      return;
    }
  }

  // 矢印キーでリール停止
  if (isPlaying) {
    switch (e.key) {
      case "ArrowLeft": // ←キー：左リール
        stopColumn(0);
        break;
      case "ArrowUp":   // ↑キー：中リール
      case "ArrowDown": // ↓キー：中リール（どちらでもOK）
        stopColumn(1);
        break;
      case "ArrowRight": // →キー：右リール
        stopColumn(2);
        break;
    }
  }

  // Fn / Fキーでモード切替
  if (!e.repeat) {
    if (e.code === "Space") {
      // 切替は回転中やST中は禁止
      if (!isPlaying && !isST) {
        // toggle mode
        if (currentMode === "HARD") {
          currentMode = "EASY";
          rewardRate = 0.5;
          speedRate = 0.6;
          modeBtn.textContent = "モード：EASY";
          modeLabel.textContent = "MODE: EASY";
          modeLabel.style.color = "#00ff00";
          document.body.style.background = "#1b4d99";

          try { playTone("easy"); } catch (e) {/*ignore*/ }
        } else {
          currentMode = "HARD";
          rewardRate = 1;
          speedRate = 1;
          modeBtn.textContent = "モード：HARD";
          modeLabel.textContent = "MODE: HARD";
          modeLabel.style.color = "yellow";
          document.body.style.background = "#1c6b29";

          try { playTone("hard"); } catch (e) {/*ignore*/ }
        }
      } else {
        // 変更不可の通知
        if (isPlaying) showMessage("⚠ 回転中はモード切替できません");
        else if (isST) showMessage("⚡ ST中はモード固定（HARD）です");
      }
    }
  }
});


/* 初期表示更新 */

updatePlayCount();
updateST();
modeLabel.textContent = `MODE: ${currentMode}`;
modeLabel.style.color = "yellow";
modeBtn.textContent = "モード：HARD";
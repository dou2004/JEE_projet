<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="fr" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Valider un ticket - UniTicket</title>
  <style>
    :root {
      --ink: #12263f; --ink-soft: #1c3858; --saffron: #f2b134;
      --bg: #eef2f6; --line: #d5dde6; --text: #1b2a3b; --muted: #5d6b7c;
      --danger: #b3261e; --ok: #1e6b34; --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif; color: var(--text); background: var(--bg); }
    .page { max-width: 1100px; margin: 0 auto; padding: 28px 20px 48px; }
    .top h1 { margin: 0 0 4px; font-size: 28px; color: var(--ink); }
    .top p { margin: 0 0 22px; color: var(--muted); }

    .layout { display: grid; grid-template-columns: minmax(0, 1.05fr) minmax(0, 1fr); gap: 22px; align-items: start; }
    .card { background: #fff; border-radius: 14px; padding: 24px; box-shadow: 0 6px 22px rgba(18, 38, 63, .1); }
    .card h2 { margin: 0 0 14px; font-size: 18px; color: var(--ink); display: flex; align-items: center; justify-content: space-between; gap: 10px; }
    .count { background: var(--saffron); color: var(--ink); font-size: 13.5px; font-weight: 700; padding: 2px 11px; border-radius: 99px; }

    /* Résultat */
    #result:empty { display: none; }
    .result { display: flex; gap: 14px; align-items: center; border-radius: 10px; padding: 14px 16px; margin-bottom: 18px; }
    .result svg { flex: none; }
    .result strong { display: block; font-size: 17px; margin-bottom: 2px; }
    .result span { font-size: 14.5px; }
    .result.ok { background: #e6f4ea; color: var(--ok); border: 1px solid #b9dfc3; }
    .result.err { background: #fdecea; color: var(--danger); border: 1px solid #f3c4c0; }

    /* Scanner */
    .scanner { position: relative; background: var(--ink); border-radius: 12px; overflow: hidden; aspect-ratio: 4 / 3; }
    .scanner video { width: 100%; height: 100%; object-fit: cover; display: none; }
    .scanner.on video { display: block; }
    .scanner .frame {
      display: none; position: absolute; top: 50%; left: 50%; width: 58%; aspect-ratio: 1;
      transform: translate(-50%, -50%); border: 3px solid var(--saffron); border-radius: 16px;
      box-shadow: 0 0 0 999px rgba(18, 38, 63, .45); pointer-events: none;
    }
    .scanner.on .frame { display: block; }
    .scanner .idle { position: absolute; inset: 0; display: grid; place-items: center; text-align: center; color: #b9c6d6; padding: 20px; gap: 8px; align-content: center; }
    .scanner.on .idle { display: none; }
    .scan-status { margin: 10px 0 0; font-size: 13.5px; color: var(--muted); min-height: 20px; }

    .btn {
      display: inline-flex; align-items: center; justify-content: center; gap: 6px;
      font: inherit; font-weight: 600; font-size: 15px; height: 46px; padding: 0 20px;
      border-radius: 8px; border: 1.5px solid transparent; cursor: pointer; transition: background .15s, border-color .15s;
    }
    .btn:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .btn-primary { background: var(--ink); color: #fff; }
    .btn-primary:hover { background: var(--ink-soft); }
    .btn-light { background: #fff; color: var(--ink); border-color: var(--line); }
    .btn-light:hover { border-color: var(--ink); }
    .btn:disabled { opacity: .7; cursor: wait; }
    .btn-sm { height: 36px; padding: 0 14px; font-size: 14px; }
    #camBtn { width: 100%; margin-top: 12px; }

    .manual { margin-top: 22px; padding-top: 20px; border-top: 1px solid var(--line); }
    .manual label { display: block; margin-bottom: 8px; font-weight: 600; font-size: 14.5px; }
    .manual .row { display: flex; gap: 10px; }
    .code-input {
      flex: 1; min-width: 0; height: 46px; padding: 0 14px; text-align: center;
      font-family: Consolas, "Courier New", monospace; font-size: 18px; font-weight: 700; letter-spacing: 2px;
      text-transform: uppercase; color: var(--ink); background: #fff;
      border: 2px solid var(--line); border-radius: 8px;
    }
    .code-input::placeholder { color: #aab4c1; font-weight: 400; }
    .code-input:focus { outline: none; border-color: var(--focus); box-shadow: 0 0 0 3px rgba(37, 99, 235, .18); }

    /* Liste en attente */
    .search { width: 100%; height: 42px; padding: 0 14px; font: inherit; border: 1.5px solid var(--line); border-radius: 8px; margin-bottom: 12px; }
    .search:focus { outline: none; border-color: var(--focus); box-shadow: 0 0 0 3px rgba(37, 99, 235, .18); }
    #pending { list-style: none; margin: 0; padding: 0; max-height: 540px; overflow-y: auto; }
    #pending li { display: flex; align-items: center; gap: 12px; padding: 12px 4px; border-bottom: 1px solid #e6ebf1; }
    #pending li:last-child { border-bottom: 0; }
    #pending .who { flex: 1; min-width: 0; }
    #pending .who strong { display: block; font-size: 15px; color: var(--ink); }
    #pending .who span { display: block; font-size: 13.5px; color: var(--muted); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    #pending .who code { font-family: Consolas, "Courier New", monospace; font-weight: 700; color: var(--ink); letter-spacing: 1px; font-size: 13.5px; }
    .none { display: none; text-align: center; color: var(--muted); padding: 26px 8px; }

    @media (max-width: 860px) {
      .layout { grid-template-columns: 1fr; }
      .page { padding: 16px 14px 32px; }
    }
  </style>
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <div class="top">
    <h1>Valider un ticket</h1>
    <p>Scannez le QR code de l'étudiant, ou validez directement depuis la liste des tickets en attente.</p>
  </div>

  <div class="layout">

    <%-- ============ Scanner + saisie manuelle ============ --%>
    <section class="card" aria-labelledby="t-scan">
      <h2 id="t-scan">Scanner un ticket</h2>

      <div id="result" aria-live="polite">
        <%-- Affichage de secours quand JavaScript est désactivé --%>
        <c:if test="${not empty message}">
          <div class="result ok" role="status"><div><strong>Ticket validé</strong><span><c:out value="${message}" /></span></div></div>
        </c:if>
        <c:if test="${not empty erreur}">
          <div class="result err" role="alert"><div><strong>Validation impossible</strong><span><c:out value="${erreur}" /></span></div></div>
        </c:if>
      </div>

      <div class="scanner" id="scanner">
        <video id="video" muted playsinline></video>
        <div class="frame"></div>
        <div class="idle">
          <svg width="46" height="46" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 7V5a2 2 0 0 1 2-2h2"/><path d="M17 3h2a2 2 0 0 1 2 2v2"/><path d="M21 17v2a2 2 0 0 1-2 2h-2"/><path d="M7 21H5a2 2 0 0 1-2-2v-2"/><rect x="7" y="7" width="4" height="4"/><rect x="13" y="7" width="4" height="4"/><rect x="7" y="13" width="4" height="4"/><path d="M13 13h4v4"/></svg>
          <span>La caméra est éteinte</span>
        </div>
      </div>
      <canvas id="canvas" hidden></canvas>
      <p class="scan-status" id="scanStatus" role="status"></p>
      <button type="button" class="btn btn-primary" id="camBtn">Activer la caméra</button>

      <form class="manual" id="manualForm" action="${pageContext.request.contextPath}/valider" method="post">
        <label for="code">Ou saisissez le code du ticket</label>
        <div class="row">
          <input type="text" id="code" name="code" class="code-input" placeholder="TKXXXXXXXX"
                 maxlength="20" autocomplete="off" autocapitalize="characters" spellcheck="false"
                 value='<c:out value="${empty erreur ? '' : param.code}"/>' required>
          <button type="submit" class="btn btn-light" id="manualBtn">Valider</button>
        </div>
      </form>
    </section>

    <%-- ============ Tickets en attente ============ --%>
    <section class="card" aria-labelledby="t-pending">
      <h2 id="t-pending">Tickets en attente <span class="count" id="pendingCount">${enAttente.size()}</span></h2>

      <label for="search" style="position:absolute;left:-9999px">Rechercher un ticket en attente</label>
      <input type="search" id="search" class="search" placeholder="Rechercher par code ou par étudiant">

      <ul id="pending">
        <c:forEach var="t" items="${enAttente}">
          <li data-code="${t.code}">
            <div class="who">
              <strong><c:out value="${t.etudiantNom}" /></strong>
              <span><c:out value="${t.menuDescription}" /></span>
              <code><c:out value="${t.code}" /></code>
            </div>
            <button type="button" class="btn btn-primary btn-sm pend-btn">Valider</button>
          </li>
        </c:forEach>
      </ul>
      <p class="none" id="pendingEmpty">Aucun ticket en attente.</p>
    </section>

  </div>
</main>

<script src="${pageContext.request.contextPath}/js/jsQR.js"></script>
<script>
  (function () {
    var CTX = '${pageContext.request.contextPath}';
    var resultBox = document.getElementById('result');
    var scanner = document.getElementById('scanner');
    var video = document.getElementById('video');
    var canvas = document.getElementById('canvas');
    var camBtn = document.getElementById('camBtn');
    var statusEl = document.getElementById('scanStatus');
    var codeInput = document.getElementById('code');
    var manualForm = document.getElementById('manualForm');
    var pending = document.getElementById('pending');
    var counter = document.getElementById('pendingCount');
    var emptyMsg = document.getElementById('pendingEmpty');
    var search = document.getElementById('search');

    var stream = null, scanning = false, busy = false;
    var lastCode = '', lastTime = 0;

    var ICON_OK = '<svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polyline points="8 12 11 15 16 9"/></svg>';
    var ICON_ERR = '<svg width="34" height="34" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>';

    function esc(s) {
      return String(s == null ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;')
        .replace(/>/g, '&gt;').replace(/"/g, '&quot;');
    }

    function beep(ok) {
      try {
        var AC = window.AudioContext || window.webkitAudioContext;
        if (!AC) return;
        var ac = new AC(), o = ac.createOscillator(), g = ac.createGain();
        o.type = 'sine'; o.frequency.value = ok ? 880 : 220; g.gain.value = 0.08;
        o.connect(g); g.connect(ac.destination); o.start();
        setTimeout(function () { o.stop(); ac.close(); }, ok ? 160 : 380);
      } catch (e) { /* le son est facultatif */ }
    }

    function show(ok, title, detail) {
      resultBox.innerHTML = '<div class="result ' + (ok ? 'ok' : 'err') + '" role="' + (ok ? 'status' : 'alert') + '">'
        + (ok ? ICON_OK : ICON_ERR) + '<div><strong>' + esc(title) + '</strong><span>' + detail + '</span></div></div>';
    }

    function refreshCount() {
      var n = pending.querySelectorAll('li').length;
      counter.textContent = n;
      emptyMsg.style.display = n === 0 ? 'block' : 'none';
    }

    function removeFromList(code) {
      var items = pending.querySelectorAll('li');
      for (var i = 0; i < items.length; i++) {
        if (items[i].getAttribute('data-code') === code) { items[i].parentNode.removeChild(items[i]); }
      }
      refreshCount();
    }

    // Envoi de la validation au serveur (sans recharger la page)
    function validate(code, done) {
      if (busy) return;
      busy = true;
      fetch(CTX + '/valider', {
        method: 'POST',
        credentials: 'same-origin',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
        body: 'ajax=1&code=' + encodeURIComponent(code)
      })
      .then(function (r) { if (!r.ok) throw new Error('http ' + r.status); return r.json(); })
      .then(function (d) {
        var who = d.etudiant ? esc(d.etudiant) + ' - ' + esc(d.menu) + ' (' + esc(d.code) + ')' : esc(d.code);
        if (d.ok) {
          show(true, 'Ticket validé', who);
          removeFromList(d.code);
        } else {
          show(false, 'Validation impossible', esc(d.message) + (d.etudiant ? '<br>' + who : ''));
        }
        beep(d.ok);
      })
      .catch(function () {
        show(false, 'Erreur de connexion', 'Réessayez ou rechargez la page.');
        beep(false);
      })
      .then(function () { busy = false; if (done) done(); });
    }

    // ----- Liste en attente : un clic pour valider -----
    pending.addEventListener('click', function (e) {
      var btn = e.target.closest ? e.target.closest('.pend-btn') : null;
      if (!btn) return;
      btn.disabled = true;
      var li = btn.parentNode;
      validate(li.getAttribute('data-code'), function () { btn.disabled = false; });
    });

    search.addEventListener('input', function () {
      var q = search.value.trim().toLowerCase();
      var items = pending.querySelectorAll('li');
      for (var i = 0; i < items.length; i++) {
        items[i].style.display = items[i].textContent.toLowerCase().indexOf(q) !== -1 ? '' : 'none';
      }
    });

    // ----- Saisie manuelle -----
    codeInput.addEventListener('input', function () {
      var pos = codeInput.selectionStart;
      codeInput.value = codeInput.value.toUpperCase();
      codeInput.setSelectionRange(pos, pos);
    });
    manualForm.addEventListener('submit', function (e) {
      e.preventDefault();
      var c = codeInput.value.trim().toUpperCase();
      if (!c) { codeInput.focus(); return; }
      validate(c, function () { codeInput.value = ''; codeInput.focus(); });
    });

    // ----- Scanner de QR code -----
    function stopCamera() {
      scanning = false;
      if (stream) { stream.getTracks().forEach(function (t) { t.stop(); }); stream = null; }
      video.srcObject = null;
      scanner.classList.remove('on');
      camBtn.textContent = 'Activer la caméra';
      statusEl.textContent = '';
    }

    function tick() {
      if (!scanning) return;
      if (video.readyState === video.HAVE_ENOUGH_DATA && video.videoWidth) {
        var scale = Math.min(1, 640 / video.videoWidth);
        canvas.width = Math.round(video.videoWidth * scale);
        canvas.height = Math.round(video.videoHeight * scale);
        var g = canvas.getContext('2d', { willReadFrequently: true });
        g.drawImage(video, 0, 0, canvas.width, canvas.height);
        var img = g.getImageData(0, 0, canvas.width, canvas.height);
        var res = jsQR(img.data, img.width, img.height, { inversionAttempts: 'dontInvert' });
        if (res && res.data) {
          var c = res.data.trim().toUpperCase();
          var recent = (c === lastCode && Date.now() - lastTime < 4000);
          if (/^TK[A-Z0-9]{8}$/.test(c) && !recent && !busy) {
            lastCode = c; lastTime = Date.now();
            validate(c);
          }
        }
      }
      setTimeout(tick, 150);
    }

    camBtn.addEventListener('click', function () {
      if (scanning) { stopCamera(); return; }
      if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
        statusEl.textContent = 'La caméra nécessite localhost ou une connexion HTTPS. Utilisez la saisie manuelle.';
        return;
      }
      navigator.mediaDevices.getUserMedia({ video: { facingMode: { ideal: 'environment' } }, audio: false })
        .then(function (s) {
          stream = s;
          video.srcObject = s;
          return video.play();
        })
        .then(function () {
          scanning = true;
          scanner.classList.add('on');
          camBtn.textContent = 'Arrêter la caméra';
          statusEl.textContent = 'Placez le QR code du ticket dans le cadre.';
          tick();
        })
        .catch(function () {
          stopCamera();
          statusEl.textContent = 'Caméra inaccessible. Autorisez l\'accès dans le navigateur ou utilisez la saisie manuelle.';
        });
    });

    window.addEventListener('pagehide', stopCamera);
    refreshCount();
  })();
</script>
</body>
</html>

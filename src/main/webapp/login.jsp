<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Connexion - UniTicket</title>
  <style>
    :root {
      --ink: #12263f;
      --ink-soft: #1c3858;
      --saffron: #f2b134;
      --bg: #eef2f6;
      --line: #d5dde6;
      --text: #1b2a3b;
      --muted: #5d6b7c;
      --danger: #b3261e;
      --danger-bg: #fdecea;
      --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    html, body { height: 100%; }
    body {
      margin: 0;
      font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif;
      color: var(--text);
      background: var(--bg);
      display: flex;
      align-items: center;
      justify-content: center;
      padding: 24px;
    }

    .shell {
      width: 100%;
      max-width: 960px;
      min-height: 560px;
      display: grid;
      grid-template-columns: 1fr 1fr;
      background: #fff;
      border-radius: 14px;
      overflow: hidden;
      box-shadow: 0 18px 50px rgba(18, 38, 63, .18);
    }

    /* ---------- Panneau gauche : le ticket ---------- */
    .brand {
      background: var(--ink);
      color: #fff;
      padding: 44px 40px;
      display: flex;
      flex-direction: column;
      justify-content: space-between;
      gap: 32px;
    }
    .logo { font-size: 22px; font-weight: 700; letter-spacing: .2px; }
    .logo span { color: var(--saffron); }
    .brand h2 { margin: 0 0 8px; font-size: 26px; line-height: 1.25; font-weight: 600; }
    .brand p { margin: 0; color: #b9c6d6; line-height: 1.55; max-width: 34ch; }

    .ticket {
      position: relative;
      background: #fff;
      color: var(--ink);
      border-radius: 10px;
      padding: 20px 22px 18px;
      transform: rotate(-2.5deg);
      box-shadow: 0 10px 24px rgba(0, 0, 0, .3);
      max-width: 300px;
    }
    .ticket::before, .ticket::after {
      content: "";
      position: absolute;
      top: 62px;
      width: 20px;
      height: 20px;
      background: var(--ink);
      border-radius: 50%;
    }
    .ticket::before { left: -10px; }
    .ticket::after { right: -10px; }
    .ticket .t-head { display: flex; justify-content: space-between; align-items: baseline; padding-bottom: 28px; }
    .ticket .t-name { font-weight: 700; }
    .ticket .t-meal { font-size: 13px; color: var(--muted); }
    .ticket .t-body { border-top: 2px dashed var(--line); padding-top: 14px; }
    .ticket .t-code { font-family: Consolas, "Courier New", monospace; font-size: 22px; font-weight: 700; letter-spacing: 2px; }
    .ticket .t-foot { display: flex; justify-content: space-between; margin-top: 8px; font-size: 13px; color: var(--muted); }
    .ticket .t-status {
      background: var(--saffron);
      color: var(--ink);
      font-weight: 600;
      padding: 1px 10px;
      border-radius: 99px;
    }

    /* ---------- Panneau droit : formulaire ---------- */
    .panel { padding: 48px 48px 36px; display: flex; flex-direction: column; justify-content: center; }
    .panel h1 { margin: 0 0 6px; font-size: 28px; font-weight: 700; color: var(--ink); }
    .panel .sub { margin: 0 0 26px; color: var(--muted); }

    .alert {
      display: flex;
      gap: 10px;
      align-items: flex-start;
      background: var(--danger-bg);
      color: var(--danger);
      border: 1px solid #f3c4c0;
      border-radius: 8px;
      padding: 11px 13px;
      margin-bottom: 18px;
      font-size: 14.5px;
    }
    .alert svg { flex: none; margin-top: 2px; }

    .field { margin-bottom: 18px; }
    .field label { display: block; margin-bottom: 6px; font-weight: 600; font-size: 14.5px; }
    .control { position: relative; }
    .control input {
      width: 100%;
      height: 46px;
      padding: 0 14px;
      font: inherit;
      color: var(--text);
      background: #fff;
      border: 1.5px solid var(--line);
      border-radius: 8px;
      transition: border-color .15s, box-shadow .15s;
    }
    .control input::placeholder { color: #98a4b3; }
    .control input:hover { border-color: #b8c4d1; }
    .control input:focus { outline: none; border-color: var(--focus); box-shadow: 0 0 0 3px rgba(37, 99, 235, .18); }
    .control.has-toggle input { padding-right: 48px; }
    .toggle {
      position: absolute;
      top: 50%;
      right: 6px;
      transform: translateY(-50%);
      width: 36px;
      height: 36px;
      display: grid;
      place-items: center;
      background: none;
      border: 0;
      border-radius: 6px;
      color: var(--muted);
      cursor: pointer;
    }
    .toggle:hover { color: var(--ink); background: #f0f3f7; }
    .toggle:focus-visible { outline: 2px solid var(--focus); }

    .submit {
      width: 100%;
      height: 48px;
      margin-top: 6px;
      font: inherit;
      font-weight: 600;
      color: #fff;
      background: var(--ink);
      border: 0;
      border-radius: 8px;
      cursor: pointer;
      transition: background .15s;
    }
    .submit:hover { background: var(--ink-soft); }
    .submit:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .submit:disabled { opacity: .7; cursor: wait; }

    .demo { margin-top: 28px; padding-top: 20px; border-top: 1px solid var(--line); }
    .demo p { margin: 0 0 10px; font-size: 13.5px; color: var(--muted); }
    .chips { display: flex; flex-wrap: wrap; gap: 8px; }
    .chip {
      font: inherit;
      font-size: 13.5px;
      color: var(--ink);
      background: #f3f6f9;
      border: 1px solid var(--line);
      border-radius: 99px;
      padding: 6px 14px;
      cursor: pointer;
    }
    .chip:hover { border-color: var(--ink); background: #fff; }
    .chip:focus-visible { outline: 2px solid var(--focus); }

    .success {
      display: flex; gap: 10px; align-items: flex-start;
      background: #e6f4ea; color: #1e6b34; border: 1px solid #b9dfc3;
      border-radius: 8px; padding: 11px 13px; margin-bottom: 18px; font-size: 14.5px;
    }
    .switch { margin-top: 20px; text-align: center; font-size: 14.5px; color: var(--muted); }
    .switch a { color: var(--ink); font-weight: 600; }
    .switch a:focus-visible { outline: 2px solid var(--focus); }
    .copy { margin-top: 22px; font-size: 12.5px; color: var(--muted); text-align: center; }

    /* ---------- Responsive ---------- */
    @media (max-width: 800px) {
      body { padding: 0; align-items: stretch; }
      .shell { grid-template-columns: 1fr; border-radius: 0; min-height: 100%; box-shadow: none; }
      .brand { padding: 28px 24px; gap: 20px; }
      .brand h2, .brand p, .ticket { display: none; }
      .panel { padding: 32px 24px; }
    }
    @media (prefers-reduced-motion: reduce) {
      * { transition: none !important; }
    }
  </style>
</head>
<body>
  <div class="shell">

    <aside class="brand" aria-hidden="false">
      <div class="logo">Uni<span>Ticket</span></div>

      <div>
        <h2>Vos repas du restaurant universitaire, sans file d'attente.</h2>
        <p>Consultez les menus, réservez votre ticket et présentez votre code au guichet.</p>
      </div>

      <div class="ticket" aria-hidden="true">
        <div class="t-head">
          <span class="t-name">Restaurant universitaire</span>
          <span class="t-meal">Déjeuner</span>
        </div>
        <div class="t-body">
          <div class="t-code">TK7F3A9C21</div>
          <div class="t-foot">
            <span>0,200 DT</span>
            <span class="t-status">Réservé</span>
          </div>
        </div>
      </div>
    </aside>

    <main class="panel">
      <h1>Connexion</h1>
      <p class="sub">Entrez vos identifiants pour accéder à votre espace.</p>

      <c:if test="${param.inscrit == '1'}">
        <div class="success" role="status">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" style="flex:none;margin-top:2px"><circle cx="12" cy="12" r="10"/><polyline points="8 12 11 15 16 9"/></svg>
          <span>Compte créé. Vous pouvez maintenant vous connecter.</span>
        </div>
      </c:if>

      <c:if test="${not empty erreur}">
        <div class="alert" role="alert">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
          <span>${erreur}</span>
        </div>
      </c:if>

      <form id="loginForm" action="${pageContext.request.contextPath}/login" method="post" novalidate>
        <div class="field">
          <label for="email">Adresse e-mail</label>
          <div class="control">
            <input type="email" id="email" name="email" placeholder="prenom.nom@uni.tn"
                   autocomplete="username" autofocus required>
          </div>
        </div>

        <div class="field">
          <label for="mdp">Mot de passe</label>
          <div class="control has-toggle">
            <input type="password" id="mdp" name="motDePasse" placeholder="Votre mot de passe"
                   autocomplete="current-password" required>
            <button type="button" class="toggle" id="toggle" aria-label="Afficher le mot de passe" aria-pressed="false">
              <svg id="eye" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
            </button>
          </div>
        </div>

        <button type="submit" class="submit" id="submit">Se connecter</button>
      </form>

      <p class="switch">Pas encore de compte ? <a href="${pageContext.request.contextPath}/register">Créer un compte</a></p>

      <div class="demo">
        <p>Comptes de démonstration (mot de passe : 1234). Cliquez pour remplir le formulaire.</p>
        <div class="chips">
          <button type="button" class="chip" data-email="etudiant@uni.tn">Étudiant</button>
          <button type="button" class="chip" data-email="agent@uni.tn">Agent du guichet</button>
          <button type="button" class="chip" data-email="resp@uni.tn">Responsable</button>
        </div>
      </div>

      <div class="copy">Université de Gabès - Service de restauration universitaire</div>
    </main>
  </div>

  <script>
    (function () {
      var form = document.getElementById('loginForm');
      var email = document.getElementById('email');
      var mdp = document.getElementById('mdp');
      var toggle = document.getElementById('toggle');
      var submit = document.getElementById('submit');

      // Afficher / masquer le mot de passe
      toggle.addEventListener('click', function () {
        var visible = mdp.type === 'text';
        mdp.type = visible ? 'password' : 'text';
        toggle.setAttribute('aria-pressed', String(!visible));
        toggle.setAttribute('aria-label', visible ? 'Afficher le mot de passe' : 'Masquer le mot de passe');
      });

      // Comptes de démonstration : remplissent le formulaire
      var chips = document.querySelectorAll('.chip');
      for (var i = 0; i < chips.length; i++) {
        chips[i].addEventListener('click', function () {
          email.value = this.getAttribute('data-email');
          mdp.value = '1234';
          submit.focus();
        });
      }

      // Validation simple + état de chargement
      form.addEventListener('submit', function (e) {
        if (!email.value.trim() || !mdp.value) {
          e.preventDefault();
          (email.value.trim() ? mdp : email).focus();
          return;
        }
        submit.disabled = true;
        submit.textContent = 'Connexion en cours...';
      });

      // Retour arrière du navigateur : réactiver le bouton
      window.addEventListener('pageshow', function () {
        submit.disabled = false;
        submit.textContent = 'Se connecter';
      });
    })();
  </script>
</body>
</html>

<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="fr" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mon compte - UniTicket</title>
  <style>
    :root {
      --ink: #12263f; --ink-soft: #1c3858; --saffron: #f2b134;
      --bg: #eef2f6; --line: #d5dde6; --text: #1b2a3b; --muted: #5d6b7c;
      --danger: #b3261e; --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif; color: var(--text); background: var(--bg); }
    .page { max-width: 760px; margin: 0 auto; padding: 28px 20px 56px; }
    h1 { margin: 0 0 4px; font-size: 30px; letter-spacing: -.3px; color: var(--ink); }
    .sub { margin: 0 0 22px; color: var(--muted); }

    .alert { display: flex; gap: 10px; align-items: flex-start; border-radius: 10px; padding: 12px 14px; margin-bottom: 18px; font-size: 14.5px; }
    .alert svg { flex: none; margin-top: 2px; }
    .alert.ok { background: #e6f4ea; color: #1e6b34; border: 1px solid #b9dfc3; }
    .alert.err { background: #fdecea; color: var(--danger); border: 1px solid #f3c4c0; }

    .card { background: #fff; border: 1.5px solid var(--line); border-radius: 14px; padding: 22px; margin-bottom: 20px; box-shadow: 0 2px 10px rgba(18, 38, 63, .05); }
    .card h2 { margin: 0 0 4px; font-size: 18px; color: var(--ink); }
    .card .hint { margin: 0 0 18px; color: var(--muted); font-size: 14px; }

    .identity { display: flex; align-items: center; gap: 16px; flex-wrap: wrap; }
    .big-avatar {
      width: 64px; height: 64px; border-radius: 50%; background: var(--saffron); color: var(--ink);
      display: grid; place-items: center; font-size: 24px; font-weight: 700; text-transform: uppercase; flex: none;
    }
    .identity .name { font-size: 20px; font-weight: 700; color: var(--ink); }
    .badge { display: inline-block; margin-top: 4px; padding: 3px 12px; border-radius: 99px; background: #eef2f6; color: var(--ink); font-size: 13px; font-weight: 600; }
    .solde { margin-left: auto; text-align: right; }
    .solde small { display: block; color: var(--muted); font-size: 12.5px; text-transform: uppercase; letter-spacing: .6px; font-weight: 600; }
    .solde strong { font-size: 26px; color: var(--ink); }

    .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 14px; }
    .field { display: flex; flex-direction: column; gap: 6px; margin-bottom: 14px; }
    .field label { font-size: 14px; font-weight: 600; color: var(--ink); }
    .field input {
      height: 44px; padding: 0 14px; font: inherit; border: 1.5px solid var(--line); border-radius: 10px; background: #fff; width: 100%;
    }
    .field input:focus { outline: none; border-color: var(--focus); box-shadow: 0 0 0 3px rgba(37, 99, 235, .18); }
    .field small { color: var(--muted); font-size: 12.5px; }
    .pw { position: relative; }
    .pw input { padding-right: 78px; }
    .pw button {
      position: absolute; right: 6px; top: 50%; transform: translateY(-50%);
      font: inherit; font-size: 13px; font-weight: 600; color: var(--ink); background: #f3f6f9;
      border: 1px solid var(--line); border-radius: 6px; padding: 5px 10px; cursor: pointer;
    }
    .pw button:focus-visible { outline: 2px solid var(--focus); }
    #matchMsg { min-height: 18px; font-size: 13px; margin: -6px 0 10px; }
    #matchMsg.bad { color: var(--danger); }
    #matchMsg.good { color: #1e6b34; }

    .btn {
      display: inline-flex; align-items: center; justify-content: center; gap: 8px;
      font: inherit; font-weight: 600; font-size: 14.5px; line-height: 1;
      padding: 12px 20px; border-radius: 8px; border: 1.5px solid transparent; cursor: pointer; text-decoration: none;
      background: var(--ink); color: #fff; transition: background .15s;
    }
    .btn:hover { background: var(--ink-soft); }
    .btn:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }

    @media (max-width: 560px) {
      .grid { grid-template-columns: 1fr; gap: 0; }
      .solde { margin-left: 0; text-align: left; width: 100%; }
      h1 { font-size: 24px; }
    }
  </style>
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <h1>Mon compte</h1>
  <p class="sub">Gérez vos informations personnelles et votre mot de passe.</p>

  <c:if test="${not empty sessionScope.message}">
    <div class="alert ok" role="status">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polyline points="8 12 11 15 16 9"/></svg>
      <span><c:out value="${sessionScope.message}" /></span>
    </div>
    <c:remove var="message" scope="session" />
  </c:if>
  <c:if test="${not empty sessionScope.erreur}">
    <div class="alert err" role="alert">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
      <span><c:out value="${sessionScope.erreur}" /></span>
    </div>
    <c:remove var="erreur" scope="session" />
  </c:if>

  <%-- Résumé --%>
  <section class="card" aria-label="Résumé du compte">
    <div class="identity">
      <span class="big-avatar" aria-hidden="true"><c:out value="${initiales}" /></span>
      <div>
        <div class="name"><c:out value="${sessionScope.user.prenom}" /> <c:out value="${sessionScope.user.nom}" /></div>
        <span class="badge">
          <c:choose>
            <c:when test="${sessionScope.user.role == 'ETUDIANT'}">Étudiant</c:when>
            <c:when test="${sessionScope.user.role == 'AGENT'}">Agent du guichet</c:when>
            <c:otherwise>Responsable</c:otherwise>
          </c:choose>
        </span>
      </div>
      <c:if test="${sessionScope.user.role == 'ETUDIANT'}">
        <div class="solde">
          <small>Solde disponible</small>
          <strong><fmt:formatNumber value="${sessionScope.user.solde}" minFractionDigits="3" maxFractionDigits="3" /> DT</strong>
        </div>
      </c:if>
    </div>
  </section>

  <%-- Profil --%>
  <section class="card" aria-labelledby="h-profil">
    <h2 id="h-profil">Informations personnelles</h2>
    <p class="hint">Ces informations apparaissent sur vos tickets et dans l'en-tête.</p>
    <form method="post" action="${ctx}/compte">
      <input type="hidden" name="action" value="profil">
      <div class="grid">
        <div class="field">
          <label for="prenom">Prénom</label>
          <input type="text" id="prenom" name="prenom" required maxlength="50" autocomplete="given-name"
                 value="<c:out value='${sessionScope.user.prenom}' />">
        </div>
        <div class="field">
          <label for="nom">Nom</label>
          <input type="text" id="nom" name="nom" required maxlength="50" autocomplete="family-name"
                 value="<c:out value='${sessionScope.user.nom}' />">
        </div>
      </div>
      <button type="submit" class="btn">Enregistrer</button>
    </form>
  </section>

  <%-- Mot de passe --%>
  <section class="card" aria-labelledby="h-mdp">
    <h2 id="h-mdp">Mot de passe</h2>
    <p class="hint">Choisissez un mot de passe d'au moins 6 caractères.</p>
    <form method="post" action="${ctx}/compte" id="pwForm">
      <input type="hidden" name="action" value="motdepasse">
      <div class="field">
        <label for="ancien">Mot de passe actuel</label>
        <div class="pw">
          <input type="password" id="ancien" name="ancien" required autocomplete="current-password">
          <button type="button" data-toggle="ancien">Afficher</button>
        </div>
      </div>
      <div class="field">
        <label for="nouveau">Nouveau mot de passe</label>
        <div class="pw">
          <input type="password" id="nouveau" name="nouveau" required minlength="6" autocomplete="new-password">
          <button type="button" data-toggle="nouveau">Afficher</button>
        </div>
      </div>
      <div class="field">
        <label for="confirmation">Confirmer le nouveau mot de passe</label>
        <div class="pw">
          <input type="password" id="confirmation" name="confirmation" required minlength="6" autocomplete="new-password">
          <button type="button" data-toggle="confirmation">Afficher</button>
        </div>
      </div>
      <div id="matchMsg" aria-live="polite"></div>
      <button type="submit" class="btn">Changer le mot de passe</button>
    </form>
  </section>
</main>

<script>
  (function () {
    // Afficher / masquer les mots de passe
    var toggles = document.querySelectorAll('[data-toggle]');
    for (var i = 0; i < toggles.length; i++) {
      toggles[i].addEventListener('click', function () {
        var input = document.getElementById(this.getAttribute('data-toggle'));
        var show = input.type === 'password';
        input.type = show ? 'text' : 'password';
        this.textContent = show ? 'Masquer' : 'Afficher';
      });
    }

    // Vérification de la confirmation en direct
    var n = document.getElementById('nouveau');
    var c = document.getElementById('confirmation');
    var msg = document.getElementById('matchMsg');
    function check() {
      if (!c.value) { msg.textContent = ''; msg.className = ''; return true; }
      var ok = n.value === c.value;
      msg.textContent = ok ? 'Les mots de passe correspondent.' : 'Les mots de passe ne correspondent pas.';
      msg.className = ok ? 'good' : 'bad';
      return ok;
    }
    n.addEventListener('input', check);
    c.addEventListener('input', check);
    document.getElementById('pwForm').addEventListener('submit', function (e) {
      if (!check()) { e.preventDefault(); c.focus(); }
    });
  })();
</script>
</body>
</html>
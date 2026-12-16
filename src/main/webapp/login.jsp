<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Connexion - UniTicket</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css">
</head>
<body>
  <div class="shell">

    <%-- ============ Panneau de marque ============ --%>
    <aside class="brand">
      <div class="logo">
        <svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="#f2b134" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9a2 2 0 0 0 0 6v2a1 1 0 0 0 1 1h16a1 1 0 0 0 1-1v-2a2 2 0 0 1 0-6V7a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1z"/><line x1="14" y1="6" x2="14" y2="8"/><line x1="14" y1="11" x2="14" y2="13"/><line x1="14" y1="16" x2="14" y2="18"/></svg>
        <div>
          <div class="name">Uni<span>Ticket</span></div>
          <small>Mangez · Réservez · Payez</small>
        </div>
      </div>

      <div class="pitch">
        <h2>Vos repas du restaurant universitaire, sans file d'attente.</h2>
        <ul class="points">
          <li><span class="ok"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg></span>Consultez les menus de la semaine et réservez à l'avance, sans rien payer.</li>
          <li><span class="ok"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg></span>Présentez votre QR code au guichet : vous payez au moment du retrait.</li>
          <li><span class="ok"><svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg></span>Suivez vos tickets et votre solde en temps réel.</li>
        </ul>
      </div>

      <%-- Illustration décorative : ce n'est pas un vrai ticket --%>
      <div class="ticket" aria-hidden="true">
        <div class="t-head">
          <span class="t-name">Restaurant universitaire</span>
          <span class="t-meal">Déjeuner</span>
        </div>
        <div class="t-body">
          <div>
            <div class="t-code">TK7F3A9C21</div>
            <div class="t-foot">0,200 DT<span class="t-status">Réservé</span></div>
          </div>
          <svg class="t-qr" width="54" height="54" viewBox="0 0 7 7" shape-rendering="crispEdges" fill="currentColor"><path d="M0 0h3v3H0zM4 0h3v3H4zM0 4h3v3H0zM1 1h1v1H1zM5 1h1v1H5zM1 5h1v1H1zM4 4h1v1H4zM6 4h1v1H6zM5 5h1v1H5zM4 6h1v1H4zM6 6h1v1H6z" fill-rule="evenodd"/></svg>
        </div>
      </div>

      <div class="copy">Université de Gabès - Service de restauration universitaire</div>
    </aside>

    <%-- ============ Formulaire ============ --%>
    <main class="panel">
      <h1>Connexion</h1>
      <p class="sub">Entrez vos identifiants pour accéder à votre espace.</p>

      <c:if test="${param.inscrit == '1'}">
        <div class="success" role="status">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polyline points="8 12 11 15 16 9"/></svg>
          <span>Compte créé. Vous pouvez maintenant vous connecter.</span>
        </div>
      </c:if>

      <c:if test="${not empty erreur}">
        <div class="alert" role="alert" id="loginError">
          <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
          <span><c:out value="${erreur}" /></span>
        </div>
      </c:if>

      <form id="loginForm" action="${pageContext.request.contextPath}/login" method="post" novalidate>
        <div class="field">
          <label for="email">Adresse e-mail</label>
          <div class="control">
            <svg class="lead-ico" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2"/><polyline points="3 7 12 13 21 7"/></svg>
            <input type="email" id="email" name="email" placeholder="prenom.nom@uni.tn"
                   value="<c:out value='${param.email}' />" autocomplete="username" autofocus required>
          </div>
        </div>

        <div class="field">
          <label for="mdp">Mot de passe</label>
          <div class="control has-toggle">
            <svg class="lead-ico" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
            <input type="password" id="mdp" name="motDePasse" placeholder="Votre mot de passe"
                   autocomplete="current-password" required aria-describedby="capsHint">
            <button type="button" class="toggle" id="toggle" aria-label="Afficher le mot de passe" aria-pressed="false">
              <svg id="eyeOn" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
              <svg id="eyeOff" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" hidden><path d="M17.94 17.94A10.94 10.94 0 0 1 12 20C5 20 1 12 1 12a18.5 18.5 0 0 1 5.06-5.94"/><path d="M9.9 4.24A10.9 10.9 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"/><line x1="1" y1="1" x2="23" y2="23"/></svg>
            </button>
          </div>
          <p class="hint" id="capsHint" role="status" hidden>
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="12" y1="19" x2="12" y2="5"/><polyline points="5 12 12 5 19 12"/></svg>
            Le verrouillage des majuscules est activé.
          </p>
        </div>

        <button type="submit" class="submit" id="submit">Se connecter</button>
      </form>

      <p class="switch">Pas encore de compte ? <a href="${pageContext.request.contextPath}/register">Créer un compte</a></p>

      <%-- Comptes de démonstration : supprimer ce bloc avant la mise en production --%>
      <details class="demo">
        <summary>Comptes de démonstration</summary>
        <div class="demo-body">
          <p>Mot de passe : 1234. Cliquez pour remplir le formulaire.</p>
          <div class="chips">
            <button type="button" class="chip" data-email="etudiant@uni.tn">Étudiant</button>
            <button type="button" class="chip" data-email="agent@uni.tn">Agent du restaurant</button>
            <button type="button" class="chip" data-email="resp@uni.tn">Administrateur</button>
          </div>
        </div>
      </details>
    </main>
  </div>

  <script>
    (function () {
      var form = document.getElementById('loginForm');
      var email = document.getElementById('email');
      var mdp = document.getElementById('mdp');
      var toggle = document.getElementById('toggle');
      var eyeOn = document.getElementById('eyeOn');
      var eyeOff = document.getElementById('eyeOff');
      var submit = document.getElementById('submit');
      var caps = document.getElementById('capsHint');

      // Afficher / masquer le mot de passe
      toggle.addEventListener('click', function () {
        var visible = mdp.type === 'text';
        mdp.type = visible ? 'password' : 'text';
        eyeOn.hidden = !visible;
        eyeOff.hidden = visible;
        toggle.setAttribute('aria-pressed', String(!visible));
        toggle.setAttribute('aria-label', visible ? 'Afficher le mot de passe' : 'Masquer le mot de passe');
      });

      // Avertissement : verrouillage des majuscules
      function checkCaps(e) {
        if (e.getModifierState) { caps.hidden = !e.getModifierState('CapsLock'); }
      }
      mdp.addEventListener('keydown', checkCaps);
      mdp.addEventListener('keyup', checkCaps);
      mdp.addEventListener('blur', function () { caps.hidden = true; });

      // Comptes de démonstration : remplissent le formulaire
      var chips = document.querySelectorAll('.chip');
      for (var i = 0; i < chips.length; i++) {
        chips[i].addEventListener('click', function () {
          email.value = this.getAttribute('data-email');
          mdp.value = '1234';
          submit.focus();
        });
      }

      // Après une erreur, l'e-mail est conservé : on place le curseur sur le mot de passe
      if (email.value.trim() && document.getElementById('loginError')) { mdp.focus(); }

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

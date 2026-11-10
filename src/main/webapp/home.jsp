<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Accueil - UniTicket</title>
  <style>
    :root {
      --ink: #12263f;
      --ink-soft: #1c3858;
      --saffron: #f2b134;
      --bg: #eef2f6;
      --line: #d5dde6;
      --text: #1b2a3b;
      --muted: #5d6b7c;
      --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif;
      color: var(--text);
      background: var(--bg);
    }
    .page { max-width: 1100px; margin: 0 auto; padding: 28px 20px 48px; }

    /* ---------- Bandeau de bienvenue ---------- */
    .hero {
      background: var(--ink);
      color: #fff;
      border-radius: 14px;
      padding: 32px 36px;
      display: flex;
      justify-content: space-between;
      align-items: center;
      gap: 28px;
      flex-wrap: wrap;
      box-shadow: 0 10px 30px rgba(18, 38, 63, .18);
    }
    .hero h1 { margin: 0 0 8px; font-size: 30px; font-weight: 700; line-height: 1.2; }
    .hero p { margin: 0; color: #b9c6d6; line-height: 1.55; max-width: 52ch; }
    .balance {
      background: rgba(255, 255, 255, .07);
      border: 1px solid rgba(255, 255, 255, .16);
      border-left: 4px solid var(--saffron);
      border-radius: 10px;
      padding: 16px 24px;
      min-width: 210px;
    }
    .balance small { display: block; color: #b9c6d6; font-size: 14px; margin-bottom: 4px; }
    .balance strong { font-size: 32px; font-weight: 700; color: var(--saffron); white-space: nowrap; }

    /* ---------- Actions ---------- */
    h2.section { margin: 34px 0 14px; font-size: 19px; color: var(--ink); }
    .actions { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 16px; }
    .action {
      display: flex;
      gap: 16px;
      align-items: flex-start;
      padding: 20px;
      background: #fff;
      color: inherit;
      text-decoration: none;
      border: 1.5px solid var(--line);
      border-radius: 12px;
      transition: border-color .15s, box-shadow .15s;
    }
    .action:hover { border-color: var(--ink); box-shadow: 0 6px 18px rgba(18, 38, 63, .12); }
    .action:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .action .ico {
      flex: none;
      width: 46px;
      height: 46px;
      border-radius: 10px;
      display: grid;
      place-items: center;
      background: #e9eef5;
      color: var(--ink);
    }
    .action.primary { border-color: var(--saffron); }
    .action.primary .ico { background: var(--saffron); }
    .action h3 { margin: 2px 0 4px; font-size: 16.5px; color: var(--ink); }
    .action p { margin: 0; font-size: 14.5px; line-height: 1.45; color: var(--muted); }

    @media (max-width: 600px) {
      .page { padding: 16px 14px 32px; }
      .hero { padding: 24px 20px; }
      .hero h1 { font-size: 25px; }
      .balance { width: 100%; }
    }
  </style>
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">

  <section class="hero" aria-labelledby="titre">
    <div>
      <h1 id="titre">Bonjour, <c:out value="${user.prenom}" /></h1>
      <p>
        <c:choose>
          <c:when test="${user.role == 'ETUDIANT'}">Choisissez votre repas, réservez votre ticket et présentez son code au guichet.</c:when>
          <c:when test="${user.role == 'AGENT'}">Vérifiez et validez les tickets des étudiants au guichet.</c:when>
          <c:otherwise>Gérez les menus du restaurant et suivez les tickets réservés.</c:otherwise>
        </c:choose>
      </p>
    </div>

    <c:if test="${user.role == 'ETUDIANT'}">
      <div class="balance">
        <small>Solde disponible</small>
        <strong><fmt:formatNumber value="${user.solde}" minFractionDigits="3" maxFractionDigits="3" /> DT</strong>
      </div>
    </c:if>
  </section>

  <h2 class="section">Que souhaitez-vous faire ?</h2>

  <div class="actions">

    <%-- ===== Étudiant ===== --%>
    <c:if test="${user.role == 'ETUDIANT'}">
      <a class="action primary" href="${pageContext.request.contextPath}/menus">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3zm0 0v7"/></svg></span>
        <div><h3>Réserver un repas</h3><p>Consultez les menus à venir et réservez votre ticket.</p></div>
      </a>
      <a class="action" href="${pageContext.request.contextPath}/tickets">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9a2 2 0 0 0 0 6v2a1 1 0 0 0 1 1h16a1 1 0 0 0 1-1v-2a2 2 0 0 1 0-6V7a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1z"/><line x1="14" y1="6" x2="14" y2="8"/><line x1="14" y1="11" x2="14" y2="13"/><line x1="14" y1="16" x2="14" y2="18"/></svg></span>
        <div><h3>Mes tickets</h3><p>Retrouvez vos codes et le statut de vos réservations.</p></div>
      </a>
    </c:if>

    <%-- ===== Agent du guichet ===== --%>
    <c:if test="${user.role == 'AGENT'}">
      <a class="action primary" href="${pageContext.request.contextPath}/valider">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polyline points="8 12 11 15 16 9"/></svg></span>
        <div><h3>Valider un ticket</h3><p>Saisissez le code présenté par l'étudiant.</p></div>
      </a>
      <a class="action" href="${pageContext.request.contextPath}/tickets">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9a2 2 0 0 0 0 6v2a1 1 0 0 0 1 1h16a1 1 0 0 0 1-1v-2a2 2 0 0 1 0-6V7a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1z"/><line x1="14" y1="6" x2="14" y2="8"/><line x1="14" y1="11" x2="14" y2="13"/><line x1="14" y1="16" x2="14" y2="18"/></svg></span>
        <div><h3>Liste des tickets</h3><p>Consultez toutes les réservations et leur statut.</p></div>
      </a>
      <a class="action" href="${pageContext.request.contextPath}/menus">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3zm0 0v7"/></svg></span>
        <div><h3>Menus du jour</h3><p>Voyez ce qui est proposé aux étudiants.</p></div>
      </a>
    </c:if>

    <%-- ===== Responsable ===== --%>
    <c:if test="${user.role == 'RESPONSABLE'}">
      <a class="action primary" href="${pageContext.request.contextPath}/menus?action=nouveau">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg></span>
        <div><h3>Ajouter un menu</h3><p>Publiez un nouveau repas avec son prix et son quota.</p></div>
      </a>
      <a class="action" href="${pageContext.request.contextPath}/menus">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2"/><path d="M7 2v20"/><path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3zm0 0v7"/></svg></span>
        <div><h3>Gérer les menus</h3><p>Modifiez ou supprimez les menus à venir.</p></div>
      </a>
      <a class="action" href="${pageContext.request.contextPath}/tickets">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 9a2 2 0 0 0 0 6v2a1 1 0 0 0 1 1h16a1 1 0 0 0 1-1v-2a2 2 0 0 1 0-6V7a1 1 0 0 0-1-1H4a1 1 0 0 0-1 1z"/><line x1="14" y1="6" x2="14" y2="8"/><line x1="14" y1="11" x2="14" y2="13"/><line x1="14" y1="16" x2="14" y2="18"/></svg></span>
        <div><h3>Suivre les tickets</h3><p>Consultez toutes les réservations et leur statut.</p></div>
      </a>
      <a class="action" href="${pageContext.request.contextPath}/valider">
        <span class="ico"><svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><polyline points="8 12 11 15 16 9"/></svg></span>
        <div><h3>Valider un ticket</h3><p>Validez un ticket à partir de son code.</p></div>
      </a>
    </c:if>

  </div>
</main>
</body>
</html>

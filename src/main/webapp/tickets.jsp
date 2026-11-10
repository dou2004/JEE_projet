<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="fr" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><c:choose><c:when test="${user.role == 'ETUDIANT'}">Mes tickets</c:when><c:otherwise>Tickets</c:otherwise></c:choose> - UniTicket</title>
  <style>
    :root {
      --ink: #12263f; --ink-soft: #1c3858; --saffron: #f2b134;
      --bg: #eef2f6; --line: #d5dde6; --text: #1b2a3b; --muted: #5d6b7c;
      --ok: #1e6b34; --ok-bg: #d9f0e0; --warn: #7a5300; --warn-bg: #fdf0d0;
      --danger: #b3261e; --danger-bg: #fbdcd9; --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif; color: var(--text); background: var(--bg); }
    .page { max-width: 1100px; margin: 0 auto; padding: 28px 20px 56px; }
    .sr-only { position: absolute; left: -9999px; width: 1px; height: 1px; overflow: hidden; }
    svg.i { width: 16px; height: 16px; flex: none; }

    /* ---------- En-tête de page ---------- */
    .top { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; flex-wrap: wrap; margin-bottom: 22px; }
    .top h1 { margin: 0 0 4px; font-size: 30px; letter-spacing: -.3px; color: var(--ink); }
    .top p { margin: 0; color: var(--muted); }
    .top .actions { display: flex; gap: 10px; flex-wrap: wrap; }

    .btn {
      display: inline-flex; align-items: center; justify-content: center; gap: 8px;
      font: inherit; font-weight: 600; font-size: 14.5px; line-height: 1;
      padding: 11px 18px; border-radius: 8px; border: 1.5px solid transparent;
      cursor: pointer; text-decoration: none; transition: background .15s, border-color .15s, transform .05s;
    }
    .btn:active { transform: translateY(1px); }
    .btn:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .btn-primary { background: var(--ink); color: #fff; }
    .btn-primary:hover { background: var(--ink-soft); }
    .btn-accent { background: var(--saffron); color: var(--ink); }
    .btn-accent:hover { background: #e9a41f; }
    .btn-ghost { background: #fff; color: var(--ink); border-color: var(--line); }
    .btn-ghost:hover { border-color: var(--ink); }
    .btn-sm { padding: 7px 12px; font-size: 13px; }
    .btn-danger { color: var(--danger); border-color: #f3c4c0; }
    .btn-danger:hover { border-color: var(--danger); background: #fdecea; }
    .btn-danger-solid { background: var(--danger); color: #fff; }
    .btn-danger-solid:hover { background: #8f1e18; }

    .alert { display: flex; gap: 10px; align-items: flex-start; border-radius: 10px; padding: 12px 14px; margin-bottom: 18px; font-size: 14.5px; }
    .alert svg { flex: none; margin-top: 2px; }
    .alert.ok { background: #e6f4ea; color: var(--ok); border: 1px solid #b9dfc3; }
    .alert.err { background: #fdecea; color: var(--danger); border: 1px solid #f3c4c0; }

    /* ---------- Statuts ---------- */
    .status { display: inline-flex; align-items: center; gap: 6px; padding: 4px 12px 4px 10px; border-radius: 99px; font-size: 13px; font-weight: 600; white-space: nowrap; }
    .status::before { content: ""; width: 7px; height: 7px; border-radius: 50%; background: currentColor; }
    .st-RESERVE { background: var(--warn-bg); color: var(--warn); }
    .st-VALIDE { background: var(--ok-bg); color: var(--ok); }
    .st-ANNULE { background: var(--danger-bg); color: var(--danger); }

    /* ---------- Filtres (pastilles, vue étudiant) ---------- */
    .filters { display: flex; gap: 8px; flex-wrap: wrap; margin-bottom: 18px; }
    .chip {
      font: inherit; font-size: 14px; font-weight: 600; color: var(--ink);
      background: #fff; border: 1.5px solid var(--line); border-radius: 99px;
      padding: 7px 14px; cursor: pointer; display: inline-flex; gap: 8px; align-items: center;
    }
    .chip:hover { border-color: var(--ink); }
    .chip:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .chip .n { font-weight: 700; font-size: 12.5px; background: #eef2f6; border-radius: 99px; padding: 1px 8px; color: var(--muted); }
    .chip[aria-pressed="true"] { background: var(--ink); border-color: var(--ink); color: #fff; }
    .chip[aria-pressed="true"] .n { background: rgba(255, 255, 255, .18); color: #fff; }

    /* ---------- Vue étudiant : tickets ---------- */
    .tickets { display: grid; grid-template-columns: repeat(auto-fill, minmax(310px, 1fr)); gap: 22px; }
    .ticket {
      position: relative; background: #fff; border-radius: 14px; padding: 20px 20px 18px;
      box-shadow: 0 4px 16px rgba(18, 38, 63, .10); border-top: 5px solid var(--saffron);
      transition: box-shadow .15s, transform .15s;
    }
    .ticket:hover { box-shadow: 0 8px 24px rgba(18, 38, 63, .16); transform: translateY(-2px); }
    .ticket.used { border-top-color: #7fbf92; }
    .ticket.used, .ticket.cancelled { opacity: .78; }
    .ticket.cancelled { border-top-color: #e8b4af; }
    .ticket[hidden] { display: none; }
    .ticket .head { display: flex; justify-content: space-between; align-items: flex-start; gap: 10px; }
    .ticket .desc { font-size: 17px; font-weight: 600; color: var(--ink); margin: 0 0 4px; line-height: 1.3; }
    .ticket .date { display: flex; align-items: center; gap: 6px; font-size: 13.5px; color: var(--muted); }
    .perf { position: relative; margin: 16px -20px; border-top: 2px dashed var(--line); }
    .perf::before, .perf::after {
      content: ""; position: absolute; top: -11px; width: 20px; height: 20px;
      border-radius: 50%; background: var(--bg);
    }
    .perf::before { left: -10px; }
    .perf::after { right: -10px; }
    .ticket .label { font-size: 11.5px; text-transform: uppercase; letter-spacing: .8px; color: var(--muted); font-weight: 600; margin-bottom: 2px; }
    .ticket .code { font-family: Consolas, "Courier New", monospace; font-size: 24px; font-weight: 700; letter-spacing: 2px; color: var(--ink); }
    .ticket.cancelled .code { text-decoration: line-through; color: var(--muted); }
    .ticket .note { margin: 10px 0 0; font-size: 13px; color: var(--muted); }
    .ticket .tools { display: flex; align-items: center; gap: 8px; margin-top: 14px; flex-wrap: wrap; }
    .copy {
      display: inline-flex; align-items: center; gap: 6px;
      font: inherit; font-size: 13px; font-weight: 600; color: var(--ink); background: #f3f6f9;
      border: 1px solid var(--line); border-radius: 8px; padding: 8px 12px; cursor: pointer;
    }
    .copy:hover { border-color: var(--ink); }
    .copy:focus-visible { outline: 2px solid var(--focus); }

    .qr-box { margin-top: 14px; text-align: center; }
    .qr-box[hidden] { display: none; }
    .qr-img { display: inline-block; padding: 10px; background: #fff; border: 1.5px solid var(--line); border-radius: 10px; line-height: 0; }
    .qr-img img, .qr-img canvas { display: block; }
    .qr-hint { margin: 8px 0 0; font-size: 12.5px; color: var(--muted); }

    .no-result { display: none; background: #fff; border: 1.5px dashed var(--line); border-radius: 12px; padding: 28px 20px; text-align: center; color: var(--muted); }

    /* ---------- Vue personnel ---------- */
    .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 12px; margin-bottom: 18px; }
    .stat {
      font: inherit; text-align: left; cursor: pointer; background: #fff;
      border: 1.5px solid var(--line); border-left: 5px solid var(--c, var(--ink));
      border-radius: 12px; padding: 12px 16px; transition: box-shadow .15s, border-color .15s;
    }
    .stat:hover { box-shadow: 0 4px 14px rgba(18, 38, 63, .12); }
    .stat:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .stat strong { display: block; font-size: 28px; line-height: 1.1; color: var(--ink); }
    .stat span { font-size: 13.5px; color: var(--muted); font-weight: 600; }
    .stat[aria-pressed="true"] { border-color: var(--c, var(--ink)); box-shadow: 0 0 0 2px var(--c, var(--ink)) inset; }
    .stat.s-all { --c: var(--ink); }
    .stat.s-res { --c: var(--saffron); }
    .stat.s-val { --c: #3aa361; }
    .stat.s-ann { --c: var(--danger); }

    .toolbar { display: flex; gap: 12px; align-items: center; justify-content: space-between; flex-wrap: wrap; margin-bottom: 10px; }
    .searchbox { position: relative; flex: 1 1 280px; max-width: 400px; }
    .searchbox svg { position: absolute; left: 12px; top: 50%; transform: translateY(-50%); color: var(--muted); width: 18px; height: 18px; }
    .search {
      width: 100%; height: 44px; padding: 0 14px 0 40px; font: inherit;
      border: 1.5px solid var(--line); border-radius: 10px; background: #fff;
    }
    .search:focus { outline: none; border-color: var(--focus); box-shadow: 0 0 0 3px rgba(37, 99, 235, .18); }
    .count { font-size: 13.5px; color: var(--muted); margin: 0; }

    .table-wrap { background: #fff; border: 1.5px solid var(--line); border-radius: 14px; overflow-x: auto; box-shadow: 0 2px 10px rgba(18, 38, 63, .05); }
    table { width: 100%; border-collapse: collapse; min-width: 760px; }
    th, td { padding: 14px 16px; text-align: left; border-bottom: 1px solid #e6ebf1; font-size: 14.5px; vertical-align: middle; }
    th { background: #f3f6f9; color: var(--ink); font-weight: 600; white-space: nowrap; font-size: 13.5px; text-transform: uppercase; letter-spacing: .4px; }
    th .sort {
      font: inherit; font-weight: 600; color: inherit; background: none; border: 0; padding: 0;
      text-transform: inherit; letter-spacing: inherit;
      cursor: pointer; display: inline-flex; align-items: center; gap: 6px;
    }
    th .sort:focus-visible { outline: 2px solid var(--focus); outline-offset: 3px; border-radius: 3px; }
    th .sort::after { content: "\2195"; font-size: 12px; color: var(--muted); }
    th[aria-sort="ascending"] .sort::after { content: "\2191"; color: var(--ink); }
    th[aria-sort="descending"] .sort::after { content: "\2193"; color: var(--ink); }
    th.act, td.act { text-align: right; }
    tbody tr:last-child td { border-bottom: 0; }
    tbody tr:hover { background: #f8fafc; }
    tbody tr[data-status="ANNULE"] td:not(.act) { color: var(--muted); }
    td.code { font-family: Consolas, "Courier New", monospace; font-weight: 700; letter-spacing: 1px; color: var(--ink); }
    .who { display: flex; align-items: center; gap: 10px; }
    .avatar {
      width: 32px; height: 32px; border-radius: 50%; background: var(--ink); color: #fff;
      display: inline-flex; align-items: center; justify-content: center; font-size: 13px; font-weight: 700; flex: none;
    }
    td form { margin: 0; }
    #noMatch { display: none; padding: 28px; text-align: center; color: var(--muted); }

    .empty { background: #fff; border: 1.5px dashed var(--line); border-radius: 14px; padding: 44px 24px; text-align: center; color: var(--muted); }
    .empty h2 { margin: 0 0 6px; font-size: 19px; color: var(--ink); }
    .empty p { margin: 0 0 16px; }

    /* ---------- Boîte de dialogue d'annulation ---------- */
    dialog.dlg { border: 0; border-radius: 14px; padding: 0; max-width: 420px; width: calc(100% - 32px); box-shadow: 0 20px 50px rgba(18, 38, 63, .35); }
    dialog.dlg::backdrop { background: rgba(18, 38, 63, .5); }
    .dlg form { padding: 24px; }
    .dlg h2 { margin: 0 0 10px; font-size: 20px; color: var(--ink); }
    .dlg p { margin: 0 0 20px; color: var(--text); line-height: 1.5; }
    .dlg-actions { display: flex; justify-content: flex-end; gap: 10px; }

    /* ---------- Toast ---------- */
    #toast {
      position: fixed; left: 50%; bottom: 24px; transform: translate(-50%, 20px);
      background: var(--ink); color: #fff; padding: 10px 18px; border-radius: 99px;
      font-size: 14px; font-weight: 600; opacity: 0; pointer-events: none; transition: opacity .2s, transform .2s; z-index: 50;
    }
    #toast.show { opacity: 1; transform: translate(-50%, 0); }

    @media (max-width: 720px) {
      .page { padding: 16px 14px 40px; }
      .top h1 { font-size: 24px; }
      .searchbox { max-width: none; }
      /* tableau empilé en cartes sur mobile */
      table { min-width: 0; }
      thead { position: absolute; left: -9999px; }
      tbody tr { display: block; padding: 12px 14px; border-bottom: 1px solid var(--line); }
      tbody tr:last-child { border-bottom: 0; }
      tbody td { display: flex; justify-content: space-between; align-items: center; gap: 12px; border: 0; padding: 5px 0; text-align: right; }
      tbody td::before { content: attr(data-label); color: var(--muted); font-weight: 600; text-align: left; font-size: 13px; }
      td.act.no-act { display: none; }
      td.act { justify-content: flex-end; padding-top: 10px; }
      td.act::before { content: none; }
    }
    @media (prefers-reduced-motion: reduce) { * { transition: none !important; } }
    @media print {
      .top .actions, .filters, .stats, .toolbar, .copy, .qr-toggle, .act, header, nav, #toast { display: none !important; }
      .ticket { box-shadow: none; border: 1px solid #999; break-inside: avoid; }
    }
  </style>
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <div class="top">
    <div>
      <h1><c:choose><c:when test="${user.role == 'ETUDIANT'}">Mes tickets</c:when><c:otherwise>Tickets</c:otherwise></c:choose></h1>
      <p>
        <c:choose>
          <c:when test="${user.role == 'ETUDIANT'}">Présentez le QR code ou le code de votre ticket au guichet.</c:when>
          <c:otherwise>Toutes les réservations des étudiants.</c:otherwise>
        </c:choose>
      </p>
    </div>
    <div class="actions">
      <c:choose>
        <c:when test="${user.role == 'ETUDIANT'}">
          <a class="btn btn-primary" href="${pageContext.request.contextPath}/menus">Réserver un repas</a>
        </c:when>
        <c:otherwise>
          <a class="btn btn-accent" href="${pageContext.request.contextPath}/valider">
            <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg>
            Valider un ticket
          </a>
          <c:if test="${not empty tickets}">
            <button type="button" class="btn btn-ghost" id="exportCsv">
              <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
              Exporter en CSV
            </button>
          </c:if>
        </c:otherwise>
      </c:choose>
    </div>
  </div>

  <%-- Messages après une réservation / annulation --%>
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

  <%-- Compteurs par statut (utilisés par les deux vues) --%>
  <c:set var="nbReserve" value="0" />
  <c:set var="nbValide" value="0" />
  <c:set var="nbAnnule" value="0" />
  <c:forEach var="t" items="${tickets}">
    <c:if test="${t.statut == 'RESERVE'}"><c:set var="nbReserve" value="${nbReserve + 1}" /></c:if>
    <c:if test="${t.statut == 'VALIDE'}"><c:set var="nbValide" value="${nbValide + 1}" /></c:if>
    <c:if test="${t.statut == 'ANNULE'}"><c:set var="nbAnnule" value="${nbAnnule + 1}" /></c:if>
  </c:forEach>

  <c:choose>

    <%-- ============ Aucun ticket ============ --%>
    <c:when test="${empty tickets}">
      <div class="empty">
        <h2>Aucun ticket pour le moment</h2>
        <c:choose>
          <c:when test="${user.role == 'ETUDIANT'}">
            <p>Réservez un repas pour obtenir votre premier ticket.</p>
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/menus">Voir les menus</a>
          </c:when>
          <c:otherwise><p>Les réservations des étudiants apparaîtront ici.</p></c:otherwise>
        </c:choose>
      </div>
    </c:when>

    <%-- ============ Étudiant : cartes ============ --%>
    <c:when test="${user.role == 'ETUDIANT'}">
      <div class="filters" role="group" aria-label="Filtrer les tickets par statut">
        <button type="button" class="chip" data-filter="ALL" aria-pressed="true">Tous <span class="n">${tickets.size()}</span></button>
        <button type="button" class="chip" data-filter="RESERVE" aria-pressed="false">À utiliser <span class="n">${nbReserve}</span></button>
        <button type="button" class="chip" data-filter="VALIDE" aria-pressed="false">Utilisés <span class="n">${nbValide}</span></button>
        <c:if test="${nbAnnule > 0}">
          <button type="button" class="chip" data-filter="ANNULE" aria-pressed="false">Annulés <span class="n">${nbAnnule}</span></button>
        </c:if>
      </div>

      <div class="tickets" id="ticketList">
        <c:forEach var="t" items="${tickets}">
          <article class="ticket ${t.statut == 'VALIDE' ? 'used' : (t.statut == 'ANNULE' ? 'cancelled' : '')}" data-status="${t.statut}">
            <div class="head">
              <div>
                <p class="desc"><c:out value="${t.menuDescription}" /></p>
                <span class="date">
                  <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                  Réservé le <fmt:formatDate value="${t.dateReservation}" pattern="dd/MM/yyyy à HH:mm" />
                </span>
              </div>
              <span class="status st-${t.statut}">
                <c:choose>
                  <c:when test="${t.statut == 'RESERVE'}">Réservé</c:when>
                  <c:when test="${t.statut == 'VALIDE'}">Validé</c:when>
                  <c:otherwise>Annulé</c:otherwise>
                </c:choose>
              </span>
            </div>
            <div class="perf"></div>
            <div class="label">Code du ticket</div>
            <div class="code"><c:out value="${t.code}" /></div>
            <c:if test="${t.statut == 'VALIDE'}"><p class="note">Ticket utilisé au guichet.</p></c:if>
            <c:if test="${t.statut == 'ANNULE'}"><p class="note">Ticket annulé : le montant a été remboursé sur votre solde.</p></c:if>
            <c:if test="${t.statut == 'RESERVE'}">
              <div class="tools">
                <button type="button" class="copy" data-code="<c:out value='${t.code}' />">
                  <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/></svg>
                  <span class="t">Copier le code</span>
                </button>
                <button type="button" class="copy qr-toggle" aria-expanded="false" data-code="<c:out value='${t.code}' />">
                  <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/><path d="M14 14h3v3h-3zM20 14v3M14 20h3M20 20h1"/></svg>
                  <span class="t">Afficher le QR code</span>
                </button>
              </div>
              <div class="qr-box" hidden>
                <div class="qr-img"></div>
                <p class="qr-hint">Faites scanner ce code au guichet.</p>
              </div>
            </c:if>
          </article>
        </c:forEach>
      </div>
      <div class="no-result" id="noTicket" role="status">Aucun ticket dans cette catégorie.</div>
    </c:when>

    <%-- ============ Personnel : tableau ============ --%>
    <c:otherwise>
      <div class="stats" role="group" aria-label="Filtrer les tickets par statut">
        <button type="button" class="stat s-all" data-filter="ALL" aria-pressed="true"><strong>${tickets.size()}</strong><span>Tous les tickets</span></button>
        <button type="button" class="stat s-res" data-filter="RESERVE" aria-pressed="false"><strong>${nbReserve}</strong><span>À valider</span></button>
        <button type="button" class="stat s-val" data-filter="VALIDE" aria-pressed="false"><strong>${nbValide}</strong><span>Validés</span></button>
        <c:if test="${nbAnnule > 0}">
          <button type="button" class="stat s-ann" data-filter="ANNULE" aria-pressed="false"><strong>${nbAnnule}</strong><span>Annulés</span></button>
        </c:if>
      </div>

      <div class="toolbar">
        <div class="searchbox">
          <label for="search" class="sr-only">Rechercher un ticket</label>
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input type="search" id="search" class="search" placeholder="Rechercher par code, étudiant ou menu" autocomplete="off">
        </div>
        <p class="count" id="count" aria-live="polite"></p>
      </div>

      <div class="table-wrap">
        <table id="ticketTable">
          <thead>
            <tr>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="0">Code</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="1">Étudiant</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="2">Menu</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="3">Réservé le</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="4">Statut</button></th>
              <th scope="col" class="act">Actions</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="t" items="${tickets}">
              <fmt:formatDate value="${t.dateReservation}" pattern="yyyyMMddHHmmss" var="sortDate" />
              <tr data-status="${t.statut}">
                <td class="code" data-label="Code" data-v="<c:out value='${t.code}' />"><c:out value="${t.code}" /></td>
                <td data-label="Étudiant" data-v="<c:out value='${t.etudiantNom}' />">
                  <span class="who">
                    <span class="avatar" aria-hidden="true"><c:out value="${fn:toUpperCase(fn:substring(t.etudiantNom, 0, 1))}" /></span>
                    <span><c:out value="${t.etudiantNom}" /></span>
                  </span>
                </td>
                <td data-label="Menu" data-v="<c:out value='${t.menuDescription}' />"><c:out value="${t.menuDescription}" /></td>
                <td data-label="Réservé le" data-v="${sortDate}"><fmt:formatDate value="${t.dateReservation}" pattern="dd/MM/yyyy HH:mm" /></td>
                <td data-label="Statut" data-v="${t.statut}">
                  <span class="status st-${t.statut}">
                    <c:choose>
                      <c:when test="${t.statut == 'RESERVE'}">Réservé</c:when>
                      <c:when test="${t.statut == 'VALIDE'}">Validé</c:when>
                      <c:otherwise>Annulé</c:otherwise>
                    </c:choose>
                  </span>
                </td>
                <td class="act ${t.statut == 'RESERVE' ? '' : 'no-act'}">
                  <c:if test="${t.statut == 'RESERVE'}">
                    <button type="button" class="btn btn-ghost btn-sm btn-danger cancel-btn"
                            data-code="<c:out value='${t.code}' />" data-nom="<c:out value='${t.etudiantNom}' />">
                      <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                      Annuler
                    </button>
                  </c:if>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
        <div id="noMatch" role="status">Aucun ticket ne correspond à votre recherche.</div>
      </div>

      <%-- Confirmation d'annulation --%>
      <dialog id="cancelDialog" class="dlg" aria-labelledby="dlgTitle">
        <form method="post" action="${pageContext.request.contextPath}/annuler" id="cancelForm">
          <h2 id="dlgTitle">Annuler ce ticket ?</h2>
          <p>Le ticket <strong id="dlgCode"></strong> de <strong id="dlgNom"></strong> sera annulé et l'étudiant sera remboursé.</p>
          <input type="hidden" name="code" id="dlgInput">
          <div class="dlg-actions">
            <button type="button" class="btn btn-ghost" id="dlgBack">Retour</button>
            <button type="submit" class="btn btn-danger-solid">Annuler le ticket</button>
          </div>
        </form>
      </dialog>
    </c:otherwise>
  </c:choose>
</main>

<div id="toast" role="status" aria-live="polite"></div>

<%-- Bibliothèque de génération de QR code (vue étudiant) --%>
<c:if test="${user.role == 'ETUDIANT' and not empty tickets}">
  <script src="${pageContext.request.contextPath}/js/qrcode.js"></script>
</c:if>

<script>
  (function () {
    var current = 'ALL';

    /* ---------- Toast ---------- */
    var toastEl = document.getElementById('toast');
    var toastTimer;
    function toast(msg) {
      toastEl.textContent = msg;
      toastEl.classList.add('show');
      clearTimeout(toastTimer);
      toastTimer = setTimeout(function () { toastEl.classList.remove('show'); }, 1800);
    }

    /* ---------- Filtres par statut (pastilles ou cartes, communs aux deux vues) ---------- */
    var chips = document.querySelectorAll('[data-filter]');
    function setChips(value) {
      current = value;
      for (var i = 0; i < chips.length; i++) {
        chips[i].setAttribute('aria-pressed', chips[i].getAttribute('data-filter') === value ? 'true' : 'false');
      }
    }

    /* ---------- Vue étudiant ---------- */
    var list = document.getElementById('ticketList');
    if (list) {
      var cards = list.querySelectorAll('.ticket');
      var noTicket = document.getElementById('noTicket');

      var applyCards = function () {
        var shown = 0;
        for (var i = 0; i < cards.length; i++) {
          var ok = current === 'ALL' || cards[i].getAttribute('data-status') === current;
          cards[i].hidden = !ok;
          if (ok) { shown++; }
        }
        noTicket.style.display = shown === 0 ? 'block' : 'none';
      };
      for (var c = 0; c < chips.length; c++) {
        chips[c].addEventListener('click', function () {
          setChips(this.getAttribute('data-filter'));
          applyCards();
        });
      }

      // Copier le code
      var copyBtns = list.querySelectorAll('.copy:not(.qr-toggle)');
      var copyText = function (text, done) {
        if (navigator.clipboard && window.isSecureContext) {
          navigator.clipboard.writeText(text).then(done, function () {});
          return;
        }
        var ta = document.createElement('textarea');
        ta.value = text; ta.setAttribute('readonly', '');
        ta.style.position = 'fixed'; ta.style.opacity = '0';
        document.body.appendChild(ta); ta.select();
        try { if (document.execCommand('copy')) { done(); } } catch (e) {}
        document.body.removeChild(ta);
      };
      for (var i = 0; i < copyBtns.length; i++) {
        copyBtns[i].addEventListener('click', function () {
          var btn = this;
          var label = btn.querySelector('.t');
          copyText(btn.getAttribute('data-code'), function () {
            label.textContent = 'Code copié';
            toast('Code copié dans le presse-papiers');
            setTimeout(function () { label.textContent = 'Copier le code'; }, 1800);
          });
        });
      }

      // QR code (généré à la demande)
      var drawQr = function (target, text) {
        try {
          if (typeof QRCode === 'function') {                 // type davidshimjs
            new QRCode(target, { text: text, width: 168, height: 168, correctLevel: QRCode.CorrectLevel ? QRCode.CorrectLevel.M : 0 });
            return true;
          }
          if (typeof qrcode === 'function') {                 // type qrcode-generator
            var qr = qrcode(0, 'M'); qr.addData(text); qr.make();
            target.innerHTML = qr.createImgTag(5, 0);
            return true;
          }
        } catch (e) {}
        return false;
      };
      var qrBtns = list.querySelectorAll('.qr-toggle');
      for (var q = 0; q < qrBtns.length; q++) {
        qrBtns[q].addEventListener('click', function () {
          var btn = this;
          var label = btn.querySelector('.t');
          var box = btn.closest('.ticket').querySelector('.qr-box');
          var img = box.querySelector('.qr-img');
          var open = box.hidden;
          if (open && !img.hasChildNodes()) {
            if (!drawQr(img, btn.getAttribute('data-code'))) {
              img.textContent = 'QR code indisponible. Utilisez le code ci-dessus.';
            }
          }
          box.hidden = !open;
          btn.setAttribute('aria-expanded', open ? 'true' : 'false');
          label.textContent = open ? 'Masquer le QR code' : 'Afficher le QR code';
        });
      }
    }

    /* ---------- Vue personnel ---------- */
    var table = document.getElementById('ticketTable');
    if (table) {
      var search = document.getElementById('search');
      var tbody = table.tBodies[0];
      var none = document.getElementById('noMatch');
      var countEl = document.getElementById('count');
      var total = tbody.rows.length;
      var DATA_COLS = 5; // Code, Étudiant, Menu, Réservé le, Statut (hors colonne Actions)

      var applyRows = function () {
        var q = search.value.trim().toLowerCase();
        var visible = 0;
        for (var i = 0; i < tbody.rows.length; i++) {
          var r = tbody.rows[i];
          var okStatus = current === 'ALL' || r.getAttribute('data-status') === current;
          var txt = '';
          for (var k = 0; k < DATA_COLS; k++) { txt += ' ' + r.cells[k].textContent; }
          var okText = q === '' || txt.toLowerCase().indexOf(q) !== -1;
          var ok = okStatus && okText;
          r.style.display = ok ? '' : 'none';
          if (ok) { visible++; }
        }
        none.style.display = visible === 0 ? 'block' : 'none';
        countEl.textContent = visible + ' ticket' + (visible > 1 ? 's' : '') + ' affiché' + (visible > 1 ? 's' : '') + ' sur ' + total;
      };

      for (var c = 0; c < chips.length; c++) {
        chips[c].addEventListener('click', function () {
          setChips(this.getAttribute('data-filter'));
          applyRows();
        });
      }
      search.addEventListener('input', applyRows);

      // Tri par colonne
      var heads = table.tHead.rows[0].cells;
      var sortBtns = table.querySelectorAll('.sort');
      for (var s = 0; s < sortBtns.length; s++) {
        sortBtns[s].addEventListener('click', function () {
          var col = parseInt(this.getAttribute('data-col'), 10);
          var th = heads[col];
          var dir = th.getAttribute('aria-sort') === 'ascending' ? 'descending' : 'ascending';
          for (var h = 0; h < heads.length; h++) { heads[h].setAttribute('aria-sort', 'none'); }
          th.setAttribute('aria-sort', dir);
          var rows = Array.prototype.slice.call(tbody.rows);
          rows.sort(function (a, b) {
            var x = a.cells[col].getAttribute('data-v') || '';
            var y = b.cells[col].getAttribute('data-v') || '';
            var cmp = col === 3 ? (parseFloat(x) - parseFloat(y)) : x.localeCompare(y, 'fr', { sensitivity: 'base', numeric: true });
            return dir === 'ascending' ? cmp : -cmp;
          });
          for (var i = 0; i < rows.length; i++) { tbody.appendChild(rows[i]); }
        });
      }

      // Annulation avec boîte de confirmation
      var dlg = document.getElementById('cancelDialog');
      var form = document.getElementById('cancelForm');
      var cancelBtns = table.querySelectorAll('.cancel-btn');
      for (var b = 0; b < cancelBtns.length; b++) {
        cancelBtns[b].addEventListener('click', function () {
          var code = this.getAttribute('data-code');
          var nom = this.getAttribute('data-nom');
          document.getElementById('dlgInput').value = code;
          if (typeof dlg.showModal === 'function') {
            document.getElementById('dlgCode').textContent = code;
            document.getElementById('dlgNom').textContent = nom;
            dlg.showModal();
          } else if (window.confirm('Annuler le ticket ' + code + ' ? L\u2019étudiant sera remboursé.')) {
            form.submit();
          }
        });
      }
      document.getElementById('dlgBack').addEventListener('click', function () { dlg.close(); });
      dlg.addEventListener('click', function (e) { if (e.target === dlg) { dlg.close(); } });

      // Export CSV des lignes affichées (sans la colonne Actions)
      var exportBtn = document.getElementById('exportCsv');
      if (exportBtn) {
        exportBtn.addEventListener('click', function () {
          var esc = function (v) { return '"' + String(v).replace(/"/g, '""') + '"'; };
          var lines = [['Code', 'Étudiant', 'Menu', 'Réservé le', 'Statut'].map(esc).join(';')];
          for (var i = 0; i < tbody.rows.length; i++) {
            var r = tbody.rows[i];
            if (r.style.display === 'none') { continue; }
            var cells = [];
            for (var j = 0; j < DATA_COLS; j++) {
              var cell = r.cells[j];
              // pour la colonne Étudiant, on ne garde que le nom (sans l'initiale de l'avatar)
              var txt = j === 1 ? (cell.getAttribute('data-v') || '') : cell.textContent;
              cells.push(esc(txt.replace(/\s+/g, ' ').trim()));
            }
            lines.push(cells.join(';'));
          }
          var blob = new Blob(['\uFEFF' + lines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
          var a = document.createElement('a');
          a.href = URL.createObjectURL(blob);
          a.download = 'tickets.csv';
          document.body.appendChild(a); a.click(); document.body.removeChild(a);
          setTimeout(function () { URL.revokeObjectURL(a.href); }, 1000);
          toast('Export CSV téléchargé');
        });
      }

      // La recherche ne doit pas indexer l'initiale de l'avatar : on la retire du texte indexé
      applyRows();
    }
  })();
</script>
</body>
</html>
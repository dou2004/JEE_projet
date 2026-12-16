<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="fr" />
<jsp:useBean id="now" class="java.util.Date" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Accueil - UniTicket</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/uniticket.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/menus.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/home.css">
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page wide">

  <%-- ===== Bienvenue (bandeau compact) ===== --%>
  <section class="welcome" aria-labelledby="titre">
    <div>
      <p class="date"><fmt:formatDate value="${now}" pattern="EEEE d MMMM yyyy" /></p>
      <h1 id="titre">Bonjour, <c:out value="${user.prenom}" /></h1>
    </div>
    <c:if test="${user.role == 'ETUDIANT'}">
      <a class="wallet" href="${pageContext.request.contextPath}/compte" aria-label="Solde disponible, ouvrir mon compte">
        <small>Solde disponible</small>
        <strong><fmt:formatNumber value="${user.solde}" minFractionDigits="3" maxFractionDigits="3" /> DT</strong>
      </a>
    </c:if>
  </section>

  <div class="home-grid">

    <%-- ===== Repas : menu du jour + navigation hebdomadaire ===== --%>
    <section aria-labelledby="h-menu">
      <div class="section-head">
        <h2 id="h-menu">Au menu du restaurant</h2>
        <c:if test="${user.role != 'ETUDIANT'}"><a href="${pageContext.request.contextPath}/menus">Page des menus</a></c:if>
      </div>
      <%@ include file="menu-board.jspf" %>
    </section>

    <%-- ===== Colonne latérale ===== --%>
    <aside aria-label="Informations">
      <c:choose>
        <c:when test="${user.role == 'ETUDIANT'}">
          <div class="section-head"><h2>Mes réservations</h2></div>
          <div class="panel">
            <c:choose>
              <c:when test="${tickets == null}">
                <p class="panel-empty">Retrouvez toutes vos réservations et leurs QR codes sur la page Mes tickets.</p>
              </c:when>
              <c:when test="${empty tickets}">
                <p class="panel-empty">Aucune réservation pour le moment. Choisissez un repas dans le menu pour obtenir votre premier ticket.</p>
              </c:when>
              <c:otherwise>
                <c:forEach var="t" items="${tickets}" begin="0" end="3">
                  <div class="mini-ticket">
                    <div class="top-row">
                      <strong><c:out value="${t.menuDescription}" /></strong>
                      <span class="status st-${t.statut}">
                        <c:choose>
                          <c:when test="${t.statut == 'RESERVE'}">Réservé</c:when>
                          <c:when test="${t.statut == 'VALIDE'}">Validé</c:when>
                          <c:when test="${t.statut == 'EXPIRE'}">Expiré</c:when>
                          <c:otherwise>Annulé</c:otherwise>
                        </c:choose>
                      </span>
                    </div>
                    <div class="meta">
                      <code><c:out value="${t.code}" /></code>
                      <span>Retrait le <fmt:formatDate value="${t.dateMenu}" pattern="dd/MM/yyyy" /></span>
                    </div>
                  </div>
                </c:forEach>
              </c:otherwise>
            </c:choose>
            <div class="panel-foot">
              <a class="btn btn-primary btn-block" href="${pageContext.request.contextPath}/tickets">Voir tous mes tickets</a>
            </div>
          </div>
        </c:when>

        <c:otherwise>
          <div class="section-head"><h2>Accès rapides</h2></div>
          <div class="panel quick">
            <a href="${pageContext.request.contextPath}/valider">Valider un ticket</a>
            <a href="${pageContext.request.contextPath}/tickets">Liste des tickets</a>
            <c:if test="${user.role == 'RESPONSABLE'}">
              <a href="${pageContext.request.contextPath}/menus?action=nouveau">Ajouter un menu</a>
              <a href="${pageContext.request.contextPath}/menus">Gérer les menus</a>
            </c:if>
          </div>
        </c:otherwise>
      </c:choose>
    </aside>

  </div>
</main>
</body>
</html>

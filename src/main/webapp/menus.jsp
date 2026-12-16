<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="fr" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Menus - UniTicket</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/uniticket.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/menus.css">
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <div class="page-top">
    <div>
      <h1>Menus à venir</h1>
      <p>
        <c:choose>
          <c:when test="${user.role == 'ETUDIANT'}">Choisissez un jour, puis réservez votre ticket.</c:when>
          <c:when test="${user.role == 'RESPONSABLE'}">Ajoutez, modifiez ou supprimez les menus proposés.</c:when>
          <c:otherwise>Repas proposés aux étudiants.</c:otherwise>
        </c:choose>
      </p>
    </div>
    <c:if test="${user.role == 'RESPONSABLE'}">
      <a class="btn btn-primary" href="${pageContext.request.contextPath}/menus?action=nouveau">+ Ajouter un menu</a>
    </c:if>
  </div>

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

  <c:set var="boardManage" value="${user.role == 'RESPONSABLE'}" />
  <%@ include file="menu-board.jspf" %>
</main>
</body>
</html>

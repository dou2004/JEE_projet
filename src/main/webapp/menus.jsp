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
  <style>
    :root {
      --ink: #12263f; --ink-soft: #1c3858; --saffron: #f2b134;
      --bg: #eef2f6; --line: #d5dde6; --text: #1b2a3b; --muted: #5d6b7c;
      --danger: #b3261e; --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif; color: var(--text); background: var(--bg); }
    .page { max-width: 1100px; margin: 0 auto; padding: 28px 20px 48px; }

    .top { display: flex; justify-content: space-between; align-items: flex-end; gap: 16px; flex-wrap: wrap; margin-bottom: 8px; }
    .top h1 { margin: 0 0 4px; font-size: 28px; color: var(--ink); }
    .top p { margin: 0; color: var(--muted); }

    .btn {
      display: inline-flex; align-items: center; justify-content: center; gap: 6px;
      font: inherit; font-weight: 600; font-size: 14.5px; line-height: 1;
      padding: 11px 18px; border-radius: 8px; border: 1.5px solid transparent;
      cursor: pointer; text-decoration: none; transition: background .15s, border-color .15s;
    }
    .btn:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .btn-primary { background: var(--ink); color: #fff; }
    .btn-primary:hover { background: var(--ink-soft); }
    .btn-primary:disabled { opacity: .7; cursor: wait; }
    .btn-light { background: #fff; color: var(--ink); border-color: var(--line); }
    .btn-light:hover { border-color: var(--ink); }
    .btn-danger { background: #fff; color: var(--danger); border-color: #efc2be; }
    .btn-danger:hover { background: #fdecea; border-color: var(--danger); }
    .btn-sm { padding: 8px 14px; font-size: 13.5px; }

    .day { margin: 30px 0 10px; font-size: 17px; font-weight: 700; color: var(--ink); }
    .day::first-letter { text-transform: uppercase; }

    .menu {
      display: flex; align-items: center; gap: 18px;
      background: #fff; border: 1.5px solid var(--line); border-radius: 12px;
      padding: 16px 20px; margin-bottom: 10px;
    }
    .badge {
      flex: none; min-width: 92px; text-align: center;
      padding: 6px 12px; border-radius: 99px; font-size: 13.5px; font-weight: 600;
    }
    .badge.DEJEUNER { background: #fdf0d0; color: #7a5300; }
    .badge.DINER { background: #dfe8f5; color: #1c3858; }
    .menu .info { flex: 1; min-width: 0; }
    .menu .info strong { display: block; font-size: 16.5px; color: var(--ink); margin-bottom: 2px; }
    .menu .info span { font-size: 14px; color: var(--muted); }
    .menu .prix { flex: none; font-size: 18px; font-weight: 700; color: var(--ink); white-space: nowrap; }
    .menu .actions { flex: none; display: flex; gap: 8px; align-items: center; }
    .menu form { margin: 0; }

    .empty { background: #fff; border: 1.5px dashed var(--line); border-radius: 12px; padding: 40px 24px; text-align: center; color: var(--muted); }
    .empty h2 { margin: 0 0 6px; font-size: 18px; color: var(--ink); }
    .empty p { margin: 0 0 16px; }

    @media (max-width: 700px) {
      .page { padding: 16px 14px 32px; }
      .menu { flex-wrap: wrap; gap: 10px 14px; }
      .menu .info { flex: 1 1 100%; order: 2; }
      .menu .badge { order: 1; }
      .menu .prix { order: 1; margin-left: auto; }
      .menu .actions { order: 3; flex: 1 1 100%; }
      .menu .actions .btn, .menu .actions form { flex: 1; }
      .menu .actions form .btn { width: 100%; }
    }
  </style>
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <div class="top">
    <div>
      <h1>Menus à venir</h1>
      <p>
        <c:choose>
          <c:when test="${user.role == 'ETUDIANT'}">Choisissez un repas et réservez votre ticket.</c:when>
          <c:when test="${user.role == 'RESPONSABLE'}">Ajoutez, modifiez ou supprimez les menus proposés.</c:when>
          <c:otherwise>Repas proposés aux étudiants.</c:otherwise>
        </c:choose>
      </p>
    </div>
    <c:if test="${user.role == 'RESPONSABLE'}">
      <a class="btn btn-primary" href="${pageContext.request.contextPath}/menus?action=nouveau">+ Ajouter un menu</a>
    </c:if>
  </div>

  <c:choose>
    <c:when test="${empty menus}">
      <div class="empty" style="margin-top:24px">
        <h2>Aucun menu à venir</h2>
        <c:choose>
          <c:when test="${user.role == 'RESPONSABLE'}">
            <p>Publiez le premier menu pour que les étudiants puissent réserver.</p>
            <a class="btn btn-primary" href="${pageContext.request.contextPath}/menus?action=nouveau">Ajouter un menu</a>
          </c:when>
          <c:otherwise><p>Revenez plus tard : les menus sont publiés par le responsable.</p></c:otherwise>
        </c:choose>
      </div>
    </c:when>

    <c:otherwise>
      <%-- Les menus arrivent triés par date : on affiche un titre à chaque nouveau jour --%>
      <c:forEach var="m" items="${menus}">
        <c:if test="${m.dateMenu != prevDate}">
          <h2 class="day"><fmt:formatDate value="${m.dateMenu}" pattern="EEEE d MMMM yyyy" /></h2>
        </c:if>
        <c:set var="prevDate" value="${m.dateMenu}" />

        <article class="menu">
          <span class="badge ${m.typeRepas}">
            <c:choose><c:when test="${m.typeRepas == 'DEJEUNER'}">Déjeuner</c:when><c:otherwise>Dîner</c:otherwise></c:choose>
          </span>

          <div class="info">
            <strong><c:out value="${m.description}" /></strong>
            <span>${m.quota} places</span>
          </div>

          <div class="prix"><fmt:formatNumber value="${m.prix}" minFractionDigits="3" maxFractionDigits="3" /> DT</div>

          <c:if test="${user.role == 'ETUDIANT' || user.role == 'RESPONSABLE'}">
            <div class="actions">
              <c:if test="${user.role == 'ETUDIANT'}">
                <form class="reserve" action="${pageContext.request.contextPath}/tickets" method="post">
                  <input type="hidden" name="menuId" value="${m.id}">
                  <button class="btn btn-primary btn-sm" type="submit">Réserver</button>
                </form>
              </c:if>
              <c:if test="${user.role == 'RESPONSABLE'}">
                <a class="btn btn-light btn-sm" href="${pageContext.request.contextPath}/menus?action=modifier&amp;id=${m.id}">Modifier</a>
                <a class="btn btn-danger btn-sm" href="${pageContext.request.contextPath}/menus?action=supprimer&amp;id=${m.id}"
                   onclick="return confirm('Supprimer ce menu ? Les tickets réservés pour ce menu seront aussi supprimés.')">Supprimer</a>
              </c:if>
            </div>
          </c:if>
        </article>
      </c:forEach>
    </c:otherwise>
  </c:choose>
</main>

<script>
  (function () {
    var forms = document.querySelectorAll('form.reserve');
    for (var i = 0; i < forms.length; i++) {
      forms[i].addEventListener('submit', function () {
        var b = this.querySelector('button');
        b.disabled = true;
        b.textContent = 'Réservation...';
      });
    }
    window.addEventListener('pageshow', function () {
      var bs = document.querySelectorAll('form.reserve button');
      for (var i = 0; i < bs.length; i++) { bs[i].disabled = false; bs[i].textContent = 'Réserver'; }
    });
  })();
</script>
</body>
</html>

<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><c:choose><c:when test="${not empty menu}">Modifier le menu</c:when><c:otherwise>Nouveau menu</c:otherwise></c:choose> - UniTicket</title>
  <style>
    :root {
      --ink: #12263f; --ink-soft: #1c3858; --saffron: #f2b134;
      --bg: #eef2f6; --line: #d5dde6; --text: #1b2a3b; --muted: #5d6b7c; --focus: #2563eb;
    }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: "Segoe UI", system-ui, -apple-system, Roboto, Arial, sans-serif; color: var(--text); background: var(--bg); }
    .page { max-width: 640px; margin: 0 auto; padding: 28px 20px 48px; }
    .back { display: inline-block; margin-bottom: 14px; color: var(--muted); text-decoration: none; font-size: 14.5px; }
    .back:hover { color: var(--ink); text-decoration: underline; }
    .back:focus-visible { outline: 2px solid var(--focus); outline-offset: 2px; border-radius: 4px; }

    .card { background: #fff; border-radius: 14px; padding: 32px 34px; box-shadow: 0 10px 30px rgba(18, 38, 63, .1); border-top: 4px solid var(--saffron); }
    .card h1 { margin: 0 0 4px; font-size: 26px; color: var(--ink); }
    .card .sub { margin: 0 0 24px; color: var(--muted); }

    .row { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
    .field { margin-bottom: 18px; }
    .field label { display: block; margin-bottom: 6px; font-weight: 600; font-size: 14.5px; }
    .field input, .field select {
      width: 100%; height: 46px; padding: 0 14px; font: inherit; color: var(--text);
      background: #fff; border: 1.5px solid var(--line); border-radius: 8px;
      transition: border-color .15s, box-shadow .15s;
    }
    .field input:hover, .field select:hover { border-color: #b8c4d1; }
    .field input:focus, .field select:focus { outline: none; border-color: var(--focus); box-shadow: 0 0 0 3px rgba(37, 99, 235, .18); }
    .hint { margin: 6px 0 0; font-size: 12.5px; color: var(--muted); }

    .buttons { display: flex; gap: 12px; margin-top: 8px; }
    .btn {
      display: inline-flex; align-items: center; justify-content: center;
      font: inherit; font-weight: 600; font-size: 15px; height: 46px; padding: 0 24px;
      border-radius: 8px; border: 1.5px solid transparent; cursor: pointer; text-decoration: none;
      transition: background .15s, border-color .15s;
    }
    .btn:focus-visible { outline: 3px solid var(--focus); outline-offset: 2px; }
    .btn-primary { background: var(--ink); color: #fff; flex: 1; }
    .btn-primary:hover { background: var(--ink-soft); }
    .btn-primary:disabled { opacity: .7; cursor: wait; }
    .btn-light { background: #fff; color: var(--ink); border-color: var(--line); }
    .btn-light:hover { border-color: var(--ink); }

    @media (max-width: 520px) {
      .page { padding: 16px 14px 32px; }
      .card { padding: 24px 20px; }
      .row { grid-template-columns: 1fr; gap: 0; }
      .buttons { flex-direction: column-reverse; }
    }
  </style>
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <a class="back" href="${pageContext.request.contextPath}/menus">Retour aux menus</a>

  <div class="card">
    <h1><c:choose><c:when test="${not empty menu}">Modifier le menu</c:when><c:otherwise>Nouveau menu</c:otherwise></c:choose></h1>
    <p class="sub">
      <c:choose>
        <c:when test="${not empty menu}">Mettez à jour les informations du repas.</c:when>
        <c:otherwise>Renseignez le repas à proposer aux étudiants.</c:otherwise>
      </c:choose>
    </p>

    <form id="menuForm" action="${pageContext.request.contextPath}/menus" method="post">
      <input type="hidden" name="id" value="${menu.id}">

      <div class="row">
        <div class="field">
          <label for="dateMenu">Date</label>
          <input type="date" id="dateMenu" name="dateMenu" value="${menu.dateMenu}" required>
        </div>
        <div class="field">
          <label for="typeRepas">Type de repas</label>
          <select id="typeRepas" name="typeRepas">
            <option value="DEJEUNER" ${menu.typeRepas == 'DEJEUNER' ? 'selected' : ''}>Déjeuner</option>
            <option value="DINER" ${menu.typeRepas == 'DINER' ? 'selected' : ''}>Dîner</option>
          </select>
        </div>
      </div>

      <div class="field">
        <label for="description">Description</label>
        <input type="text" id="description" name="description" maxlength="255"
               placeholder="Ex. : Couscous poulet, salade, fruit"
               value="<c:out value='${menu.description}'/>" required>
      </div>

      <div class="row">
        <div class="field">
          <label for="prix">Prix (DT)</label>
          <input type="number" id="prix" name="prix" step="0.001" min="0"
                 value="${empty menu ? '0.200' : menu.prix}" required>
        </div>
        <div class="field">
          <label for="quota">Nombre de places</label>
          <input type="number" id="quota" name="quota" min="1"
                 value="${empty menu ? '100' : menu.quota}" required>
          <p class="hint">Les réservations s'arrêtent quand le quota est atteint.</p>
        </div>
      </div>

      <div class="buttons">
        <a class="btn btn-light" href="${pageContext.request.contextPath}/menus">Annuler</a>
        <button type="submit" class="btn btn-primary" id="save">Enregistrer le menu</button>
      </div>
    </form>
  </div>
</main>

<script>
  (function () {
    var form = document.getElementById('menuForm');
    var save = document.getElementById('save');
    form.addEventListener('submit', function () {
      if (form.checkValidity()) { save.disabled = true; save.textContent = 'Enregistrement...'; }
    });
    window.addEventListener('pageshow', function () {
      save.disabled = false; save.textContent = 'Enregistrer le menu';
    });
  })();
</script>
</body>
</html>

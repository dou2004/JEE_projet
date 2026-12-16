<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="fr" />
<c:set var="editing" value="${not empty menu and menu.id > 0}" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title><c:choose><c:when test="${editing}">Modifier le menu</c:when><c:otherwise>Nouveau menu</c:otherwise></c:choose> - UniTicket</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/uniticket.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/menus.css">
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <h1 class="sr-only"><c:choose><c:when test="${editing}">Modifier le menu</c:when><c:otherwise>Nouveau menu</c:otherwise></c:choose></h1>
  <div class="page-top">
    <p class="lead"><c:choose><c:when test="${editing}">Mettez à jour les informations du repas.</c:when><c:otherwise>Renseignez le repas à proposer aux étudiants.</c:otherwise></c:choose></p>
    <a class="btn btn-light" href="${pageContext.request.contextPath}/menus">Retour aux menus</a>
  </div>

  <c:if test="${not empty erreur}">
    <div class="alert err" role="alert">
      <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
      <span><c:out value="${erreur}" /></span>
    </div>
  </c:if>

  <form class="menu-form" id="menuForm" method="post" action="${pageContext.request.contextPath}/menus" enctype="multipart/form-data">
    <c:if test="${editing}"><input type="hidden" name="id" value="${menu.id}"></c:if>

    <section class="fcard" aria-labelledby="t-info">
      <h2 class="fcard-title" id="t-info">Informations du repas</h2>

      <div class="frow">
        <div class="ffield">
          <label for="dateMenu">Date du repas</label>
          <input type="date" id="dateMenu" name="dateMenu" required value="${menu.dateMenu}">
        </div>
        <div class="ffield">
          <label for="typeRepas">Type de repas</label>
          <select id="typeRepas" name="typeRepas" required>
            <option value="DEJEUNER" ${menu.typeRepas == 'DINER' ? '' : 'selected'}>Déjeuner</option>
            <option value="DINER" ${menu.typeRepas == 'DINER' ? 'selected' : ''}>Dîner</option>
          </select>
        </div>
      </div>

      <div class="ffield">
        <label for="description">Nom et description du repas</label>
        <input type="text" id="description" name="description" maxlength="255" required placeholder="Ex. : Couscous poulet, salade, fruit"
               value="<c:out value='${menu.description}' />">
      </div>

      <div class="frow">
        <div class="ffield">
          <label for="prix">Prix (DT)</label>
          <input type="number" id="prix" name="prix" required min="0" step="0.001" inputmode="decimal" value="${empty menu ? '0.200' : menu.prix}">
        </div>
        <div class="ffield">
          <label for="quota">Nombre de places</label>
          <input type="number" id="quota" name="quota" required min="1" step="1" inputmode="numeric" value="${empty menu ? '100' : menu.quota}">
          <p class="fhelp">Les réservations s'arrêtent quand le quota est atteint.</p>
        </div>
      </div>
    </section>

    <section class="fcard" aria-labelledby="t-photo">
      <h2 class="fcard-title" id="t-photo">Photo du repas <span class="opt">facultative</span></h2>

      <div class="photo-preview" id="photoPreview">
        <c:if test="${editing and photoVersion > 0}">
          <img id="currentPhoto" src="${pageContext.request.contextPath}/menu-photo?id=${menu.id}&amp;v=${photoVersion}" alt="Photo actuelle du repas">
        </c:if>
        <div class="photo-empty" id="photoEmpty" ${editing and photoVersion > 0 ? 'hidden' : ''}>
          <svg width="40" height="40" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
          <span>Aucune photo</span>
        </div>
        <img id="newPhoto" alt="Aperçu de la nouvelle photo" hidden>
      </div>

      <label class="file-btn" for="photo">
        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="17 8 12 3 7 8"/><line x1="12" y1="3" x2="12" y2="15"/></svg>
        <span id="fileLabel">Choisir une photo</span>
      </label>
      <input type="file" id="photo" name="photo" accept="image/jpeg,image/png" class="sr-only-input">
      <p class="fhelp">JPEG ou PNG, 3 Mo maximum. L'image est redimensionnée automatiquement. Utilisez une photo dont vous avez les droits.</p>
      <p class="ferror" id="photoError" role="alert" hidden></p>

      <c:if test="${editing and photoVersion > 0}">
        <label class="check"><input type="checkbox" name="supprimerPhoto" value="1" id="supprimerPhoto"> Supprimer la photo actuelle</label>
      </c:if>
    </section>

    <div class="form-actions">
      <a class="btn btn-light" href="${pageContext.request.contextPath}/menus">Annuler</a>
      <button type="submit" class="btn btn-primary" id="saveBtn">
        Enregistrer le menu
      </button>
    </div>
  </form>
</main>

<script>
  (function () {
    var MAX = 3 * 1024 * 1024;
    var input = document.getElementById('photo');
    var label = document.getElementById('fileLabel');
    var err = document.getElementById('photoError');
    var newImg = document.getElementById('newPhoto');
    var current = document.getElementById('currentPhoto');
    var empty = document.getElementById('photoEmpty');
    var remove = document.getElementById('supprimerPhoto');
    var form = document.getElementById('menuForm');
    var save = document.getElementById('saveBtn');

    function showError(msg) { err.textContent = msg; err.hidden = !msg; }

    input.addEventListener('change', function () {
      showError('');
      var f = input.files && input.files[0];
      if (!f) { return; }
      if (f.type !== 'image/jpeg' && f.type !== 'image/png') {
        showError('Format non accepté : choisissez une image JPEG ou PNG.');
        input.value = ''; return;
      }
      if (f.size > MAX) {
        showError('Image trop lourde : 3 Mo maximum.');
        input.value = ''; return;
      }
      if (newImg.src) { try { URL.revokeObjectURL(newImg.src); } catch (e) {} }
      newImg.src = URL.createObjectURL(f);
      newImg.hidden = false;
      if (current) { current.hidden = true; }
      if (empty) { empty.hidden = true; }
      label.textContent = 'Changer de photo (' + f.name + ')';
      if (remove) { remove.checked = false; }
    });

    if (remove) {
      remove.addEventListener('change', function () {
        if (current && !newImg.src) { current.style.opacity = remove.checked ? '.35' : '1'; }
      });
    }

    form.addEventListener('submit', function () {
      if (form.checkValidity()) { save.disabled = true; save.textContent = 'Enregistrement...'; }
    });
    window.addEventListener('pageshow', function () { save.disabled = false; save.textContent = 'Enregistrer le menu'; });
  })();
</script>
</body>
</html>

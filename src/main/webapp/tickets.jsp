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
  <title><c:choose><c:when test="${user.role == 'ETUDIANT'}">Mes réservations</c:when><c:otherwise>Réservations</c:otherwise></c:choose> - UniTicket</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/uniticket.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/tickets.css">
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">
  <h1 class="sr-only"><c:choose><c:when test="${user.role == 'ETUDIANT'}">Mes réservations</c:when><c:otherwise>Réservations</c:otherwise></c:choose></h1>

  <div class="page-top">
    <p class="lead">
      <c:choose>
        <c:when test="${user.role == 'ETUDIANT'}">Retrouvez vos tickets et présentez le QR code au restaurant le jour du repas.</c:when>
        <c:otherwise>Toutes les réservations des étudiants.</c:otherwise>
      </c:choose>
    </p>
    <div class="actions">
      <c:choose>
        <c:when test="${user.role == 'ETUDIANT'}">
          <a class="btn btn-primary" href="${pageContext.request.contextPath}/menus">Réserver un repas</a>
        </c:when>
        <c:otherwise>
          <a class="btn btn-accent" href="${pageContext.request.contextPath}/valider">
            <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><polyline points="20 6 9 17 4 12"/></svg>
            Scanner un ticket
          </a>
          <c:if test="${not empty tickets}">
            <button type="button" class="btn btn-light" id="exportCsv">
              <svg class="i" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
              Exporter en CSV
            </button>
          </c:if>
        </c:otherwise>
      </c:choose>
    </div>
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

  <c:set var="nbReserve" value="0" />
  <c:set var="nbValide" value="0" />
  <c:set var="nbAnnule" value="0" />
  <c:set var="nbExpire" value="0" />
  <c:forEach var="t" items="${tickets}">
    <c:if test="${t.statut == 'RESERVE'}"><c:set var="nbReserve" value="${nbReserve + 1}" /></c:if>
    <c:if test="${t.statut == 'VALIDE'}"><c:set var="nbValide" value="${nbValide + 1}" /></c:if>
    <c:if test="${t.statut == 'ANNULE'}"><c:set var="nbAnnule" value="${nbAnnule + 1}" /></c:if>
    <c:if test="${t.statut == 'EXPIRE'}"><c:set var="nbExpire" value="${nbExpire + 1}" /></c:if>
  </c:forEach>

  <c:choose>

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

    <%-- ============ Étudiant : tableau + ticket détaillé ============ --%>
    <c:when test="${user.role == 'ETUDIANT'}">
      <div class="pay-note">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><line x1="12" y1="16" x2="12" y2="12"/><line x1="12" y1="8" x2="12.01" y2="8"/></svg>
        <span>Réserver ne débite rien. Le repas est payé au restaurant, lors du scan de votre QR code, et le ticket reste valable jusqu'à la fin du jour de retrait.</span>
      </div>

      <div class="filters" role="group" aria-label="Filtrer les tickets par statut">
        <button type="button" class="chip" data-filter="ALL" aria-pressed="true">Tous <span class="n">${tickets.size()}</span></button>
        <button type="button" class="chip" data-filter="RESERVE" aria-pressed="false">À utiliser <span class="n">${nbReserve}</span></button>
        <button type="button" class="chip" data-filter="VALIDE" aria-pressed="false">Utilisés <span class="n">${nbValide}</span></button>
        <c:if test="${nbExpire > 0}"><button type="button" class="chip" data-filter="EXPIRE" aria-pressed="false">Expirés <span class="n">${nbExpire}</span></button></c:if>
        <c:if test="${nbAnnule > 0}"><button type="button" class="chip" data-filter="ANNULE" aria-pressed="false">Annulés <span class="n">${nbAnnule}</span></button></c:if>
      </div>

      <div class="table-wrap">
        <table id="myTable">
          <thead>
            <tr>
              <th scope="col">Repas</th>
              <th scope="col">Date de retrait</th>
              <th scope="col">Prix</th>
              <th scope="col">Statut</th>
              <th scope="col" class="act">Ticket</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="t" items="${tickets}">
              <fmt:formatDate value="${t.dateMenu}" pattern="EEEE d MMMM yyyy" var="dRetrait" />
              <fmt:formatNumber value="${t.menuPrix}" minFractionDigits="3" maxFractionDigits="3" var="prixTxt" />
              <fmt:formatDate value="${t.dateReservation}" pattern="dd/MM/yyyy à HH:mm" var="dResa" />
              <fmt:formatDate value="${t.dateRetrait}" pattern="dd/MM/yyyy à HH:mm" var="dPaye" />
              <c:set var="solde" value="${sessionScope.user.solde < t.menuPrix}" />
              <tr data-status="${t.statut}">
                <td data-label="Repas">
                  <span class="meal-name"><c:out value="${t.menuDescription}" /></span>
                  <span class="sub"><c:choose><c:when test="${t.typeRepas == 'DEJEUNER'}">Déjeuner</c:when><c:otherwise>Dîner</c:otherwise></c:choose> · réservé le ${dResa}</span>
                </td>
                <td data-label="Retrait"><fmt:formatDate value="${t.dateMenu}" pattern="EEE d MMM yyyy" /></td>
                <td class="price" data-label="Prix">${prixTxt} DT</td>
                <td data-label="Statut">
                  <span>
                    <span class="status st-${t.statut}">
                      <c:choose>
                        <c:when test="${t.statut == 'RESERVE'}">Réservé</c:when>
                        <c:when test="${t.statut == 'VALIDE'}">Récupéré</c:when>
                        <c:when test="${t.statut == 'EXPIRE'}">Expiré</c:when>
                        <c:otherwise>Annulé</c:otherwise>
                      </c:choose>
                    </span>
                    <c:if test="${t.statut == 'RESERVE' and solde}">
                      <br><a class="low-link" href="${pageContext.request.contextPath}/portefeuille">Solde insuffisant : recharger</a>
                    </c:if>
                  </span>
                </td>
                <td class="act">
                  <button type="button" class="btn btn-light btn-sm view-btn"
                          data-code="<c:out value='${t.code}' />"
                          data-desc="<c:out value='${t.menuDescription}' />"
                          data-date="<c:out value='${dRetrait}' />"
                          data-prix="${prixTxt}"
                          data-status="${t.statut}"
                          data-low="${t.statut == 'RESERVE' and solde}"
                          data-paye="<c:out value='${dPaye}' />">Voir</button>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
        <div class="no-match" id="noMatch" role="status">Aucun ticket dans cette catégorie.</div>
      </div>

      <dialog id="ticketDialog" class="dlg" aria-labelledby="tkTitle">
        <div class="tk-banner" id="tkBanner"><span id="tkBannerText"></span></div>
        <div class="tk-body">
          <div class="tk-qr" id="tkQr" hidden><div class="qr-img" id="tkQrImg"></div></div>
          <p class="tk-label">Code du ticket</p>
          <p class="tk-code" id="tkCode"></p>
          <h2 class="tk-title" id="tkTitle"></h2>
          <dl class="tk-meta">
            <dt>Date de retrait</dt><dd id="tkDate"></dd>
            <dt>Prix</dt><dd id="tkPrix"></dd>
          </dl>
          <p class="tk-warn" id="tkWarn" hidden>Votre solde est insuffisant pour ce repas. <a href="${pageContext.request.contextPath}/portefeuille">Rechargez votre compte</a> avant de passer au restaurant : le même ticket reste utilisable jusqu'à la fin du jour de retrait.</p>
          <p class="tk-note" id="tkNote"></p>
          <div class="tk-actions">
            <button type="button" class="btn btn-light btn-sm" id="tkCopy">Copier le code</button>
            <button type="button" class="btn btn-primary btn-sm" id="tkClose">Fermer</button>
          </div>
        </div>
      </dialog>
    </c:when>

    <%-- ============ Personnel : tableau complet ============ --%>
    <c:otherwise>
      <div class="stats" role="group" aria-label="Filtrer les tickets par statut">
        <button type="button" class="stat s-all" data-filter="ALL" aria-pressed="true"><strong>${tickets.size()}</strong><span>Toutes les réservations</span></button>
        <button type="button" class="stat s-res" data-filter="RESERVE" aria-pressed="false"><strong>${nbReserve}</strong><span>En attente</span></button>
        <button type="button" class="stat s-val" data-filter="VALIDE" aria-pressed="false"><strong>${nbValide}</strong><span>Récupérées</span></button>
        <c:if test="${nbExpire > 0}"><button type="button" class="stat s-exp" data-filter="EXPIRE" aria-pressed="false"><strong>${nbExpire}</strong><span>Expirées</span></button></c:if>
        <c:if test="${nbAnnule > 0}"><button type="button" class="stat s-ann" data-filter="ANNULE" aria-pressed="false"><strong>${nbAnnule}</strong><span>Annulées</span></button></c:if>
      </div>

      <div class="toolbar">
        <div class="searchbox">
          <label for="search" class="sr-only">Rechercher une réservation</label>
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
          <input type="search" id="search" class="search" placeholder="Rechercher par code, étudiant ou menu" autocomplete="off">
        </div>
        <p class="count" id="count" aria-live="polite"></p>
      </div>

      <div class="table-wrap">
        <table id="ticketTable" class="wide">
          <thead>
            <tr>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="0">Code</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="1">Étudiant</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="2">Menu</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="3">Retrait le</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="4">Réservé le</button></th>
              <th scope="col" aria-sort="none"><button type="button" class="sort" data-col="5">Statut</button></th>
              <th scope="col" class="act">Actions</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="t" items="${tickets}">
              <fmt:formatDate value="${t.dateReservation}" pattern="yyyyMMddHHmmss" var="sortDate" />
              <fmt:formatDate value="${t.dateMenu}" pattern="yyyyMMdd" var="sortRetrait" />
              <tr data-status="${t.statut}">
                <td class="code" data-label="Code" data-v="<c:out value='${t.code}' />"><c:out value="${t.code}" /></td>
                <td data-label="Étudiant" data-v="<c:out value='${t.etudiantNom}' />">
                  <span class="who">
                    <span class="avatar" aria-hidden="true"><c:out value="${fn:toUpperCase(fn:substring(t.etudiantNom, 0, 1))}" /></span>
                    <span><c:out value="${t.etudiantNom}" /></span>
                  </span>
                </td>
                <td data-label="Menu" data-v="<c:out value='${t.menuDescription}' />"><c:out value="${t.menuDescription}" /></td>
                <td data-label="Retrait le" data-v="${sortRetrait}"><fmt:formatDate value="${t.dateMenu}" pattern="dd/MM/yyyy" /></td>
                <td data-label="Réservé le" data-v="${sortDate}"><fmt:formatDate value="${t.dateReservation}" pattern="dd/MM/yyyy HH:mm" /></td>
                <td data-label="Statut" data-v="${t.statut}">
                  <span class="status st-${t.statut}">
                    <c:choose>
                      <c:when test="${t.statut == 'RESERVE'}">En attente</c:when>
                      <c:when test="${t.statut == 'VALIDE'}">Récupéré</c:when>
                      <c:when test="${t.statut == 'EXPIRE'}">Expiré</c:when>
                      <c:otherwise>Annulé</c:otherwise>
                    </c:choose>
                  </span>
                </td>
                <td class="act ${t.statut == 'RESERVE' ? '' : 'no-act'}">
                  <c:if test="${t.statut == 'RESERVE'}">
                    <button type="button" class="btn btn-danger btn-sm cancel-btn"
                            data-code="<c:out value='${t.code}' />" data-nom="<c:out value='${t.etudiantNom}' />">Annuler</button>
                  </c:if>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
        <div class="no-match" id="noMatch" role="status">Aucune réservation ne correspond à votre recherche.</div>
      </div>

      <dialog id="cancelDialog" class="dlg" aria-labelledby="dlgTitle">
        <form method="post" action="${pageContext.request.contextPath}/annuler" id="cancelForm" class="simple">
          <h2 id="dlgTitle">Annuler cette réservation ?</h2>
          <p>Le ticket <strong id="dlgCode"></strong> de <strong id="dlgNom"></strong> sera annulé. Aucun montant n'a été débité pour une réservation non récupérée.</p>
          <input type="hidden" name="code" id="dlgInput">
          <div class="dlg-actions">
            <button type="button" class="btn btn-light" id="dlgBack">Retour</button>
            <button type="submit" class="btn btn-danger-solid">Annuler le ticket</button>
          </div>
        </form>
      </dialog>
    </c:otherwise>
  </c:choose>
</main>

<div id="toast" role="status" aria-live="polite"></div>

<c:if test="${user.role == 'ETUDIANT' and not empty tickets}">
  <script src="${pageContext.request.contextPath}/js/qrcode.js"></script>
</c:if>

<script>
  (function () {
    var current = 'ALL';

    var toastEl = document.getElementById('toast');
    var toastTimer;
    function toast(msg) {
      toastEl.textContent = msg;
      toastEl.classList.add('show');
      clearTimeout(toastTimer);
      toastTimer = setTimeout(function () { toastEl.classList.remove('show'); }, 1800);
    }

    var table = document.getElementById('ticketTable') || document.getElementById('myTable');
    if (!table) { return; }
    var staff = table.id === 'ticketTable';
    var tbody = table.tBodies[0];
    var none = document.getElementById('noMatch');
    var chips = document.querySelectorAll('[data-filter]');
    var DATA_COLS = 6; // vue personnel : Code, Étudiant, Menu, Retrait, Réservé le, Statut

    var search = document.getElementById('search');
    var countEl = document.getElementById('count');
    var total = tbody.rows.length;

    function cellText(r, k) { var c = r.cells[k]; return c.getAttribute('data-v') || c.textContent; }

    function apply() {
      var q = search ? search.value.trim().toLowerCase() : '';
      var visible = 0;
      for (var i = 0; i < tbody.rows.length; i++) {
        var r = tbody.rows[i];
        var okStatus = current === 'ALL' || r.getAttribute('data-status') === current;
        var okText = true;
        if (q) {
          var txt = '';
          for (var k = 0; k < DATA_COLS; k++) { txt += ' ' + cellText(r, k); }
          okText = txt.toLowerCase().indexOf(q) !== -1;
        }
        var ok = okStatus && okText;
        r.style.display = ok ? '' : 'none';
        if (ok) { visible++; }
      }
      none.style.display = visible === 0 ? 'block' : 'none';
      if (countEl) {
        countEl.textContent = visible + ' réservation' + (visible > 1 ? 's' : '') + ' affichée' + (visible > 1 ? 's' : '') + ' sur ' + total;
      }
    }

    for (var c = 0; c < chips.length; c++) {
      chips[c].addEventListener('click', function () {
        current = this.getAttribute('data-filter');
        for (var i = 0; i < chips.length; i++) {
          chips[i].setAttribute('aria-pressed', chips[i].getAttribute('data-filter') === current ? 'true' : 'false');
        }
        apply();
      });
    }

    /* ---------- Vue étudiant : ticket détaillé avec QR code ---------- */
    if (!staff) {
      var dlg = document.getElementById('ticketDialog');
      var banner = document.getElementById('tkBanner');
      var bannerText = document.getElementById('tkBannerText');
      var qrBox = document.getElementById('tkQr');
      var qrImg = document.getElementById('tkQrImg');
      var codeEl = document.getElementById('tkCode');
      var current_code = '';

      function copyText(text, done) {
        if (navigator.clipboard && window.isSecureContext) { navigator.clipboard.writeText(text).then(done, function () {}); return; }
        var ta = document.createElement('textarea');
        ta.value = text; ta.setAttribute('readonly', ''); ta.style.position = 'fixed'; ta.style.opacity = '0';
        document.body.appendChild(ta); ta.select();
        try { if (document.execCommand('copy')) { done(); } } catch (e) {}
        document.body.removeChild(ta);
      }
      function drawQr(target, text) {
        target.innerHTML = '';
        try {
          if (typeof QRCode === 'function') {
            new QRCode(target, { text: text, width: 190, height: 190, correctLevel: QRCode.CorrectLevel ? QRCode.CorrectLevel.M : 0 });
            return true;
          }
          if (typeof qrcode === 'function') {
            var qr = qrcode(0, 'M'); qr.addData(text); qr.make();
            target.innerHTML = qr.createImgTag(5, 0);
            return true;
          }
        } catch (e) {}
        return false;
      }

      var views = table.querySelectorAll('.view-btn');
      for (var v = 0; v < views.length; v++) {
        views[v].addEventListener('click', function () {
          var b = this;
          var st = b.getAttribute('data-status');
          current_code = b.getAttribute('data-code');
          codeEl.textContent = current_code;
          document.getElementById('tkTitle').textContent = b.getAttribute('data-desc');
          document.getElementById('tkDate').textContent = b.getAttribute('data-date');
          document.getElementById('tkPrix').textContent = b.getAttribute('data-prix') + ' DT';
          document.getElementById('tkWarn').hidden = b.getAttribute('data-low') !== 'true';

          var note = '', cls = '', label = '', showQr = false;
          if (st === 'RESERVE') { label = 'Ticket valide'; showQr = true; note = 'Présentez ce QR code au restaurant le jour du retrait. Le montant sera débité au moment du scan.'; }
          else if (st === 'VALIDE') { cls = 'used'; label = 'Ticket utilisé'; note = 'Repas récupéré et payé' + (b.getAttribute('data-paye') ? ' le ' + b.getAttribute('data-paye') : '') + '.'; }
          else if (st === 'EXPIRE') { cls = 'expired'; label = 'Ticket expiré'; note = 'La date de retrait est passée. Aucun montant n\u2019a été débité.'; }
          else { cls = 'cancelled'; label = 'Ticket annulé'; note = 'Ce ticket a été annulé et n\u2019est plus utilisable.'; }

          banner.className = 'tk-banner ' + cls;
          bannerText.textContent = label;
          document.getElementById('tkNote').textContent = note;
          qrBox.hidden = !showQr;
          if (showQr && !drawQr(qrImg, current_code)) {
            qrImg.textContent = 'QR code indisponible. Utilisez le code ci-dessous.';
          }
          document.getElementById('tkCopy').hidden = !showQr;
          dlg.showModal();
        });
      }
      document.getElementById('tkClose').addEventListener('click', function () { dlg.close(); });
      dlg.addEventListener('click', function (e) { if (e.target === dlg) { dlg.close(); } });
      document.getElementById('tkCopy').addEventListener('click', function () {
        copyText(current_code, function () { toast('Code copié dans le presse-papiers'); });
      });
    }

    /* ---------- Vue personnel : recherche, tri, annulation, export ---------- */
    if (staff) {
      search.addEventListener('input', apply);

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
            var cmp = (col === 3 || col === 4) ? (parseFloat(x) - parseFloat(y)) : x.localeCompare(y, 'fr', { sensitivity: 'base', numeric: true });
            return dir === 'ascending' ? cmp : -cmp;
          });
          for (var i = 0; i < rows.length; i++) { tbody.appendChild(rows[i]); }
        });
      }

      var cdlg = document.getElementById('cancelDialog');
      var cform = document.getElementById('cancelForm');
      var cancelBtns = table.querySelectorAll('.cancel-btn');
      for (var b2 = 0; b2 < cancelBtns.length; b2++) {
        cancelBtns[b2].addEventListener('click', function () {
          var code = this.getAttribute('data-code');
          var nom = this.getAttribute('data-nom');
          document.getElementById('dlgInput').value = code;
          if (typeof cdlg.showModal === 'function') {
            document.getElementById('dlgCode').textContent = code;
            document.getElementById('dlgNom').textContent = nom;
            cdlg.showModal();
          } else if (window.confirm('Annuler le ticket ' + code + ' ?')) {
            cform.submit();
          }
        });
      }
      document.getElementById('dlgBack').addEventListener('click', function () { cdlg.close(); });
      cdlg.addEventListener('click', function (e) { if (e.target === cdlg) { cdlg.close(); } });

      var exportBtn = document.getElementById('exportCsv');
      if (exportBtn) {
        exportBtn.addEventListener('click', function () {
          var esc = function (v) { return '"' + String(v).replace(/"/g, '""') + '"'; };
          var lines = [['Code', 'Étudiant', 'Menu', 'Retrait le', 'Réservé le', 'Statut'].map(esc).join(';')];
          for (var i = 0; i < tbody.rows.length; i++) {
            var r = tbody.rows[i];
            if (r.style.display === 'none') { continue; }
            var cells = [];
            for (var j = 0; j < DATA_COLS; j++) {
              var cell = r.cells[j];
              var txt = (j <= 2) ? (cell.getAttribute('data-v') || '') : cell.textContent;
              cells.push(esc(txt.replace(/\s+/g, ' ').trim()));
            }
            lines.push(cells.join(';'));
          }
          var blob = new Blob(['\uFEFF' + lines.join('\r\n')], { type: 'text/csv;charset=utf-8;' });
          var a = document.createElement('a');
          a.href = URL.createObjectURL(blob);
          a.download = 'reservations.csv';
          document.body.appendChild(a); a.click(); document.body.removeChild(a);
          setTimeout(function () { URL.revokeObjectURL(a.href); }, 1000);
          toast('Export CSV téléchargé');
        });
      }
    }

    apply();
  })();
</script>
</body>
</html>

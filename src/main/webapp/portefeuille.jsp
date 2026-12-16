<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="fr" />
<!DOCTYPE html>
<html lang="fr">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Mon portefeuille - UniTicket</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/uniticket.css">
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/wallet.css">
</head>
<body>
<%@ include file="header.jspf" %>

<main class="page">

  <section class="wallet-banner" aria-labelledby="t-banner">
    <svg width="64" height="64" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="6" width="20" height="14" rx="2"/><path d="M2 10h20"/><circle cx="17" cy="15" r="1.4"/><path d="M4 6l13-3v3"/></svg>
    <div>
      <h1 id="t-banner">Recharger mon compte</h1>
      <p>Votre repas est débité uniquement au guichet, au scan de votre QR code. Rechargez ici pour garder un solde suffisant.</p>
    </div>
  </section>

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

  <c:if test="${not d17Actif}">
    <div class="sim-banner" role="note">
      <strong>Mode simulation</strong>
      <span>Le paiement D17 n'est pas encore connecté. Une recharge simulée est enregistrée pour test mais <b>ne crédite jamais votre solde</b>.</span>
    </div>
  </c:if>

  <div class="wallet-grid">

    <%-- ============ Recharge ============ --%>
    <section class="card" aria-labelledby="t-recharge">
      <h2 class="card-title" id="t-recharge">Recharge via D17</h2>

      <form method="post" action="${pageContext.request.contextPath}/portefeuille" id="rechargeForm" data-solde="${sessionScope.user.solde}">
        <fieldset class="step">
          <legend><span class="num">1</span> Choisissez un montant</legend>
          <div class="amounts">
            <label class="amt"><input type="radio" name="montant" value="5" checked><span><strong>5 DT</strong></span></label>
            <label class="amt"><input type="radio" name="montant" value="10"><span><strong>10 DT</strong></span></label>
            <label class="amt"><input type="radio" name="montant" value="20"><span><strong>20 DT</strong></span></label>
            <label class="amt"><input type="radio" name="montant" value="30"><span><strong>30 DT</strong></span></label>
            <label class="amt amt-other">
              <input type="radio" name="montant" value="autre">
              <span>
                <small>Autre montant</small>
                <span class="other-field"><input type="number" name="autre" id="autre" min="1" max="500" step="0.001" inputmode="decimal" placeholder="0" aria-label="Autre montant en dinars"><em>DT</em></span>
              </span>
            </label>
          </div>
        </fieldset>

        <fieldset class="step">
          <legend><span class="num">2</span> Confirmez votre recharge</legend>
          <div class="info-box">
            <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="7" y="2" width="10" height="20" rx="2"/><line x1="11" y1="18" x2="13" y2="18"/></svg>
            <p>
              <c:choose>
                <c:when test="${d17Actif}">Vous serez redirigé vers D17 pour payer. Votre solde sera mis à jour <b>uniquement après la confirmation du paiement par D17</b>.</c:when>
                <c:otherwise>Aucun paiement réel n'aura lieu (D17 non connecté). Votre solde restera inchangé.</c:otherwise>
              </c:choose>
              <span class="projection" id="projection" hidden>Solde après paiement confirmé : <b id="projValue"></b></span>
            </p>
          </div>
          <button type="submit" class="btn btn-accent btn-pay" id="payBtn">
            <c:choose><c:when test="${d17Actif}">Payer via D17</c:when><c:otherwise>Simuler la recharge</c:otherwise></c:choose>
          </button>
        </fieldset>
      </form>
    </section>

    <%-- ============ Solde + historique ============ --%>
    <div class="side">
      <section class="balance-card" aria-label="Solde actuel">
        <div>
          <small>Mon solde actuel</small>
          <strong><fmt:formatNumber value="${sessionScope.user.solde}" minFractionDigits="3" maxFractionDigits="3" /> DT</strong>
        </div>
        <a class="btn btn-accent btn-sm" href="${pageContext.request.contextPath}/portefeuille">Actualiser</a>
      </section>

      <section class="card" aria-labelledby="t-hist">
        <h2 class="card-title" id="t-hist">Historique des opérations</h2>
        <c:choose>
          <c:when test="${empty transactions}"><p class="muted-empty">Aucune opération pour le moment. Vos paiements au guichet et vos recharges apparaîtront ici.</p></c:when>
          <c:otherwise>
            <div class="table-wrap">
              <table>
                <thead><tr><th scope="col">Date</th><th scope="col">Opération</th><th scope="col" class="num-col">Montant</th><th scope="col" class="num-col">Solde après</th></tr></thead>
                <tbody>
                  <c:forEach var="t" items="${transactions}">
                    <tr>
                      <td><fmt:formatDate value="${t.dateOperation}" pattern="dd/MM/yyyy HH:mm" /></td>
                      <td>
                        <c:choose>
                          <c:when test="${t.typeOperation == 'PAIEMENT_REPAS'}">Paiement repas</c:when>
                          <c:when test="${t.typeOperation == 'REMBOURSEMENT'}">Remboursement</c:when>
                          <c:otherwise>Recharge</c:otherwise>
                        </c:choose>
                      </td>
                      <td class="num-col ${t.typeOperation == 'PAIEMENT_REPAS' ? 'neg' : 'pos'}">
                        ${t.typeOperation == 'PAIEMENT_REPAS' ? '&minus;' : '+'}<fmt:formatNumber value="${t.montant}" minFractionDigits="3" maxFractionDigits="3" /> DT
                      </td>
                      <td class="num-col"><fmt:formatNumber value="${t.soldeApres}" minFractionDigits="3" maxFractionDigits="3" /></td>
                    </tr>
                  </c:forEach>
                </tbody>
              </table>
            </div>
          </c:otherwise>
        </c:choose>
      </section>

      <c:if test="${not empty recharges}">
        <section class="card" aria-labelledby="t-rech">
          <h2 class="card-title" id="t-rech">Mes demandes de recharge</h2>
          <div class="table-wrap">
            <table>
              <thead><tr><th scope="col">Date</th><th scope="col" class="num-col">Montant</th><th scope="col">Statut</th></tr></thead>
              <tbody>
                <c:forEach var="r" items="${recharges}">
                  <tr>
                    <td><fmt:formatDate value="${r.dateCreation}" pattern="dd/MM/yyyy HH:mm" /></td>
                    <td class="num-col"><fmt:formatNumber value="${r.montant}" minFractionDigits="3" maxFractionDigits="3" /> DT</td>
                    <td>
                      <span class="rstatus rs-${r.statut}">
                        <c:choose>
                          <c:when test="${r.statut == 'CONFIRMEE'}">Réussie</c:when>
                          <c:when test="${r.statut == 'EN_ATTENTE'}">En attente</c:when>
                          <c:when test="${r.statut == 'ECHOUEE'}">Échouée</c:when>
                          <c:otherwise>Simulation, non créditée</c:otherwise>
                        </c:choose>
                      </span>
                    </td>
                  </tr>
                </c:forEach>
              </tbody>
            </table>
          </div>
        </section>
      </c:if>
    </div>
  </div>
</main>

<script>
  (function () {
    var form = document.getElementById('rechargeForm');
    var other = document.getElementById('autre');
    var proj = document.getElementById('projection');
    var projValue = document.getElementById('projValue');
    var btn = document.getElementById('payBtn');
    var solde = parseFloat(form.getAttribute('data-solde')) || 0;

    function current() {
      var sel = form.querySelector('input[name="montant"]:checked');
      if (!sel) return NaN;
      return sel.value === 'autre' ? parseFloat(other.value) : parseFloat(sel.value);
    }
    function refresh() {
      var m = current();
      if (isFinite(m) && m > 0) {
        projValue.textContent = (solde + m).toFixed(3).replace('.', ',') + ' DT';
        proj.hidden = false;
      } else { proj.hidden = true; }
    }
    form.addEventListener('change', refresh);
    other.addEventListener('input', function () {
      form.querySelector('input[value="autre"]').checked = true;
      refresh();
    });
    form.addEventListener('submit', function (e) {
      var m = current();
      if (!isFinite(m) || m < 1 || m > 500) { e.preventDefault(); other.focus(); return; }
      btn.disabled = true;
    });
    window.addEventListener('pageshow', function () { btn.disabled = false; });
    refresh();
  })();
</script>
</body>
</html>

package com.uniticket.util;

import com.uniticket.dao.TicketDAO;
import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * Expire automatiquement les tickets non récupérés dont la date de retrait est passée. Aucun débit n'est effectué.
 * S'exécute au démarrage puis toutes les heures : l'expiration suit ainsi le changement de jour de la BASE DE DONNÉES
 * (CURDATE()), quel que soit son fuseau horaire. Le scan vérifie de toute façon la date au moment de la lecture.
 */
@WebListener
public class ExpirationListener implements ServletContextListener {

    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent event) {
        ServletContext ctx = event.getServletContext();
        scheduler = Executors.newSingleThreadScheduledExecutor(r -> {
            Thread t = new Thread(r, "uniticket-expiration");
            t.setDaemon(true);
            return t;
        });
        Runnable job = () -> {
            try {
                int n = new TicketDAO().expirerTickets();
                if (n > 0) ctx.log("UniTicket : " + n + " ticket(s) expiré(s).");
            } catch (Exception e) {
                ctx.log("UniTicket : échec de l'expiration des tickets", e);
            }
        };
        scheduler.scheduleAtFixedRate(job, 0, 1, TimeUnit.HOURS);
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {
        if (scheduler != null) scheduler.shutdownNow();
    }
}
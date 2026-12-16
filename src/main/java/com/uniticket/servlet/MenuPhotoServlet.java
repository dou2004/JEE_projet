package com.uniticket.servlet;

import com.uniticket.util.PhotoStorage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

/** Sert la photo d'un repas : /menu-photo?id=<id du menu>&v=<version>. Réservé aux utilisateurs connectés. */
@WebServlet("/menu-photo")
public class MenuPhotoServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        if (s == null || s.getAttribute("user") == null) { resp.sendError(401); return; }
        int id;
        try {
            id = Integer.parseInt(req.getParameter("id"));
        } catch (NumberFormatException e) {
            resp.sendError(400);
            return;
        }
        Path p = PhotoStorage.fichier(id);
        if (!Files.isRegularFile(p)) { resp.sendError(404); return; }
        resp.setContentType("image/jpeg");
        resp.setHeader("Cache-Control", "private, max-age=31536000, immutable"); // l'URL change (v=) quand la photo change
        resp.setHeader("X-Content-Type-Options", "nosniff");
        resp.setContentLengthLong(Files.size(p));
        Files.copy(p, resp.getOutputStream());
    }
}

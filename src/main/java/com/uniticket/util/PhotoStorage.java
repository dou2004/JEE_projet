package com.uniticket.util;

import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.Iterator;
import javax.imageio.IIOImage;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import javax.imageio.ImageWriteParam;
import javax.imageio.ImageWriter;
import javax.imageio.stream.ImageInputStream;
import javax.imageio.stream.ImageOutputStream;

/**
 * Photos des repas, stockées HORS de l'application (elles survivent aux redéploiements) : un fichier <id du menu>.jpg.
 * Dossier : propriété système -Duniticket.photos.dir, sinon variable d'environnement UNITICKET_PHOTOS_DIR,
 * sinon <dossier utilisateur>/uniticket/photos/menus.
 * Toute image reçue est décodée puis ré-encodée en JPEG (redimensionnée à 1200 px de large au maximum) :
 * le fichier stocké est toujours une vraie image, quel que soit le fichier envoyé.
 */
public final class PhotoStorage {
    private PhotoStorage() {}

    public static final long MAX_BYTES = 3L * 1024 * 1024;
    private static final int MAX_WIDTH = 1200;
    private static final long MAX_PIXELS = 25_000_000L;

    /** Image refusée (message affichable à l'utilisateur). */
    public static class PhotoInvalideException extends Exception {
        private static final long serialVersionUID = 1L;
        public PhotoInvalideException(String message) { super(message); }
    }

    public static Path dossier() {
        String p = System.getProperty("uniticket.photos.dir");
        if (p == null || p.isBlank()) p = System.getenv("UNITICKET_PHOTOS_DIR");
        if (p == null || p.isBlank()) return Paths.get(System.getProperty("user.home"), "uniticket", "photos", "menus");
        return Paths.get(p);
    }

    public static Path fichier(int menuId) { return dossier().resolve(menuId + ".jpg"); }

    /** Date de modification du fichier (ms), ou 0 s'il n'y a pas de photo. Sert à renouveler le cache du navigateur. */
    public static long version(int menuId) {
        try {
            Path p = fichier(menuId);
            return Files.isRegularFile(p) ? Files.getLastModifiedTime(p).toMillis() : 0L;
        } catch (IOException e) {
            return 0L;
        }
    }

    /** Lit et valide une image JPEG ou PNG (3 Mo maximum, 25 millions de pixels maximum). */
    public static BufferedImage lireEtValider(InputStream in) throws PhotoInvalideException, IOException {
        ByteArrayOutputStream bos = new ByteArrayOutputStream();
        byte[] buf = new byte[8192];
        long total = 0;
        int n;
        while ((n = in.read(buf)) != -1) {
            total += n;
            if (total > MAX_BYTES) throw new PhotoInvalideException("Image trop lourde : 3 Mo maximum.");
            bos.write(buf, 0, n);
        }
        if (total == 0) throw new PhotoInvalideException("Le fichier est vide.");

        try (ImageInputStream iis = ImageIO.createImageInputStream(new ByteArrayInputStream(bos.toByteArray()))) {
            Iterator<ImageReader> readers = ImageIO.getImageReaders(iis);
            if (!readers.hasNext()) throw new PhotoInvalideException("Format non reconnu : utilisez une image JPEG ou PNG.");
            ImageReader reader = readers.next();
            try {
                String format = reader.getFormatName().toLowerCase();
                if (!format.equals("jpeg") && !format.equals("png")) {
                    throw new PhotoInvalideException("Format non accepté : utilisez une image JPEG ou PNG.");
                }
                reader.setInput(iis);
                long pixels = (long) reader.getWidth(0) * reader.getHeight(0);
                if (pixels > MAX_PIXELS) throw new PhotoInvalideException("Image trop grande en dimensions.");
                BufferedImage img = reader.read(0);
                if (img == null) throw new PhotoInvalideException("Image illisible.");
                return img;
            } finally {
                reader.dispose();
            }
        }
    }

    /** Enregistre l'image (redimensionnée, en JPEG) comme photo du menu, en remplaçant l'ancienne. */
    public static void sauver(int menuId, BufferedImage img) throws IOException {
        int w = img.getWidth(), h = img.getHeight();
        if (w > MAX_WIDTH) {
            h = Math.max(1, (int) Math.round(h * (double) MAX_WIDTH / w));
            w = MAX_WIDTH;
        }
        BufferedImage out = new BufferedImage(w, h, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = out.createGraphics();
        try {
            g.setColor(Color.WHITE);
            g.fillRect(0, 0, w, h);
            g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            g.drawImage(img, 0, 0, w, h, null);
        } finally {
            g.dispose();
        }

        Files.createDirectories(dossier());
        Path tmp = Files.createTempFile(dossier(), "menu-", ".tmp");
        try {
            Iterator<ImageWriter> writers = ImageIO.getImageWritersByFormatName("jpeg");
            if (!writers.hasNext()) throw new IOException("Aucun encodeur JPEG disponible dans cette JVM");
            ImageWriter writer = writers.next();
            // sortie sur FICHIER : elle est fermée avec le flux (sous Windows, un fichier resté ouvert bloque le déplacement)
            try (ImageOutputStream ios = ImageIO.createImageOutputStream(tmp.toFile())) {
                if (ios == null) throw new IOException("Impossible d'ouvrir le fichier temporaire " + tmp);
                ImageWriteParam param = writer.getDefaultWriteParam();
                param.setCompressionMode(ImageWriteParam.MODE_EXPLICIT);
                param.setCompressionQuality(0.85f);
                writer.setOutput(ios);
                writer.write(null, new IIOImage(out, null, null), param);
            } finally {
                writer.dispose();
            }
            Files.move(tmp, fichier(menuId), StandardCopyOption.REPLACE_EXISTING);
        } finally {
            Files.deleteIfExists(tmp);
        }
    }

    public static void supprimer(int menuId) {
        try {
            Files.deleteIfExists(fichier(menuId));
        } catch (IOException e) {
            // la photo restera orpheline : sans conséquence pour l'application
        }
    }
}

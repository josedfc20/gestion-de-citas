package com.gestiondecitas.shared.correo;

import java.util.Locale;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

/**
 * Envía por SMTP ({@code spring.mail.*}). En local, a Mailpit (http://localhost:8025).
 * Las direcciones {@code .invalid} (las cuentas de la demo) no existen nunca (RFC 2606):
 * no se envían, para no gastar envíos de Brevo en rebotes (paso 7f).
 */
@Component
public class EnvioCorreoSmtp implements EnvioCorreo {

    private static final Logger log = LoggerFactory.getLogger(EnvioCorreoSmtp.class);

    private final JavaMailSender mailSender;
    private final String remitente;

    public EnvioCorreoSmtp(JavaMailSender mailSender, @Value("${app.correo.remitente}") String remitente) {
        this.mailSender = mailSender;
        this.remitente = remitente;
    }

    @Override
    public void enviar(Correo correo) {
        if (correo.para().toLowerCase(Locale.ROOT).endsWith(".invalid")) {
            log.info("Correo no enviado: {} es una dirección .invalid (cuenta de la demo).", correo.para());
            return;
        }
        SimpleMailMessage mensaje = new SimpleMailMessage();
        mensaje.setFrom(remitente);
        mensaje.setTo(correo.para());
        mensaje.setSubject(correo.asunto());
        mensaje.setText(correo.texto());
        mailSender.send(mensaje);
    }
}

package com.gestiondecitas.auth;

import java.time.Duration;
import java.time.Instant;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

import com.gestiondecitas.usuario.Usuario;

/**
 * Token de refresco (paso 3.4). Solo se guarda el SHA-256 del token: quien lea
 * la base de datos no puede usarlo. Cada uso lo revoca y crea otro (rotación).
 */
@Entity
@Table(name = "refresh_token")
public class RefreshToken {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "usuario_id", nullable = false, updatable = false)
    private Usuario usuario;

    @Column(name = "token_hash", nullable = false, unique = true, length = 100, updatable = false)
    private String tokenHash;

    @Column(name = "expira_en", nullable = false, updatable = false)
    private Instant expiraEn;

    @Column(nullable = false)
    private boolean revocado;

    @Column(name = "creado_en", nullable = false, updatable = false)
    private Instant creadoEn;

    /** El token que lo sustituyó al renovar la sesión (D-10); vacío si se revocó por otro motivo. */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "reemplazado_por")
    private RefreshToken reemplazadoPor;

    @Column(name = "reemplazado_en")
    private Instant reemplazadoEn;

    protected RefreshToken() {
    }

    public RefreshToken(Usuario usuario, String tokenHash, Instant creadoEn, Instant expiraEn) {
        this.usuario = usuario;
        this.tokenHash = tokenHash;
        this.creadoEn = creadoEn;
        this.expiraEn = expiraEn;
    }

    public boolean haCaducado(Instant ahora) {
        return !ahora.isBefore(expiraEn);
    }

    public void revocar() {
        this.revocado = true;
    }

    /** Rotación: lo revoca y apunta qué token lo sustituye y cuándo. */
    void reemplazar(RefreshToken nuevo, Instant ahora) {
        this.revocado = true;
        this.reemplazadoPor = nuevo;
        this.reemplazadoEn = ahora;
    }

    /**
     * D-10: el navegador vuelve a mandar este token, ya rotado, porque no le llegó
     * la respuesta con el nuevo (recargó la página justo entonces). Solo vale dentro
     * de {@code margen} desde la rotación y si el token que lo sustituyó sigue sin
     * revocar (no ha habido logout, cambio de contraseña ni cierre de sesiones).
     */
    boolean respuestaPerdida(Instant ahora, Duration margen) {
        return reemplazadoPor != null && !reemplazadoPor.isRevocado()
                && ahora.isBefore(reemplazadoEn.plus(margen));
    }

    /** Tras recuperar una respuesta perdida, apunta al token nuevo sin alargar el margen. */
    void redirigir(RefreshToken nuevo) {
        this.reemplazadoPor = nuevo;
    }

    RefreshToken getReemplazadoPor() {
        return reemplazadoPor;
    }

    public Usuario getUsuario() {
        return usuario;
    }

    public boolean isRevocado() {
        return revocado;
    }

    public Instant getCreadoEn() {
        return creadoEn;
    }

    public Instant getExpiraEn() {
        return expiraEn;
    }
}

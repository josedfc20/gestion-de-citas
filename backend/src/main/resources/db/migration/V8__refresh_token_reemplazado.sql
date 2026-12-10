-- =====================================================================
-- GestionDeCitas · V8 · Qué token sustituyó a cada refresh token y cuándo
-- (D-10, ADR-021). Si la respuesta de una renovación se pierde (el usuario
-- recarga la página justo entonces), el navegador vuelve a mandar el token
-- viejo: durante unos segundos eso no se trata como un robo.
-- =====================================================================
ALTER TABLE refresh_token
    ADD COLUMN reemplazado_por BIGINT REFERENCES refresh_token(id) ON DELETE SET NULL,
    ADD COLUMN reemplazado_en  TIMESTAMPTZ;

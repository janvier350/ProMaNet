-- =====================================================================
-- Solicitud de suministros: comentario opcional del solicitante (INV_Solicitar_Suministro_Detalle.jsp).
-- Se muestra en el detalle de la solicitud (lista de solicitudes) y en la pantalla de despacho.
-- Sin este script, las solicitudes sin comentario siguen funcionando; si alguien escribe un comentario se avisa que falta ejecutarlo.
-- =====================================================================
ALTER TABLE INV_SUMINISTRO_EGRESO_CAB ADD (COMENTARIO VARCHAR2(500));

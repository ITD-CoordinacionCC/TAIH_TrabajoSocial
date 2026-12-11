using Microsoft.AspNetCore.SignalR;

namespace TAIH_TrabajoSocial.Api.Hubs;

// Hub de notificaciones en TIEMPO REAL para la bandeja de Trabajo Social.
// El frontend se conecta por WebSocket y recibe el evento "nuevaNotificacion"
// cuando llega una solicitud de intervención o un aviso de otro módulo.
public class NotificacionesHub : Hub { }

// Carga útil de la notificación en vivo.
public record NotificacionTiempoReal(
    string Tipo,        // "solicitud" | "aviso"
    string? Folio,
    string? Modulo,
    string Resumen,
    DateTime Fecha);

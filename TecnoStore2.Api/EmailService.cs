using MimeKit;
using MailKit.Net.Smtp;
using TecnoStoreBackend.Models;

namespace TecnoStoreBackend
{
    public class EmailService
    {
        private readonly IConfiguration _configuration;
        private readonly ILogger<EmailService> _logger;

        public EmailService(IConfiguration configuration, ILogger<EmailService> logger)
        {
            _configuration = configuration;
            _logger = logger;
        }

        public async Task EnviarCorreoConfirmacionAsync(string emailCliente, int ordenId, byte[] pdfFactura)
        {
            string? cuenta = _configuration["Email:User"];
            string? contrasena = _configuration["Email:AppPassword"];

            if (string.IsNullOrWhiteSpace(cuenta) || string.IsNullOrWhiteSpace(contrasena))
            {
                _logger.LogWarning("Email sin configurar: no se envía el comprobante de la orden {OrdenId}", ordenId);
                return;
            }

            var mensaje = new MimeMessage();
            
            
            mensaje.From.Add(new MailboxAddress("TecnoStore Argentina", cuenta));
            mensaje.To.Add(new MailboxAddress("Cliente", emailCliente));
            mensaje.Subject = $"¡Tu pago fue aprobado! - Pedido #{ordenId} 🎉";

            var bodyBuilder = new BodyBuilder
            {
                HtmlBody = $@"
                    <div style='font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto; border: 1px solid #ddd; border-radius: 8px; padding: 20px;'>
                        <h2 style='color: #3483FA; text-align: center;'>¡Gracias por tu compra!</h2>
                        <p>Hola,</p>
                        <p>Te informamos que recibimos correctamente el pago de tu <strong>Orden #{ordenId}</strong>.</p>
                        <p>Nuestro equipo de logística ya está preparando tus componentes de hardware para despacharlos lo antes posible.</p>
                        <div style='background-color: #f9f9f9; padding: 15px; border-left: 4px solid #3483FA; margin: 20px 0;'>
                            <strong>¿Qué pasa ahora?</strong><br>
                            En el transcurso de las próximas horas te enviaremos el código de seguimiento del correo para que puedas trackear tu paquete.
                        </div>
                        <p>Adjunto a este correo vas a encontrar el <strong>comprobante</strong> correspondiente a tu compra en formato PDF.</p>
                        <br>
                        <hr style='border: 0; border-top: 1px solid #eee;'>
                        <p style='font-size: 11px; color: #777; text-align: center;'>TecnoStore - Córdoba, Argentina. Por favor no respondas a este correo automático.</p>
                    </div>"
            };

            
            bodyBuilder.Attachments.Add($"Comprobante_TecnoStore_{ordenId}.pdf", pdfFactura, new ContentType("application", "pdf"));
            mensaje.Body = bodyBuilder.ToMessageBody();

            using var client = new SmtpClient();
            try
            {
                
                await client.ConnectAsync("smtp.gmail.com", 587, MailKit.Security.SecureSocketOptions.StartTls);
                await client.AuthenticateAsync(cuenta, contrasena);
                await client.SendAsync(mensaje);
            }
            finally
            {
                await client.DisconnectAsync(true);
            }
        }
    }
}
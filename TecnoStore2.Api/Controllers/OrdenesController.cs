using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using MercadoPago.Client.Preference;
using MercadoPago.Resource.Preference;
using MercadoPago.Client.Payment;
using MercadoPago.Resource.Payment;
using TecnoStoreBackend.Data;
using TecnoStoreBackend.DTOs;
using TecnoStoreBackend.Models;
using TecnoStoreBackend; 

namespace TecnoStoreBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class OrdenesController : ControllerBase
    {
        private const decimal CostoEnvio = 2500.00m;

        private readonly TecnoStoreContext _context;
        private readonly IConfiguration _configuration;
        private readonly FacturaService _facturaService;
        private readonly EmailService _emailService;
        private readonly ILogger<OrdenesController> _logger;

        public OrdenesController(
            TecnoStoreContext context,
            IConfiguration configuration,
            FacturaService facturaService,
            EmailService emailService,
            ILogger<OrdenesController> logger)
        {
            _context = context;
            _configuration = configuration;
            _facturaService = facturaService;
            _emailService = emailService;
            _logger = logger;
        }

        private int ObtenerUsuarioId()
        {
            var claimId = User.FindFirstValue(ClaimTypes.NameIdentifier)
                          ?? User.FindFirstValue(ClaimTypes.Name)
                          ?? User.FindFirst("id")?.Value;

            if (string.IsNullOrEmpty(claimId))
            {
                var cualquierClaimId = User.Claims.FirstOrDefault(c => c.Type.ToLower().Contains("id") || c.Type.ToLower().Contains("nameidentifier"))?.Value;
                if (!string.IsNullOrEmpty(cualquierClaimId) && int.TryParse(cualquierClaimId, out int idInferred))
                {
                    return idInferred;
                }
                throw new UnauthorizedAccessException("No se pudo encontrar el ID del usuario en el Token JWT.");
            }

            int.TryParse(claimId, out int resultadoId);
            return resultadoId;
        }

        private async Task<string> CrearLinkDePagoAsync(Orden orden)
        {
            var emailPagador = _configuration["MercadoPago:TestPayerEmail"];
            if (string.IsNullOrWhiteSpace(emailPagador))
            {
                emailPagador = User.FindFirstValue(ClaimTypes.Email) ?? User.FindFirst("email")?.Value;
            }

            var request = new PreferenceRequest
            {
                Items = new List<PreferenceItemRequest>
                {
                    new PreferenceItemRequest
                    {
                        Title = $"TecnoStore - Orden #{orden.Id}",
                        Quantity = 1,
                        CurrencyId = "ARS",
                        UnitPrice = orden.Total
                    }
                },
                Payer = new PreferencePayerRequest { Email = emailPagador },
                ExternalReference = orden.Id.ToString()
            };

            // Mercado Pago necesita una URL pública para avisar del pago (en desarrollo, ngrok)
            var urlPublica = _configuration["App:PublicUrl"]?.TrimEnd('/');
            if (!string.IsNullOrWhiteSpace(urlPublica))
            {
                var resultado = $"{urlPublica}/api/Ordenes/resultado-pago";
                request.NotificationUrl = $"{urlPublica}/api/Ordenes/webhook";
                request.BackUrls = new PreferenceBackUrlsRequest
                {
                    Success = resultado,
                    Failure = resultado,
                    Pending = resultado
                };
                request.AutoReturn = "approved";
            }
            else
            {
                _logger.LogWarning("Falta App:PublicUrl: Mercado Pago no va a poder avisar del pago de la orden {OrdenId}", orden.Id);
            }

            Preference preference = await new PreferenceClient().CreateAsync(request);
            return preference.InitPoint;
        }

        [HttpPost]
        [Authorize]
        public async Task<IActionResult> GenerarOrden([FromBody] CrearOrdenRequest request)
        {
            Orden orden;
            try
            {
                int usuarioId = ObtenerUsuarioId();

                var carrito = await _context.Carritos
                    .Include(c => c.Items)
                        .ThenInclude(i => i.Producto)
                    .FirstOrDefaultAsync(c => c.UsuarioId == usuarioId);
                if (carrito == null || !carrito.Items.Any()) return BadRequest("Carrito vacío.");

                foreach (var item in carrito.Items)
                {
                    if (item.Cantidad < 1)
                        return BadRequest($"Cantidad inválida para {item.Producto.Nombre}.");
                    if (!item.Producto.Activo || item.Producto.Stock < item.Cantidad)
                        return BadRequest($"No hay stock suficiente de {item.Producto.Nombre}.");
                }

                // Se cobra el precio actual del producto, el mismo que muestra el carrito
                decimal subtotal = carrito.Items.Sum(i => i.Cantidad * i.Producto.Precio);
                decimal total = subtotal + CostoEnvio;

                orden = new Orden
                {
                    UsuarioId = usuarioId,
                    Subtotal = subtotal,
                    CostoEnvio = CostoEnvio,
                    Total = total,
                    DireccionEnvio = request.DireccionEnvio,
                    Ciudad = request.Ciudad,
                    CodigoPostal = request.CodigoPostal,
                    dni = request.Dni,
                    Estado = EstadosOrden.Pendiente,
                    FechaCreacion = DateTime.Now,
                    Items = carrito.Items.Select(i => new ItemOrden
                    {
                        ProductoId = i.ProductoId,
                        Cantidad = i.Cantidad,
                        PrecioUnitario = i.Producto.Precio,
                        Subtotal = i.Cantidad * i.Producto.Precio
                    }).ToList(),
                    Pago = new Pago
                    {
                        Monto = total,
                        Estado = "pendiente",
                        TransaccionId = "PENDIENTE-" + Guid.NewGuid().ToString("N"),
                        FechaPago = null
                    }
                };

                // Un solo SaveChanges: la orden, sus items, el pago y el vaciado del carrito
                // se guardan todos juntos o no se guarda nada.
                _context.Ordenes.Add(orden);
                _context.ItemsCarrito.RemoveRange(carrito.Items);
                await _context.SaveChangesAsync();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error al generar la orden");
                return StatusCode(500, "No se pudo generar la orden.");
            }

            try
            {
                return Ok(new { ordenId = orden.Id, initPoint = await CrearLinkDePagoAsync(orden) });
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Mercado Pago no generó el link de la orden {OrdenId}", orden.Id);
                return StatusCode(502, "La orden quedó guardada, pero Mercado Pago no respondió. Reintentá el pago desde Mis Pedidos.");
            }
        }

        [HttpGet]
        [Authorize]
        public async Task<IActionResult> Historial()
        {
            try
            {
                int usuarioId = ObtenerUsuarioId();
                var ordenes = await _context.Ordenes
                    .Include(o => o.Items)
                        .ThenInclude(i => i.Producto) 
                    .Where(o => o.UsuarioId == usuarioId)
                    .OrderByDescending(o => o.FechaCreacion)
                    .AsNoTracking() 
                    .ToListAsync();

                return Ok(ordenes);
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error al obtener el historial real de órdenes: {ex.Message}");
            }
        }

        [HttpGet("{id}")]
        [Authorize]
        public async Task<IActionResult> Detalle(int id)
        {
            try
            {
                int usuarioId = ObtenerUsuarioId();
                var orden = await _context.Ordenes.Include(o => o.Items).ThenInclude(i => i.Producto)
                    .FirstOrDefaultAsync(o => o.Id == id && o.UsuarioId == usuarioId);
                if (orden == null) return NotFound();
                return Ok(orden);
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error al obtener detalle de orden: {ex.Message}");
            }
        }

        [HttpGet("admin/todas")]
        [Authorize(Roles = "admin")]
        public async Task<IActionResult> ObtenerTodasLasOrdenesAdmin()
        {
            try
            {
                var ordenes = await _context.Ordenes
                    .OrderByDescending(o => o.FechaCreacion)
                    .ToListAsync();

                return Ok(ordenes);
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error al obtener el listado global de órdenes: {ex.Message}");
            }
        }

        [HttpPost("{id}/reintentar-pago")]
        [Authorize]
        public async Task<IActionResult> ReintentarPago(int id)
        {
            try
            {
                int usuarioId = ObtenerUsuarioId();

                var ordenExistente = await _context.Ordenes.FirstOrDefaultAsync(o => o.Id == id && o.UsuarioId == usuarioId);
                if (ordenExistente == null) return NotFound("La orden no existe.");
                if (ordenExistente.Estado != EstadosOrden.Pendiente) return BadRequest("Esta orden no está pendiente de pago.");

                return Ok(new { ordenId = ordenExistente.Id, initPoint = await CrearLinkDePagoAsync(ordenExistente) });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error al regenerar preferencia en Mercado Pago: {ex.Message}");
            }
        }

        [HttpGet("resultado-pago")]
        public IActionResult ResultadoPago()
        {
            return Content(
                "<!doctype html><html lang='es'><meta charset='utf-8'><meta name='viewport' content='width=device-width'>" +
                "<title>TecnoStore</title><body style='font-family:sans-serif;text-align:center;padding:48px 16px'>" +
                "<h1>Listo</h1><p>Volvé a la app y mirá el estado en Mis Pedidos.</p></body></html>",
                "text/html; charset=utf-8");
        }

        // Si algo falla se responde 500 a propósito: así Mercado Pago vuelve a mandar el aviso.
        [HttpPost("webhook")]
        public async Task<IActionResult> Webhook()
        {
            try
            {
                var (tipo, id) = await LeerNotificacionAsync();
                if (tipo != "payment" || !long.TryParse(id, out long pagoId)) return Ok();

                // El aviso solo trae un ID. El estado real se le pregunta a Mercado Pago.
                Payment payment = await new PaymentClient().GetAsync(pagoId);

                if (payment.Status != "approved" || !int.TryParse(payment.ExternalReference, out int ordenId))
                {
                    _logger.LogInformation("Pago {PagoId} sin aprobar o sin orden asociada: {Estado}", pagoId, payment.Status);
                    return Ok();
                }

                var orden = await AprobarOrdenAsync(ordenId, payment);
                if (orden != null) await EnviarComprobanteAsync(orden, payment.Payer?.Email);

                return Ok();
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error al procesar el webhook de Mercado Pago");
                return StatusCode(500);
            }
        }

        private async Task<(string? tipo, string? id)> LeerNotificacionAsync()
        {
            string? tipo = Request.Query["topic"].FirstOrDefault() ?? Request.Query["type"].FirstOrDefault();
            string? id = Request.Query["id"].FirstOrDefault() ?? Request.Query["data.id"].FirstOrDefault();

            if (!Request.HasJsonContentType()) return (tipo, id);

            using var reader = new StreamReader(Request.Body);
            string body = await reader.ReadToEndAsync();
            if (string.IsNullOrWhiteSpace(body)) return (tipo, id);

            using var json = System.Text.Json.JsonDocument.Parse(body);
            var root = json.RootElement;

            if (root.TryGetProperty("action", out var action) && action.GetString()?.Contains("payment") == true)
                tipo = "payment";
            if (root.TryGetProperty("data", out var data) && data.TryGetProperty("id", out var dataId))
                id = dataId.ToString();

            return (tipo, id);
        }

        // Devuelve la orden solo la primera vez que se aprueba; si no hay nada que hacer, null.
        private async Task<Orden?> AprobarOrdenAsync(int ordenId, Payment payment)
        {
            await using var transaccion = await _context.Database.BeginTransactionAsync();

            decimal montoPagado = payment.TransactionAmount ?? 0m;

            // El cambio de estado se hace en un único UPDATE condicionado a "pendiente".
            // Si Mercado Pago repite el aviso, o llegan dos a la vez, solo uno modifica la fila.
            int filas = await _context.Ordenes
                .Where(o => o.Id == ordenId && o.Estado == EstadosOrden.Pendiente && o.Total <= montoPagado)
                .ExecuteUpdateAsync(s => s.SetProperty(o => o.Estado, EstadosOrden.PagoAprobado));

            if (filas == 0)
            {
                _logger.LogWarning("Pago {PagoId} ignorado: la orden {OrdenId} no existe, no está pendiente o el monto no alcanza", payment.Id, ordenId);
                return null;
            }

            var orden = await _context.Ordenes
                .Include(o => o.Usuario)
                .Include(o => o.Pago)
                .Include(o => o.Items)
                    .ThenInclude(i => i.Producto)
                .FirstAsync(o => o.Id == ordenId);

            if (orden.Pago != null)
            {
                orden.Pago.Estado = "aprobado";
                orden.Pago.TransaccionId = payment.Id.ToString();
                orden.Pago.FechaPago = DateTime.Now;
            }

            foreach (var item in orden.Items)
            {
                int descontado = await _context.Productos
                    .Where(p => p.Id == item.ProductoId && p.Stock >= item.Cantidad)
                    .ExecuteUpdateAsync(s => s.SetProperty(p => p.Stock, p => p.Stock - item.Cantidad));

                if (descontado == 0)
                {
                    // Se pagó, pero otro cliente se llevó las últimas unidades mientras tanto
                    _logger.LogWarning("Orden {OrdenId} pagada sin stock suficiente de {Producto}", ordenId, item.Producto.Nombre);
                }
            }

            await _context.SaveChangesAsync();
            await transaccion.CommitAsync();
            return orden;
        }

        // El pago ya quedó guardado: si falla el mail, no se deshace nada.
        private async Task EnviarComprobanteAsync(Orden orden, string? emailPagador)
        {
            try
            {
                byte[] pdf = _facturaService.GenerarFacturaPdf(orden);
                await _emailService.EnviarCorreoConfirmacionAsync(emailPagador ?? orden.Usuario.Email, orden.Id, pdf);
            }
            catch (Exception ex)
            {
                _logger.LogWarning(ex, "No se pudo enviar el comprobante de la orden {OrdenId}", orden.Id);
            }
        }
    }
}

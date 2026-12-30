using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TecnoStoreBackend.Data;
using TecnoStoreBackend.DTOs;
using TecnoStoreBackend.Models;

namespace TecnoStoreBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class CarritoController : ControllerBase
    {
        private readonly TecnoStoreContext _context;

        public CarritoController(TecnoStoreContext context)
        {
            _context = context;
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

        [HttpGet]
        public async Task<IActionResult> VerCarrito()
        {
            try
            {
                int usuarioId = ObtenerUsuarioId();
                
                var carrito = await _context.Carritos
                    .AsNoTracking()
                    .Include(c => c.Items)
                    .ThenInclude(i => i.Producto)
                    .FirstOrDefaultAsync(c => c.UsuarioId == usuarioId);

                if (carrito == null || !carrito.Items.Any())
                    return Ok(new { items = new List<object>(), total = 0.0 });

                var itemsDto = carrito.Items.Select(i => {
                    double precio = i.Producto != null ? Convert.ToDouble(i.Producto.Precio) : Convert.ToDouble(i.PrecioUnitario);
                    int cantidad = i.Cantidad;

                    return new {
                        Id = i.Id,
                        ProductoId = i.ProductoId,
                        Nombre = i.Producto != null ? i.Producto.Nombre : "Componente de PC",
                        Cantidad = cantidad,
                        PrecioUnitario = precio,
                        ImagenUrl = i.Producto != null ? i.Producto.ImagenUrl : "",
                        Subtotal = precio * cantidad
                    };
                }).ToList();

                double totalGeneral = itemsDto.Sum(i => i.Subtotal);
                return Ok(new { items = itemsDto, total = totalGeneral });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error interno en VerCarrito: {ex.Message}");
            }
        }

        [HttpPost("items")]
        public async Task<IActionResult> AgregarAlCarrito([FromBody] AgregarItemDto request)
        {
            if (request == null || request.Cantidad < 1)
                return BadRequest("La cantidad debe ser mayor o igual a 1.");

            try
            {
                int usuarioId = ObtenerUsuarioId();
                
                var producto = await _context.Productos.FindAsync(request.ProductoId);

                if (producto == null || !producto.Activo || producto.Stock < request.Cantidad)
                    return BadRequest("Producto no disponible o sin stock.");

                var carrito = await _context.Carritos.FirstOrDefaultAsync(c => c.UsuarioId == usuarioId);
                if (carrito == null)
                {
                    carrito = new Carrito { UsuarioId = usuarioId };
                    _context.Carritos.Add(carrito);
                    await _context.SaveChangesAsync();
                }

                var itemExistente = await _context.ItemsCarrito
                    .FirstOrDefaultAsync(i => i.CarritoId == carrito.Id && i.ProductoId == request.ProductoId);

                if ((itemExistente?.Cantidad ?? 0) + request.Cantidad > producto.Stock)
                    return BadRequest("No hay stock suficiente para esa cantidad.");

                if (itemExistente != null)
                {
                    itemExistente.Cantidad += request.Cantidad;
                }
                else
                {
                    _context.ItemsCarrito.Add(new ItemCarrito {
                        CarritoId = carrito.Id, 
                        ProductoId = producto.Id,
                        Cantidad = request.Cantidad, 
                        PrecioUnitario = producto.Precio
                    });
                }

                await _context.SaveChangesAsync();
                return Ok(new { mensaje = "Agregado al carrito con éxito." });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error interno en AgregarAlCarrito: {ex.Message}");
            }
        }

    
        [HttpPut("items/{productoId}")]
        public async Task<IActionResult> ActualizarCantidad(int productoId, [FromBody] ActualizarCantidadDto req)
        {
            if (req == null || req.Cantidad < 1)
                return BadRequest("La cantidad debe ser mayor o igual a 1.");

            try
            {
                int usuarioId = ObtenerUsuarioId();

                
                var carrito = await _context.Carritos.FirstOrDefaultAsync(c => c.UsuarioId == usuarioId);
                if (carrito == null) return NotFound("Carrito no encontrado.");

                
                var item = await _context.ItemsCarrito
                    .FirstOrDefaultAsync(i => i.CarritoId == carrito.Id && i.ProductoId == productoId);

                if (item == null) return NotFound("El producto no está en tu carrito.");

                
                var producto = await _context.Productos.FindAsync(productoId);
                if (producto == null || !producto.Activo || producto.Stock < req.Cantidad)
                    return BadRequest("No hay stock suficiente para esa cantidad.");

                item.Cantidad = req.Cantidad;
                await _context.SaveChangesAsync();

                return Ok(new { mensaje = "Cantidad modificada con éxito." });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error interno en ActualizarCantidad: {ex.Message}");
            }
        }

        
        [HttpDelete("items/{productoId}")]
        public async Task<IActionResult> EliminarItemCarrito(int productoId)
        {
            try
            {
                int usuarioId = ObtenerUsuarioId();

                var carrito = await _context.Carritos.FirstOrDefaultAsync(c => c.UsuarioId == usuarioId);
                if (carrito == null) return NotFound("Carrito no encontrado.");

                var item = await _context.ItemsCarrito
                    .FirstOrDefaultAsync(i => i.CarritoId == carrito.Id && i.ProductoId == productoId);

                if (item == null) return NotFound("El componente no existe en el carrito.");

                
                _context.ItemsCarrito.Remove(item);
                await _context.SaveChangesAsync();

                return Ok(new { mensaje = "Producto eliminado del carrito correctamente." });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Error interno en EliminarItemCarrito: {ex.Message}");
            }
        }
    }
}
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using TecnoStoreBackend.Data;
using TecnoStoreBackend.DTOs;
using TecnoStoreBackend.Models;

namespace TecnoStoreBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize] 
    public class AdminController : ControllerBase
    {
        private readonly TecnoStoreContext _context;

        public AdminController(TecnoStoreContext context)
        {
            _context = context;
        }

        private bool EsAdministrador()
        {
            return User.Claims.Any(c => 
                (c.Type == "role" || c.Type == "rol" || c.Type == "http://schemas.microsoft.com/ws/2008/06/identity/claims/role") 
                && c.Value.ToLower() == "admin");
        }

        // --- PRODUCTOS ---

        [HttpGet("productos")]
        public async Task<IActionResult> GetProductos()
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            var productos = await _context.Productos
                .OrderByDescending(p => p.Id)
                .ToListAsync();

            return Ok(productos);
        }

        [HttpPost("productos")]
        public async Task<IActionResult> CrearProducto([FromBody] EditarProductoDto dto)
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            if (dto == null) return BadRequest("Los datos del producto son inválidos.");

            var nuevoProducto = new Producto
            {
                Id = 0, 
                Nombre = dto.Nombre,
                Descripcion = dto.Descripcion,
                Precio = dto.Precio,
                Stock = dto.Stock,
                Categoria = dto.Categoria,
                Marca = string.IsNullOrEmpty(dto.Marca) ? "Genérico" : dto.Marca,
                Activo = true,
                Estado = dto.Stock > 0 ? "disponible" : "sin_stock",
                ImagenUrl = dto.ImagenUrl ?? string.Empty 
            };

            _context.Productos.Add(nuevoProducto);
            await _context.SaveChangesAsync();
            return Ok(nuevoProducto);
        }

        [HttpPut("productos/{id}")]
        public async Task<IActionResult> EditarProducto(int id, [FromBody] EditarProductoDto dto)
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            if (dto == null) return BadRequest("Los datos enviados son inválidos.");

            var p = await _context.Productos.FindAsync(id);
            if (p == null) return NotFound();

            p.Nombre = dto.Nombre;
            p.Descripcion = dto.Descripcion;
            p.Precio = dto.Precio;
            p.Stock = dto.Stock;
            p.Categoria = dto.Categoria;
            p.Marca = string.IsNullOrEmpty(dto.Marca) ? "Genérico" : dto.Marca;
            p.Estado = p.Stock > 0 ? "disponible" : "sin_stock";
            p.ImagenUrl = dto.ImagenUrl ?? string.Empty; 

            await _context.SaveChangesAsync();
            return Ok(p);
        }

        [HttpPatch("productos/{id}/desactivar")]
        public async Task<IActionResult> DesactivarProducto(int id)
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            var p = await _context.Productos.FindAsync(id);
            if (p == null) return NotFound();
            
            p.Activo = false; 
            p.Estado = "inactivo";
            
            await _context.SaveChangesAsync();
            return Ok();
        }

        
        [HttpDelete("productos/{id}")]
        public async Task<IActionResult> EliminarProducto(int id)
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            try
            {
                var producto = await _context.Productos.FindAsync(id);
                if (producto == null)
                {
                    return NotFound(new { mensaje = "El producto no existe." });
                }

                _context.Productos.Remove(producto);
                await _context.SaveChangesAsync();

                return Ok(new { mensaje = "Producto eliminado físicamente con éxito de MySQL." });
            }
            catch (Exception ex)
            {
                
                return StatusCode(500, new { 
                    mensaje = "No se puede borrar el hardware porque está asociado a una orden histórica. Probá desactivándolo.", 
                    error = ex.Message 
                });
            }
        }

        [HttpGet("ordenes")]
        public async Task<IActionResult> ListarOrdenes()
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            var ordenes = await _context.Ordenes.Include(o => o.Usuario)
                .OrderByDescending(o => o.FechaCreacion)
                .Select(o => new {
                    o.Id, 
                    Cliente = o.Usuario.Nombre, 
                    o.Usuario.Email, 
                    o.FechaCreacion, 
                    o.Estado, 
                    o.Total, 
                    o.DireccionEnvio, 
                    o.Ciudad,
                    o.dni 
                }).ToListAsync();
                
            return Ok(ordenes);
        }

        [HttpPatch("ordenes/{id}/estado")]
        public async Task<IActionResult> ActualizarEstado(int id, [FromBody] ActualizarEstadoDto req)
        {
            if (!EsAdministrador())
            {
                return StatusCode(403, new { mensaje = "No tenés permisos de administrador. Filtro manual." });
            }

            var orden = await _context.Ordenes.FindAsync(id);
            if (orden == null) return NotFound();

            var nuevoEstado = (req.Estado ?? "").Trim().ToLower();
            if (!EstadosOrden.Todos.Contains(nuevoEstado))
                return BadRequest(new { mensaje = "Estado de orden inválido." });

            orden.Estado = nuevoEstado;
            if (orden.Estado == EstadosOrden.Enviada && !string.IsNullOrEmpty(req.NumeroSeguimiento))
                orden.NumeroSeguimiento = req.NumeroSeguimiento;

            await _context.SaveChangesAsync();
            return Ok();
        }
    }
}
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using TecnoStoreBackend.Data;
using TecnoStoreBackend.Models;

namespace TecnoStoreBackend.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class ProductosController : ControllerBase
    {
        private readonly TecnoStoreContext _context;

        public ProductosController(TecnoStoreContext context)
        {
            _context = context;
        }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<Producto>>> GetProductosActivos()
        {
            
            return await _context.Productos
                .Where(p => p.Activo 
                         && (p.Estado.ToLower() == "disponible" || p.Estado.ToLower() == "nuevo") 
                         && p.Stock > 0)
                .OrderByDescending(p => p.Id) 
                .ToListAsync();
        }
        
        [HttpGet("{id}")]
        public async Task<ActionResult<Producto>> GetProducto(int id)
        {
            var producto = await _context.Productos.FindAsync(id);
            if (producto == null || !producto.Activo) return NotFound();
            return producto;
        }
    }
}
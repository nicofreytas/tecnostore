using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace TecnoStoreBackend.Models
{
    [Table("usuario")] 
    public class Usuario
    {
        [Key] public int Id { get; set; }
        [Required] public string Email { get; set; } = string.Empty;
        [Required] public string PasswordHash { get; set; } = string.Empty;
        [Required] public string Nombre { get; set; } = string.Empty;
        public string Rol { get; set; } = "cliente";
        public string? Telefono { get; set; }
        public string? DireccionEnvio { get; set; }
        public DateTime FechaRegistro { get; set; } = DateTime.Now;
        public bool Activo { get; set; } = true;
        
        public Carrito? Carrito { get; set; }
    }

    [Table("producto")] 
    public class Producto
    {
        [Key] public int Id { get; set; }
        [Required] public string Nombre { get; set; } = string.Empty;
        [Required] public string Descripcion { get; set; } = string.Empty;
        [Required] public decimal Precio { get; set; }
        [Required] public string Categoria { get; set; } = string.Empty;
        [Required] public string Marca { get; set; } = string.Empty;
        [Required] public int Stock { get; set; }
        public string Estado { get; set; } = "disponible";
        public DateTime FechaAlta { get; set; } = DateTime.Now;
        public bool Activo { get; set; } = true;

        [Column("imagenUrl")]
        public string? ImagenUrl { get; set; } 
    }

    [Table("carrito")] 
    public class Carrito
    {
        [Key] public int Id { get; set; }
        [Required] public int UsuarioId { get; set; }
        public DateTime FechaCreacion { get; set; } = DateTime.Now;
        public DateTime FechaActualizacion { get; set; } = DateTime.Now;

        public Usuario Usuario { get; set; } = null!;
        public ICollection<ItemCarrito> Items { get; set; } = new List<ItemCarrito>();
    }

    [Table("item_carrito")] 
    public class ItemCarrito
    {
        [Key] public int Id { get; set; }
        [Required] public int CarritoId { get; set; }
        [Required] public int ProductoId { get; set; }
        [Required] public int Cantidad { get; set; }
        [Required] public decimal PrecioUnitario { get; set; }
        public DateTime FechaAgregado { get; set; } = DateTime.Now;

        public Producto Producto { get; set; } = null!;
    }

    [Table("orden")] 
    public class Orden
    {
        [Key] public int Id { get; set; }
        [Required] public int UsuarioId { get; set; }

        
        [Column("estado")]
        public string Estado { get; set; } = "pendiente";

        [Required] public decimal Subtotal { get; set; }
        [Required] public decimal CostoEnvio { get; set; }
        [Required] public decimal Total { get; set; }
        [Required] public string DireccionEnvio { get; set; } = string.Empty;
        [Required] public string Ciudad { get; set; } = string.Empty;
        [Required] public string CodigoPostal { get; set; } = string.Empty;
        
        public string dni { get; set; } = string.Empty;

        public string? NumeroSeguimiento { get; set; }
        public DateTime FechaCreacion { get; set; } = DateTime.Now;

        public Usuario Usuario { get; set; } = null!;
        public ICollection<ItemOrden> Items { get; set; } = new List<ItemOrden>();
        public Pago? Pago { get; set; }
    }

    [Table("item_orden")] 
    public class ItemOrden
    {
        [Key] public int Id { get; set; }
        [Required] public int OrdenId { get; set; }
        [Required] public int ProductoId { get; set; }
        [Required] public int Cantidad { get; set; }
        [Required] public decimal PrecioUnitario { get; set; }
        [Required] public decimal Subtotal { get; set; }

        public Producto Producto { get; set; } = null!;
    }

    [Table("pago")] 
    public class Pago
    {
        [Key] public int Id { get; set; }
        [Required] public int OrdenId { get; set; }
        [Required] public decimal Monto { get; set; }
        public string Metodo { get; set; } = "mercadopago";

        
        [Column("estado")]
        public string Estado { get; set; } = "pendiente";

        public string? TransaccionId { get; set; }
        public DateTime? FechaPago { get; set; }

        public Orden Orden { get; set; } = null!;
    }
}
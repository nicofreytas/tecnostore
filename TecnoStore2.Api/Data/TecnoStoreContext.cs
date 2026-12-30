using Microsoft.EntityFrameworkCore;
using TecnoStoreBackend.Models;

namespace TecnoStoreBackend.Data
{
    public class TecnoStoreContext : DbContext
    {
        public TecnoStoreContext(DbContextOptions<TecnoStoreContext> options) : base(options) { }

        public DbSet<Usuario> Usuarios { get; set; }
        public DbSet<Producto> Productos { get; set; }
        public DbSet<Carrito> Carritos { get; set; }
        public DbSet<ItemCarrito> ItemsCarrito { get; set; }
        public DbSet<Orden> Ordenes { get; set; }
        public DbSet<ItemOrden> ItemsOrden { get; set; }
        public DbSet<Pago> Pagos { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            
            modelBuilder.Entity<Usuario>()
                .HasOne(u => u.Carrito)
                .WithOne(c => c.Usuario)
                .HasForeignKey<Carrito>(c => c.UsuarioId);

            modelBuilder.Entity<Carrito>()
                .Property(c => c.UsuarioId).HasColumnName("usuario_id");
            modelBuilder.Entity<Carrito>()
                .Property(c => c.FechaCreacion).HasColumnName("fecha_creacion");
            modelBuilder.Entity<Carrito>()
                .Property(c => c.FechaActualizacion).HasColumnName("fecha_actualizacion");

            
            modelBuilder.Entity<ItemCarrito>()
                .HasOne(i => i.Producto)
                .WithMany()
                .HasForeignKey(i => i.ProductoId);

            modelBuilder.Entity<ItemCarrito>()
                .Property(i => i.CarritoId).HasColumnName("carrito_id");
            modelBuilder.Entity<ItemCarrito>()
                .Property(i => i.ProductoId).HasColumnName("producto_id");
            modelBuilder.Entity<ItemCarrito>()
                .Property(i => i.PrecioUnitario).HasColumnName("precio_unitario");
            modelBuilder.Entity<ItemCarrito>()
                .Property(i => i.FechaAgregado).HasColumnName("fecha_agregado");

            
            modelBuilder.Entity<Orden>()
                .HasOne(o => o.Pago)
                .WithOne(p => p.Orden)
                .HasForeignKey<Pago>(p => p.OrdenId);

            modelBuilder.Entity<Orden>().Property(o => o.UsuarioId).HasColumnName("usuario_id");
            modelBuilder.Entity<Orden>().Property(o => o.CostoEnvio).HasColumnName("costo_envio");
            modelBuilder.Entity<Orden>().Property(o => o.DireccionEnvio).HasColumnName("direccion_envio");
            modelBuilder.Entity<Orden>().Property(o => o.CodigoPostal).HasColumnName("codigo_postal");
            modelBuilder.Entity<Orden>().Property(o => o.NumeroSeguimiento).HasColumnName("numero_seguimiento");
            modelBuilder.Entity<Orden>().Property(o => o.FechaCreacion).HasColumnName("fecha_creacion");

            modelBuilder.Entity<ItemOrden>().Property(io => io.OrdenId).HasColumnName("orden_id");
            modelBuilder.Entity<ItemOrden>().Property(io => io.ProductoId).HasColumnName("producto_id");
            modelBuilder.Entity<ItemOrden>().Property(io => io.PrecioUnitario).HasColumnName("precio_unitario");

            modelBuilder.Entity<Pago>().Property(p => p.OrdenId).HasColumnName("orden_id");
            modelBuilder.Entity<Pago>().Property(p => p.TransaccionId).HasColumnName("transaccion_id");
            modelBuilder.Entity<Pago>().Property(p => p.FechaPago).HasColumnName("fecha_pago");

            
            modelBuilder.Entity<Usuario>().ToTable("usuario");
            modelBuilder.Entity<Carrito>().ToTable("carrito");
            modelBuilder.Entity<ItemCarrito>().ToTable("item_carrito");
            modelBuilder.Entity<Orden>().ToTable("orden");
            modelBuilder.Entity<ItemOrden>().ToTable("item_orden");
            modelBuilder.Entity<Pago>().ToTable("pago");
            modelBuilder.Entity<Producto>().ToTable("producto");

            
            modelBuilder.Entity<Producto>().Property(p => p.FechaAlta).HasColumnName("fecha_alta");
            modelBuilder.Entity<Producto>().Property(p => p.Activo).HasColumnName("activo");
            modelBuilder.Entity<Producto>().Property(p => p.ImagenUrl).HasColumnName("imagenUrl");
        }
    }
}
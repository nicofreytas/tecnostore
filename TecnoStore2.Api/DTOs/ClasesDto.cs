namespace TecnoStoreBackend.DTOs
{
    public class RegistroRequest
    {
        public string Email { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
    }

    public class LoginRequest
    {
        public string Email { get; set; } = string.Empty;
        public string Password { get; set; } = string.Empty;
    }

    public class AuthResponse
    {
        public string Token { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string Nombre { get; set; } = string.Empty;
        public string Rol { get; set; } = string.Empty;
    }

    public class AgregarItemDto
    {
        public int ProductoId { get; set; }
        public int Cantidad { get; set; }
    }

    public class CrearOrdenRequest
    {
        public string DireccionEnvio { get; set; } = string.Empty;
        public string Ciudad { get; set; } = string.Empty;
        public string CodigoPostal { get; set; } = string.Empty;
        
        public string Dni { get; set; } = string.Empty;
    }

    public class CheckoutResponse
    {
        public int OrdenId { get; set; }
        public string InitPoint { get; set; } = string.Empty;
    }

    public class ActualizarEstadoDto
    {
        public string Estado { get; set; } = string.Empty;
        public string? NumeroSeguimiento { get; set; }
    }

    public class EditarProductoDto
    {
        public int Id { get; set; }
        public string Nombre { get; set; } = string.Empty;
        public string Descripcion { get; set; } = string.Empty;
        public decimal Precio { get; set; }
        public int Stock { get; set; }
        public string Categoria { get; set; } = string.Empty;
        public string Marca { get; set; } = string.Empty;
        
        
        public string? ImagenUrl { get; set; }
    }

    public class ActualizarCantidadDto
    {
        public int Cantidad { get; set; }
    }
}
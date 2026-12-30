namespace TecnoStoreBackend.Models
{
    // Mismos valores que el ENUM de la columna orden.estado (database/schema.sql)
    public static class EstadosOrden
    {
        public const string Pendiente = "pendiente";
        public const string PagoAprobado = "pago aprobado";
        public const string Enviada = "enviada";
        public const string Entregado = "entregado";
        public const string Cancelada = "cancelada";

        public static readonly string[] Todos = { Pendiente, PagoAprobado, Enviada, Entregado, Cancelada };
    }
}

using QuestPDF.Fluent;
using QuestPDF.Helpers;
using QuestPDF.Infrastructure;
using TecnoStoreBackend.Models;

namespace TecnoStoreBackend
{
    public class FacturaService
    {
        public byte[] GenerarFacturaPdf(Orden orden)
        {
            
            QuestPDF.Settings.License = LicenseType.Community;

            var documento = Document.Create(container =>
            {
                container.Page(page =>
                {
                    page.Margin(30);
                    page.Size(PageSizes.A4);
                    page.DefaultTextStyle(x => x.FontSize(10).FontFamily("Arial"));

                    // CABECERA
                    page.Header().Row(row =>
                    {
                        row.RelativeItem().Column(col =>
                        {
                            
                            col.Item().Text("TECNOSTORE").FontSize(22).Bold().FontColor(Colors.Blue.Medium);
                            col.Item().Text("Documento de demostración, sin validez fiscal");
                            col.Item().Text("Córdoba, Argentina");
                        });

                        row.ConstantItem(120).Column(col =>
                        {
                            col.Item().Text("COMPROBANTE").FontSize(16).Bold().FontColor(Colors.Grey.Darken3);
                            col.Item().Text($"N°: {orden.Id.ToString().PadLeft(8, '0')}");
                            col.Item().Text($"Fecha: {DateTime.Now:dd/MM/yyyy}");
                        });
                    });

                    
                    page.Content().PaddingVertical(25).Column(col =>
                    {
                        col.Item().Text("Datos del Cliente:").Bold().FontSize(11);
                        col.Item().Text($"DNI / CUIL: {orden.dni}");
                        col.Item().Text($"Destino: {orden.DireccionEnvio}, {orden.Ciudad} ({orden.CodigoPostal})");
                        
                        
                        col.Item().PaddingVertical(10).LineHorizontal(0.5f).LineColor(Colors.Grey.Lighten1);

                        
                        col.Item().Table(tabla =>
                        {
                            tabla.ColumnsDefinition(columns =>
                            {
                                
                                columns.RelativeColumn(4); // Producto
                                columns.RelativeColumn(1); // Cantidad
                                columns.RelativeColumn(2); // Precio Unitario
                                columns.RelativeColumn(2); // Subtotal
                            });

                            
                            tabla.Header(header =>
                            {
                                header.Cell().Background(Colors.Grey.Lighten3).Padding(5).Text("Producto").Bold();
                                header.Cell().Background(Colors.Grey.Lighten3).Padding(5).Text("Cant.").Bold();
                                header.Cell().Background(Colors.Grey.Lighten3).Padding(5).Text("Precio U.").Bold();
                                header.Cell().Background(Colors.Grey.Lighten3).Padding(5).Text("Subtotal").Bold();
                            });

                            
                            if (orden.Items != null)
                            {
                                foreach (var item in orden.Items)
                                {
                                    string nombreProd = item.Producto?.Nombre ?? "Componente de Hardware";
                                    tabla.Cell().Padding(5).Text(nombreProd);
                                    tabla.Cell().Padding(5).Text(item.Cantidad.ToString());
                                    tabla.Cell().Padding(5).Text($"$ {item.PrecioUnitario}");
                                    tabla.Cell().Padding(5).Text($"$ {item.Subtotal}");
                                }
                            }
                        });

                        
                        col.Item().PaddingVertical(15).LineHorizontal(0.5f).LineColor(Colors.Grey.Lighten1);

                        
                        col.Item().AlignRight().Column(totalCol =>
                        {
                            totalCol.Item().Text($"Subtotal: $ {orden.Subtotal}").FontSize(11);
                            totalCol.Item().Text($"Envío: $ {orden.CostoEnvio}").FontSize(11);
                            totalCol.Item().PaddingTop(5).Text($"TOTAL ABONADO: $ {orden.Total}").FontSize(14).Bold().FontColor(Colors.Green.Darken2);
                        });
                    });

                    
                    page.Footer().AlignCenter().Text("Gracias por confiar en TecnoStore. Tu pago fue procesado correctamente.").FontSize(9).Italic().FontColor(Colors.Grey.Darken1);
                });
            });

            return documento.GeneratePdf();
        }
    }
}
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WinMovers.Data;
using WinMovers.Models;
using WinMovers.Models.ViewModels;

namespace WinMovers.Controllers
{
    [Authorize(Roles = $"{Roles.Administrador},{Roles.Empleado}")]
    public class OrdenTrabajoController : Controller
    {
        private readonly WinMoversContext _context;
        private readonly IWebHostEnvironment _env;
        private readonly UserManager<ApplicationUser> _userManager;

        private const long MaxBytes = 10 * 1024 * 1024;
        private static readonly string[] TiposPermitidos =
            ["application/pdf", "image/jpeg", "image/png", "image/webp"];

        public OrdenTrabajoController(WinMoversContext context, IWebHostEnvironment env, UserManager<ApplicationUser> userManager)
        {
            _context = context;
            _env = env;
            _userManager = userManager;
        }

        // Obtiene el Id (int) del usuario autenticado actual, o null si no hay sesi�n.
        private int? ObtenerIdUsuarioActual()
        {
            var idTexto = _userManager.GetUserId(User);
            return idTexto != null ? int.Parse(idTexto) : null;
        }

        // Busca el cliente cuyo nombre coincide con el texto escrito en la orden,
        // ignorando espacios al inicio/fin y mayúsculas/minúsculas.
        // Devuelve null si no hay coincidencia o si hay más de un cliente con ese nombre.
        private async Task<int?> ObtenerIdClientePorNombreAsync(string? nombre)
        {
            var buscado = nombre?.Trim();
            if (string.IsNullOrEmpty(buscado))
                return null;

            var coincidencias = await _context.Clientes
                .Where(c => c.NombreCliente.Trim().ToLower() == buscado.ToLower())
                .Select(c => c.IdCliente)
                .Take(2)
                .ToListAsync();

            return coincidencias.Count == 1 ? coincidencias[0] : null;
        }

        // GET: /OrdenTrabajo
        public async Task<IActionResult> Index()
        {
            var ordenes = await _context.OrdenesTrabajo
                .OrderByDescending(o => o.FechaCreacion)
                .ToListAsync();
            return View(ordenes);
        }

        // GET: /OrdenTrabajo/Create
        public IActionResult Create()
        {
            return View();
        }

        // POST: /OrdenTrabajo/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(OrdenTrabajo orden)
        {
            if (ModelState.IsValid)
            {
                // Verificar si ya existe una orden para la misma fecha
                bool fechaOcupada = await _context.OrdenesTrabajo
                    .AnyAsync(o => o.FechaServicio.HasValue &&
                                   orden.FechaServicio.HasValue &&
                                   o.FechaServicio.Value.Date == orden.FechaServicio.Value.Date);

                if (fechaOcupada)
                {
                    ModelState.AddModelError("FechaServicio",
                        "Ya existe una orden programada para esta fecha.");

                    return View(orden);
                }

                orden.IdCliente = await ObtenerIdClientePorNombreAsync(orden.NombreCliente);

                orden.FechaCreacion = DateTime.Now;

                _context.OrdenesTrabajo.Add(orden);
                await _context.SaveChangesAsync();

                TempData["Success"] = "Orden de Trabajo creada correctamente.";

                return RedirectToAction(nameof(Index));
            }

            return View(orden);
        }

        // GET: /OrdenTrabajo/Edit/5  � incluye archivos
        public async Task<IActionResult> Edit(int id)
        {
            var orden = await _context.OrdenesTrabajo
                .Include(o => o.Archivos)   // <-- nuevo
                .FirstOrDefaultAsync(o => o.IdOrden == id);

            if (orden == null) return NotFound();
            return View(orden);
        }

        // POST: /OrdenTrabajo/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(int id, OrdenTrabajo orden)
        {
            if (id != orden.IdOrden) return NotFound();

            if (!ModelState.IsValid)
                return View(orden);

            var ordenActual = await _context.OrdenesTrabajo
                .Include(o => o.Archivos)
                .FirstOrDefaultAsync(o => o.IdOrden == id);

            if (ordenActual == null) return NotFound();

            // Validar conflicto de fecha/hora (bloqueo total)
            if (orden.FechaServicio.HasValue && !string.IsNullOrEmpty(orden.Hora))
            {
                var conflicto = await _context.OrdenesTrabajo
                    .Where(o => o.IdOrden != id
                             && o.FechaServicio == orden.FechaServicio
                             && o.Hora == orden.Hora
                             && o.Estado != "Completado")
                    .FirstOrDefaultAsync();

                if (conflicto != null)
                {
                    ModelState.AddModelError("", $"Ya existe la orden {conflicto.NumeroOT} ({conflicto.NombreCliente}) " +
                                                  $"programada para esa misma fecha y hora. Elija otro horario.");
                    // Recargar archivos para que la vista no falle
                    orden.Archivos = ordenActual.Archivos;
                    return View(orden);
                }
            }

            // Registrar auditor�a si cambia fecha_servicio o estado
            var cambios = new List<OrdenTrabajoHistorial>();

            var idUsuarioActual = ObtenerIdUsuarioActual();

            if (ordenActual.FechaServicio != orden.FechaServicio)
            {
                cambios.Add(new OrdenTrabajoHistorial
                {
                    IdOrden = id,
                    CampoModificado = "fecha_servicio",
                    ValorAnterior = ordenActual.FechaServicio?.ToString("yyyy-MM-dd") ?? "(sin fecha)",
                    ValorNuevo = orden.FechaServicio?.ToString("yyyy-MM-dd") ?? "(sin fecha)",
                    IdUsuario = idUsuarioActual
                });
            }

            if (ordenActual.Estado != orden.Estado)
            {
                cambios.Add(new OrdenTrabajoHistorial
                {
                    IdOrden = id,
                    CampoModificado = "estado",
                    ValorAnterior = ordenActual.Estado,
                    ValorNuevo = orden.Estado,
                    IdUsuario = idUsuarioActual
                });
            }

            // Actualizar los campos
            ordenActual.NumeroOT = orden.NumeroOT;
            ordenActual.FechaServicio = orden.FechaServicio;
            ordenActual.Fecha = orden.Fecha;
            ordenActual.Hora = orden.Hora;
            ordenActual.NombreCliente = orden.NombreCliente;
            ordenActual.IdCliente = await ObtenerIdClientePorNombreAsync(orden.NombreCliente);
            ordenActual.TelefonoCelular = orden.TelefonoCelular;
            ordenActual.TelefonoResidencia = orden.TelefonoResidencia;
            ordenActual.Compania = orden.Compania;
            ordenActual.TelefonoEmpresa = orden.TelefonoEmpresa;
            ordenActual.Contacto = orden.Contacto;
            ordenActual.DireccionOrigen = orden.DireccionOrigen;
            ordenActual.DireccionDestino = orden.DireccionDestino;
            ordenActual.DetalleServicio = orden.DetalleServicio;
            ordenActual.Materiales = orden.Materiales;
            ordenActual.FacturarA = orden.FacturarA;
            ordenActual.DireccionCobro = orden.DireccionCobro;
            ordenActual.HechoPor = orden.HechoPor;
            ordenActual.Estado = orden.Estado;
            ordenActual.FechaActualizacion = DateTime.Now;

            if (cambios.Any())
                _context.OrdenesTrabajoHistorial.AddRange(cambios);

            await _context.SaveChangesAsync();
            TempData["Success"] = "Orden de Trabajo actualizada correctamente.";
            return RedirectToAction(nameof(Index));
        }

        // POST: /OrdenTrabajo/Delete/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Delete(int id)
        {
            var orden = await _context.OrdenesTrabajo.FindAsync(id);
            if (orden != null)
            {
                _context.OrdenesTrabajo.Remove(orden);
                await _context.SaveChangesAsync();
                TempData["Success"] = "Orden de Trabajo eliminada.";
            }
            return RedirectToAction(nameof(Index));
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> SubirArchivo(int idOrden, IFormFile archivo)
        {
            if (archivo == null || archivo.Length == 0)
            {
                return Json(new { ok = false, mensaje = "No se recibi� ning�n archivo." });
            }

            if (archivo.Length > MaxBytes)
            {
                return Json(new { ok = false, mensaje = "El archivo supera el l�mite de 10 MB permitido." });
            }

            if (!TiposPermitidos.Contains(archivo.ContentType))
            {
                return Json(new { ok = false, mensaje = "Solo se permiten PDF o im�genes (JPG, PNG, WEBP)." });
            }

            var extension = Path.GetExtension(archivo.FileName);
            var nombreGuid = $"{Guid.NewGuid()}{extension}";

            var rutaCarpeta = Path.Combine(_env.WebRootPath, "uploads", "ordenes");
            Directory.CreateDirectory(rutaCarpeta);

            var rutaCompleta = Path.Combine(rutaCarpeta, nombreGuid);

            using (var stream = new FileStream(rutaCompleta, FileMode.Create))
            {
                await archivo.CopyToAsync(stream);
            }

            var registro = new OrdenTrabajoArchivo
            {
                IdOrden = idOrden,
                NombreOriginal = archivo.FileName,
                NombreGuardado = nombreGuid,
                TipoMime = archivo.ContentType,
                TamanioBytes = archivo.Length,
                FechaCarga = DateTime.Now
            };

            _context.OrdenesTrabajosArchivos.Add(registro);
            await _context.SaveChangesAsync();

            // ?? ACTUALIZAR ESTADO DE LA ORDEN
            var numeroOT = await ObtenerNumeroOT(idOrden);

            if (!string.IsNullOrEmpty(numeroOT))
            {
                await ActualizarEstadoOrden(numeroOT);
            }

            return Json(new
            {
                ok = true,
                mensaje = "Documento cargado correctamente."
            });
        }
        private async Task<string?> ObtenerNumeroOT(int idOrden)
        {
            return await _context.OrdenesTrabajo
                .Where(o => o.IdOrden == idOrden)
                .Select(o => o.NumeroOT)
                .FirstOrDefaultAsync();
        }
        // POST: /OrdenTrabajo/EliminarArchivo
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> EliminarArchivo(int idArchivo)
        {
            var archivo = await _context.OrdenesTrabajosArchivos
                .FirstOrDefaultAsync(a => a.IdArchivo == idArchivo);

            if (archivo == null)
                return Json(new { ok = false, mensaje = "El archivo no existe." });

            var rutaCompleta = Path.Combine(_env.WebRootPath, "uploads", "ordenes", archivo.NombreGuardado);

            if (System.IO.File.Exists(rutaCompleta))
                System.IO.File.Delete(rutaCompleta);

            _context.OrdenesTrabajosArchivos.Remove(archivo);
            await _context.SaveChangesAsync();

            return Json(new { ok = true, mensaje = "Documento eliminado correctamente." });
        }

        // GET: /OrdenTrabajo/DescargarArchivo/5
        [HttpGet]
        public async Task<IActionResult> DescargarArchivo(int idArchivo)
        {
            var archivo = await _context.OrdenesTrabajosArchivos
                .FirstOrDefaultAsync(a => a.IdArchivo == idArchivo);

            if (archivo == null) return NotFound();

            var rutaCompleta = Path.Combine(_env.WebRootPath, "uploads", "ordenes", archivo.NombreGuardado);

            if (!System.IO.File.Exists(rutaCompleta)) return NotFound();

            var bytes = await System.IO.File.ReadAllBytesAsync(rutaCompleta);
            return File(bytes, archivo.TipoMime, archivo.NombreOriginal);
        }
        
        

        private async Task ActualizarEstadoOrden(string numeroOT)
        {
            var importacion = await _context.Importaciones
                .Include(i => i.Documentos)
                .FirstOrDefaultAsync(i => i.Referencia == numeroOT);

            var exportacion = await _context.Exportaciones
                .Include(e => e.Documentos)
                .FirstOrDefaultAsync(e => e.Referencia == numeroOT);

            bool importacionCompleta =
                importacion != null &&
                importacion.Documentos.Any() &&
                importacion.Documentos.All(d => d.Completado);

            bool exportacionCompleta =
                exportacion != null &&
                exportacion.Documentos.Any() &&
                exportacion.Documentos.All(d => d.Completado);

            var orden = await _context.OrdenesTrabajo
                .FirstOrDefaultAsync(o => o.NumeroOT == numeroOT);

            if (orden != null)
            {
                orden.Estado = (importacionCompleta && exportacionCompleta)
                    ? "Completado"
                    : "Pendiente";

                orden.FechaActualizacion = DateTime.Now;

                await _context.SaveChangesAsync();
            }
        }

        // GET: /OrdenTrabajo/Historial/5
        public async Task<IActionResult> Historial(int id)
        {
            var orden = await _context.OrdenesTrabajo
                .Include(o => o.Historial)
                    .ThenInclude(h => h.Usuario)
                .FirstOrDefaultAsync(o => o.IdOrden == id);

            if (orden == null) return NotFound();
            return View(orden);
        }

        // GET: /OrdenTrabajo/Details/5
        public async Task<IActionResult> Details(int id)
        {
            var orden = await _context.OrdenesTrabajo
                .Include(o => o.Archivos)
                .Include(o => o.Historial)
                .Include(o => o.Notas)
                .FirstOrDefaultAsync(o => o.IdOrden == id);

            if (orden == null)
                return NotFound();

            return View(orden);
        }

        public async Task<IActionResult> Materiales(int id)
        {
            var orden = await _context.OrdenesTrabajo
                .Include(o => o.MaterialesAsignados)
                    .ThenInclude(m => m.Material)
                .FirstOrDefaultAsync(o => o.IdOrden == id);

            if (orden == null)
                return NotFound();

            ViewBag.Materiales = await _context.Inventario
                .OrderBy(m => m.NombreMaterial)
                .ToListAsync();

            return View(orden);
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> AsignarMaterial(AsignarMaterialViewModel model)
        {
            // 1. Buscar la orden
            var orden = await _context.OrdenesTrabajo
                .FirstOrDefaultAsync(o => o.IdOrden == model.IdOrden);

            if (orden == null)
            {
                TempData["Error"] = "La orden de trabajo no existe.";
                return RedirectToAction(nameof(Index));
            }

            // 2. Buscar el material
            var material = await _context.Inventario
                .FirstOrDefaultAsync(m => m.IdMaterial == model.IdMaterial);

            if (material == null)
            {
                TempData["Error"] = "El material seleccionado no existe.";
                return RedirectToAction(nameof(Materiales),
                    new { id = model.IdOrden });
            }

            // 3. Validar stock
            if (material.Existencias < model.Cantidad)
            {
                TempData["Error"] =
                    $"Stock insuficiente. Disponible: {material.Existencias}";

                return RedirectToAction(nameof(Materiales),
                    new { id = model.IdOrden });
            }

            // 4. Registrar asignaci�n
            var asignacion = new OrdenTrabajoMaterial
            {
                IdOrden = model.IdOrden,
                IdMaterial = model.IdMaterial,
                Cantidad = model.Cantidad,
                FechaAsignacion = DateTime.Now
            };

            _context.OrdenTrabajoMaterial.Add(asignacion);

            // 5. Descontar inventario
            material.Existencias -= model.Cantidad;
            material.FechaActualizacion = DateTime.Now;

            await _context.SaveChangesAsync();

            TempData["Success"] = "Material asignado correctamente.";

            return RedirectToAction(nameof(Materiales),
                new { id = model.IdOrden });
        }

        // POST: /OrdenTrabajo/EliminarMaterial
        // La vista Materiales.cshtml ya publicaba a esta acción, que no existía.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> EliminarMaterial(int idOrdenMaterial)
        {
            var asignacion = await _context.OrdenTrabajoMaterial
                .Include(a => a.Material)
                .FirstOrDefaultAsync(a => a.IdOrdenMaterial == idOrdenMaterial);

            if (asignacion == null)
            {
                TempData["Error"] = "La asignación de material ya no existe.";
                return RedirectToAction(nameof(Index));
            }

            var idOrden = asignacion.IdOrden;

            // Devolver al inventario lo que AsignarMaterial había descontado.
            if (asignacion.Material != null)
            {
                asignacion.Material.Existencias += asignacion.Cantidad;
                asignacion.Material.FechaActualizacion = DateTime.Now;
            }

            _context.OrdenTrabajoMaterial.Remove(asignacion);

            await _context.SaveChangesAsync();

            TempData["Success"] =
                $"Material \"{asignacion.Material?.NombreMaterial}\" eliminado y devuelto al inventario.";

            return RedirectToAction(nameof(Materiales), new { id = idOrden });
        }

        // GET: /OrdenTrabajo/Notas/5
        public async Task<IActionResult> Notas(int id)
        {
            var orden = await _context.OrdenesTrabajo
                .Include(o => o.Notas)
                    .ThenInclude(n => n.Usuario)
                .FirstOrDefaultAsync(o => o.IdOrden == id);

            if (orden == null) return NotFound();
            return View(orden);
        }

        // POST: /OrdenTrabajo/AgregarNota
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> AgregarNota(int idOrden, string contenido)
        {
            if (string.IsNullOrWhiteSpace(contenido))
            {
                TempData["Error"] = "La nota no puede estar vac�a.";
                return RedirectToAction(nameof(Notas), new { id = idOrden });
            }

            var nota = new OrdenTrabajoNota
            {
                IdOrden = idOrden,
                Contenido = contenido.Trim(),
                IdUsuario = ObtenerIdUsuarioActual(),
                FechaCreacion = DateTime.Now
            };

            _context.OrdenesTrabajoNotas.Add(nota);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Nota agregada correctamente.";
            return RedirectToAction(nameof(Notas), new { id = idOrden });
        }

        // POST: /OrdenTrabajo/EditarNota
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> EditarNota(int idNota, int idOrden, string contenido)
        {
            if (string.IsNullOrWhiteSpace(contenido))
            {
                TempData["Error"] = "La nota no puede estar vac�a.";
                return RedirectToAction(nameof(Notas), new { id = idOrden });
            }

            var nota = await _context.OrdenesTrabajoNotas.FindAsync(idNota);
            if (nota == null) return NotFound();

            nota.Contenido = contenido.Trim();
            nota.IdUsuario = ObtenerIdUsuarioActual();
            nota.FechaActualizacion = DateTime.Now;

            await _context.SaveChangesAsync();
            TempData["Success"] = "Nota actualizada correctamente.";
            return RedirectToAction(nameof(Notas), new { id = idOrden });
        }
    }
}
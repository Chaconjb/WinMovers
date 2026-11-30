using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Authorization;
using WinMovers.Data;
using WinMovers.Models;

var builder = WebApplication.CreateBuilder(args);

// Añadimos servicios al contenedor de dependencias para los errores de validación de modelos en español.
builder.Services.AddControllersWithViews(options =>
{
    var mensajes = options.ModelBindingMessageProvider;

    mensajes.SetValueMustNotBeNullAccessor(_ => "Este campo es obligatorio.");
    mensajes.SetValueIsInvalidAccessor(valor => $"El valor '{valor}' no es válido.");
    mensajes.SetAttemptedValueIsInvalidAccessor((valor, campo) => $"El valor '{valor}' no es válido para {campo}.");
    mensajes.SetValueMustBeANumberAccessor(campo => $"El campo {campo} debe ser un número.");
    mensajes.SetMissingBindRequiredValueAccessor(campo => $"Falta un valor para {campo}.");
    mensajes.SetMissingKeyOrValueAccessor(() => "Se requiere un valor.");
    mensajes.SetUnknownValueIsInvalidAccessor(campo => $"El valor proporcionado no es válido para {campo}.");
    mensajes.SetNonPropertyAttemptedValueIsInvalidAccessor(valor => $"El valor '{valor}' no es válido.");
    mensajes.SetNonPropertyUnknownValueIsInvalidAccessor(() => "El valor proporcionado no es válido.");
    mensajes.SetNonPropertyValueMustBeANumberAccessor(() => "El campo debe ser un número.");
});

builder.Services.AddDbContext<WinMoversContext>(options =>
    options.UseSqlServer(builder.Configuration.GetConnectionString("DefaultConnection")));

// Servicio de envío de correo real, vía SMTP (Gmail).
builder.Services.Configure<WinMovers.Services.SmtpSettings>(builder.Configuration.GetSection("Smtp"));
builder.Services.AddTransient<WinMovers.Services.IEmailSender, WinMovers.Services.EmailSenderSmtp>();

// Servicios del módulo de Cotizaciones.
builder.Services.AddScoped<WinMovers.Services.IQuoteService, WinMovers.Services.QuoteService>();
builder.Services.AddScoped<WinMovers.Services.ICotizacionEmailService, WinMovers.Services.CotizacionEmailService>();
builder.Services.AddScoped<WinMovers.Services.IViewRenderService, WinMovers.Services.ViewRenderService>();

// Servicio de pronósticos con ML.NET (HU-DAS-003).
builder.Services.AddScoped<WinMovers.Services.IPronosticoService, WinMovers.Services.PronosticoService>();

// =========================================================
// ASP.NET Identity
// =========================================================
builder.Services.AddIdentity<ApplicationUser, ApplicationRole>(options =>
{
    // --- Pol�tica de contrase�as ---
    options.Password.RequiredLength = 8;
    options.Password.RequireDigit = true;
    options.Password.RequireUppercase = true;
    options.Password.RequireLowercase = true;
    options.Password.RequireNonAlphanumeric = false;

    // --- Bloqueo por intentos fallidos (HU-AUT-001 Escenario 3) ---
    options.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(15);
    options.Lockout.MaxFailedAccessAttempts = 5;
    options.Lockout.AllowedForNewUsers = true;

    // --- Correo �nico obligatorio ---
    options.User.RequireUniqueEmail = true;
})
    .AddEntityFrameworkStores<WinMoversContext>()
    .AddDefaultTokenProviders()
    .AddErrorDescriber<WinMovers.Services.IdentityErrorDescriberEspanol>();

// =========================================================
// POL�TICA DE ACCESO GLOBAL
// Toda la aplicaci�n exige sesi�n iniciada, incluidos los controladores
// que se agreguen m�s adelante. Las �nicas excepciones son las pantallas
// de login y recuperaci�n de contrase�a, marcadas con [AllowAnonymous].
// =========================================================
builder.Services.AddAuthorization(options =>
{
    options.FallbackPolicy = new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build();
});

// Cookie de autenticaci�n: rutas de login/acceso denegado y expiraci�n de sesi�n.
builder.Services.ConfigureApplicationCookie(options =>
{
    options.LoginPath = "/Account/Login";
    options.AccessDeniedPath = "/Account/AccessDenied";
    options.ExpireTimeSpan = TimeSpan.FromHours(8);
    options.SlidingExpiration = true;
});

var app = builder.Build();

if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();
app.UseRouting();

// IMPORTANTE: UseAuthentication() SIEMPRE antes de UseAuthorization().
app.UseAuthentication();
app.UseAuthorization();

app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Dashboards}/{action=Index}/{id?}");

// =========================================================
// SEED: crea el usuario Administrador inicial si no existe.
// El correo y la contraseña NO están en el código: se leen de la
// configuración (user-secrets en local, variables de entorno en el servidor).
// =========================================================
using (var scope = app.Services.CreateScope())
{
    var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<ApplicationRole>>();
    var userManager = scope.ServiceProvider.GetRequiredService<UserManager<ApplicationUser>>();
    var logger = scope.ServiceProvider.GetRequiredService<ILogger<Program>>();

    // Los roles base deben existir antes de asignarlos.
    foreach (var (nombre, descripcion) in new[]
             {
                 (Roles.Administrador, "Acceso total al sistema."),
                 (Roles.Empleado, "Asesor: registra clientes, cotizaciones y órdenes."),
                 (Roles.SinRol, "Usuario sin permisos asignados.")
             })
    {
        if (!await roleManager.RoleExistsAsync(nombre))
        {
            await roleManager.CreateAsync(new ApplicationRole(nombre) { Descripcion = descripcion });
        }
    }

    var adminEmail = app.Configuration["Admin:Email"];
    var adminPassword = app.Configuration["Admin:Password"];

    if (string.IsNullOrWhiteSpace(adminEmail) || string.IsNullOrWhiteSpace(adminPassword))
    {
        logger.LogWarning("No se configuró Admin:Email y Admin:Password; no se creará el administrador inicial.");
    }
    else
    {
        var admin = await userManager.FindByEmailAsync(adminEmail);
        if (admin == null)
        {
            admin = new ApplicationUser
            {
                UserName = adminEmail,
                Email = adminEmail,
                NombreCompleto = "Administrador WinMovers",
                EmailConfirmed = true,
                Activo = true
            };

            var resultado = await userManager.CreateAsync(admin, adminPassword);
            if (resultado.Succeeded)
            {
                await userManager.AddToRoleAsync(admin, Roles.Administrador);
                logger.LogInformation("Administrador inicial creado: {Email}", adminEmail);
            }
            else
            {
                logger.LogError("No se pudo crear el administrador: {Errores}",
                    string.Join("; ", resultado.Errors.Select(e => e.Description)));
            }
        }
    }
}

app.Run();
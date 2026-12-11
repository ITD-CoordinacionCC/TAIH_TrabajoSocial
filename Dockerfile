# ===== Build (SDK .NET 10) =====
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Copiamos todo el código y restauramos/publicamos el proyecto Api (arrastra Domain/Application/Infra).
COPY . .
RUN dotnet restore TAIH_TrabajoSocial.sln
RUN dotnet publish TAIH_TrabajoSocial.Api/TAIH_TrabajoSocial.Api.csproj \
    -c Release -o /app/publish --no-restore

# ===== Runtime (ASP.NET 10, imagen chica) =====
FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .

# Kestrel escucha en TODAS las interfaces (0.0.0.0) para que la red lo alcance, no solo localhost.
ENV ASPNETCORE_URLS=http://+:5080
EXPOSE 5080

ENTRYPOINT ["dotnet", "TAIH_TrabajoSocial.Api.dll"]

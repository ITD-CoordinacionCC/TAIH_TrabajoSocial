# Para los módulos .NET que no traen Dockerfile (Piso, Farmacia, Banco de Sangre).
# El contexto es el repo del módulo; PROYECTO es la ruta del .csproj.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG PROYECTO
WORKDIR /src
COPY . .
RUN find . -type d \( -name bin -o -name obj -o -name node_modules \) -prune -exec rm -rf {} +
RUN dotnet publish "$PROYECTO" -c Release -o /app /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0
ARG DLL
ENV DLL=$DLL ASPNETCORE_ENVIRONMENT=Development
WORKDIR /app
COPY --from=build /app .
ENTRYPOINT ["sh", "-c", "exec dotnet $DLL"]

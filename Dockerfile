# Multi-stage build for ASP.NET Core 9.0
FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

# Copy solution and project files
COPY taskmanangementsystem.sln ./
COPY taskmanangementsystem/taskmanangementsystem.csproj taskmanangementsystem/
COPY TaskManagement.Tests/TaskManagement.Tests.csproj TaskManagement.Tests/

# Restore
RUN dotnet restore "./taskmanangementsystem/taskmanangementsystem.csproj"

# Copy everything & publish
COPY . .
RUN dotnet publish "taskmanangementsystem/taskmanangementsystem.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Runtime
FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app

# The app listens on 5001 (as in appsettings.json)
EXPOSE 5001

ENV ASPNETCORE_URLS=http://+:5001 \
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=false

COPY --from=build /app/publish .

ENTRYPOINT ["dotnet", "taskmanangementsystem.dll"]

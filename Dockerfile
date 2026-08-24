# Use the ASP.NET Core runtime as the base image
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS base
WORKDIR /app
EXPOSE 8080

# Use the SDK image to build the app
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy the csproj file and restore dependencies
COPY ["FortniteDashboard.csproj", "./"]
RUN dotnet restore "FortniteDashboard.csproj"

# Copy the rest of the code and build
COPY . .
WORKDIR "/src/"
RUN dotnet build "FortniteDashboard.csproj" -c Release -o /app/build

# Publish the application
FROM build AS publish
RUN dotnet publish "FortniteDashboard.csproj" -c Release -o /app/publish /p:UseAppHost=false

# Final stage: run the app
FROM base AS final
WORKDIR /app
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "FortniteDashboard.dll"]

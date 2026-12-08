FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src
COPY Directory.Build.props Directory.Packages.props ./
COPY src/BuildingBlocks/AgriTrace.BuildingBlocks/ src/BuildingBlocks/AgriTrace.BuildingBlocks/
COPY src/Services/AuditEvidence/AgriTrace.AuditEvidence.Api/ src/Services/AuditEvidence/AgriTrace.AuditEvidence.Api/
RUN dotnet publish src/Services/AuditEvidence/AgriTrace.AuditEvidence.Api/AgriTrace.AuditEvidence.Api.csproj -c Release -o /app/publish

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
EXPOSE 8080
ENV ASPNETCORE_URLS=http://+:8080
ENTRYPOINT ["dotnet", "AgriTrace.AuditEvidence.Api.dll"]

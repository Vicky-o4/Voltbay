# Runs the Voltbay store (serve.ps1) on a cloud host such as Render.
# This image already includes PowerShell 7 (pwsh) for Linux.
FROM mcr.microsoft.com/dotnet/sdk:10.0

WORKDIR /app
COPY index.html serve.ps1 ./

# The host normally sets PORT itself; 10000 is Render's default.
ENV PORT=10000
EXPOSE 10000

CMD ["pwsh", "-NoProfile", "-File", "/app/serve.ps1"]
